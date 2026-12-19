"""Run with: python test_structure.py ORIGINAL_DIRECTORY DELIVERED_HTTPDOCS
Original directory includes login.html, FTAncestor.html, wa-buttons.css,
FTAncestor.js, FamilyTree2.html. Requires lxml. No project writes."""
import hashlib, sys, re, subprocess, tempfile
from pathlib import Path
from lxml import html, etree

orig, final = map(Path, sys.argv[1:3])
expect = {
    'login.html': ('3620f0197fb4346239ea531e8065a174586933dd5293bb1657b29565b676b524','1c1142ede83f97f5800a7d85f3133ec15f8f296de4a4e26309161bc0c0f2ac7a'),
    'FTAncestor.html': ('f808fda97ad993a0f6584ef772b31ead9bc091c27f088cf1ecbed6a13a66c19d','6e5a9e4e6b573ab94cf6ecbc67473ba7362b6a569c87c0f9373c57693690d7b7')
}
def sha(b): return hashlib.sha256(b).hexdigest()
def snapshot(tree): return etree.tostring(tree, method='html')
def rep(s, needle, replacement):
    assert s.count(needle)==1
    return s.replace(needle,replacement)
for name, hashes in expect.items():
    a,b = [(p/name).read_bytes() for p in (orig,final)]
    assert (sha(a),sha(b))==hashes
    assert a.count(b'\r\n')==b.count(b'\r\n') and a.endswith(b'\n')==b.endswith(b'\n')
    if name=='login.html':
        extra=b' background-color: #FFFF00; color: #000000; font-weight: bold;'
        assert rep(b,extra,b'')==a
    else:
        assert rep(b,b'>MENU</button>',b'>FAMILY TREE</button>')==a
    # Real application of delivered unified diff, in scratch only, in both directions.
    with tempfile.TemporaryDirectory() as t:
        root=Path(t)
        (root/'httpdocs').mkdir()
        path=root/'httpdocs'/name
        path.write_bytes(a)
        diff=Path(__file__).resolve().parent/(name+'.diff')
        subprocess.run(['git','apply','--whitespace=nowarn',str(diff)],cwd=root,check=True)
        assert path.read_bytes()==b
        subprocess.run(['git','apply','--whitespace=nowarn','-R',str(diff)],cwd=root,check=True)
        assert path.read_bytes()==a
    x,y=map(html.fromstring,(a,b))
    if name=='login.html':
        label=y.xpath('//div[@class="login-options"]/label')
        assert len(label)==1 and label[0].get('for')=='keepMeLoggedIn'
        cb=label[0].xpath('./input')
        assert len(cb)==1 and cb[0].attrib=={'type':'checkbox','id':'keepMeLoggedIn','name':'keepMeLoggedIn'}
        assert 'Keep Me Logged In on This Device' in label[0].text_content()
        oldstyle=x.xpath('//style')[0].text
        newstyle=y.xpath('//style')[0].text
        rule=re.search(r'\.login-options label\s*\{([^}]+)\}',newstyle).group(1)
        props=dict(tuple(z.strip() for z in item.split(':',1)) for item in rule.split(';') if item.strip())
        assert props=={'cursor':'pointer','display':'inline-flex','align-items':'center','gap':'7px','background-color':'#FFFF00','color':'#000000','font-weight':'bold'}
        assert newstyle.replace(extra.decode(),'')==oldstyle
        y.xpath('//style')[0].text=oldstyle
        print('PASS login scoped CSS declarations, checkbox default/association/label, and unchanged other style rules')
    else:
        btn=y.xpath('//div[@class="page-nav"]/button[@onclick]')
        assert len(btn)==1 and btn[0].text=='MENU'
        assert btn[0].attrib=={'type':'button','onclick':"window.location.href='FamilyTree2.html'"}
        assert len(y.xpath('//button[@id="backBtn" and text()="BACK"]'))==1
        btn[0].text='FAMILY TREE'
        print('PASS ancestor MENU label, unchanged navigation handler and BACK control')
    assert snapshot(x)==snapshot(y)
    print(f'PASS {name}: full parsed HTML equivalence after undoing approved change; byte-exact forward/reverse diff, hashes and line endings')
# Inspect exact reviewed dependency versions, not part of delivery.
deps={'wa-buttons.css':'46a4466fa4959fd6441735ebbe96a9549960ee7737dde59d90c8060cf570c311',
'FTAncestor.js':'de69d0cbcf2ef8c465ac61ec3ef5eac206f26f02ede10d21af841b2e77dcbe81',
'FamilyTree2.html':'cb6de9306b03bc60c708672f3cb7c9dff1bd70c6941966125fa4c598549205bb'}
for name,h in deps.items(): assert sha((orig/name).read_bytes())==h
css=(orig/'wa-buttons.css').read_text()
assert not re.search(r'\blabel\b|\.login-options|#keepMeLoggedIn|\[type="checkbox"\]',css)
js=(orig/'FTAncestor.js').read_text()
assert 'FAMILY TREE' not in js and 'FamilyTree2.html' not in js
assert "querySelectorAll('.person-link')" in js and "querySelectorAll('.tree-link:not(:disabled)')" in js and "$('backBtn').onclick" in js
assert html.fromstring((orig/'FamilyTree2.html').read_bytes()).xpath('//title')
print('PASS reviewed shared stylesheet has no KMLI selector; ancestor dependency uses IDs/classes (not old menu label); destination file present')
