"""Usage: python test_structure.py ORIGINAL_DIR FINAL_DIR [SEMANTIC_DIR]
Requires lxml. Reconstruct intermediate using behavior.diff, then final using
format.diff and independently verify complete original-to-final diff both ways.
No authoritative writes. Uses temporary folders only."""
from pathlib import Path
import hashlib, sys, subprocess, tempfile, re, json
from lxml import html, etree
orig,final=map(Path,sys.argv[1:3])
reports=Path(__file__).parent
manifest=json.loads((reports/'source_manifest.json').read_text())
def sha(s):return hashlib.sha256(s).hexdigest()
def apply(name,old,diff,reverse=False):
    with tempfile.TemporaryDirectory() as t:
        p=Path(t)/'httpdocs'/name;p.parent.mkdir();p.write_bytes(old)
        subprocess.run(['git','apply','--whitespace=nowarn',*(['-R'] if reverse else []),str(diff.resolve())],cwd=t,check=True)
        return p.read_bytes()
def nodes(e):
    return (str(e.tag),dict(e.attrib),'' if e.tag in ('script','style') else (e.text if (e.text or '').strip() else ''),e.tail if (e.tail or '').strip() else '',tuple(nodes(c) for c in e))
def css_parts(s):
    # Check exact internal characters of selector/declaration segments, respecting
    # quoted values, comments and parentheses. Only leading/trailing spacing may differ.
    tokens=re.findall(r'/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|[{};()]|[^{};()"\'\/]+|/|.',s,flags=re.S)
    a=[];part='';depth=0
    for token in tokens:
        if token=='(':depth+=1
        if token==')':depth-=1
        if depth==0 and token in ('{','}',';'):
            a.append(part.strip());a.append(token);part=''
        else:part+=token
    a.append(part.strip());return a
for m in manifest:
    n=m['name'];a=(orig/n).read_bytes();b=(final/n).read_bytes()
    assert sha(a)==m['original_sha256'] and sha(b)==m['final_sha256']
    assert sha(apply(n,a,reports/(n+'.diff')))==sha(b)
    assert apply(n,b,reports/(n+'.diff'),True)==a
    mid=apply(n,a,reports/(n+'.behavior.diff'))
    assert sha(mid)==m['semantic_sha256']
    assert apply(n,mid,reports/(n+'.format.diff'))==b
    assert apply(n,b,reports/(n+'.format.diff'),True)==mid
    assert apply(n,mid,reports/(n+'.behavior.diff'),True)==a
    # Full HTML and CSS comparison: remove only the approved accessible wrapper.
    x,y,z=[html.document_fromstring(d.decode()) for d in (a,mid,b)]
    assert nodes(y)==nodes(z),'format structure'
    for q in [y,z]:
        qmsg=q.xpath('//*[@id="formMessage"]')
        assert len(qmsg)==1
        wrapper=qmsg[0].getparent()
        assert wrapper.attrib=={'role':'status','aria-live':'polite','aria-atomic':'true'}
        assert len(wrapper)==1
        parent=wrapper.getparent()
        assert parent.get('id')=='entryForm'
        assert wrapper.getprevious().get('class')=='form-actions'
        assert wrapper.getnext() is None
        wrapper.drop_tag()
        assert nodes(x)==nodes(q),'original-final structural drift'
    for q in [y,z]:
        assert [css_parts(i.text) for i in x.xpath('//style')]==[css_parts(i.text) for i in q.xpath('//style')],'CSS selector/declaration drift'
    print('PASS '+n+' authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments')
    if len(sys.argv)>3:
        out=Path(sys.argv[3]);out.mkdir(exist_ok=True,parents=True);(out/n).write_bytes(mid)
