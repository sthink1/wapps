import os,re,pathlib
from html.parser import HTMLParser
root=pathlib.Path(os.environ.get('WA_UI_ROOT','ui_candidate'))
original=pathlib.Path('ui_original')
old=(original/'httpdocs/etfService.html').read_text()
new=(root/'httpdocs/etfService.html').read_text()
class Parser(HTMLParser):
    def __init__(self, source):
        super().__init__(convert_charrefs=True)
        self.ids={};self.stack=[];self.events=[];self.feed(source);assert not self.stack,self.stack
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if 'id' in attrs:
            assert attrs['id'] not in self.ids
            self.ids[attrs['id']]=(tag,attrs)
        self.events.append(('start',tag,attrs))
        if tag not in {'meta','link','input','br','hr','img'}:self.stack.append(tag)
    def handle_endtag(self,tag):
        assert self.stack.pop()==tag,tag
        self.events.append(('end',tag))
a,b=Parser(old),Parser(new)
assert set(b.ids)-set(a.ids)=={'serviceResultDialog','serviceResultTitle'}
assert all(b.ids[i]==x for i,x in a.ids.items())
assert b.ids['serviceResultDialog'][1]['aria-describedby']=='serviceMessage'
assert b.ids['serviceResultDialog'][1]['aria-labelledby']=='serviceResultTitle'
for name,url,step,phrase in [('tiingo','https://www.tiingo.com/',5,'<strong>1.1.2 Authentication</strong>'),('finnhub','https://finnhub.io/',4,'<strong>API key</strong>'),('massive','https://massive.com/',4,'<strong>Keys</strong> section')]:
    dialog=re.search(r'<dialog id="'+name+r'Dialog".*?</dialog>',new,re.S).group()
    steps=re.findall(r'<li>(.*?)</li>',dialog,re.S)
    assert phrase in steps[step-1]
    assert f'href="{url}" target="_blank" rel="noopener noreferrer"' in dialog
    assert 'Verify &amp; Save (or Verify &amp; Replace' in dialog
    assert '<form method="dialog">' in dialog
assert new.count('id="serviceMessage"')==1
assert 'id="serviceMessage"' not in new.split('</main>')[0]
assert '<button type="submit" autofocus>Close</button>' in new
assert re.search(r'<main>.*?</main>',old,re.S).group().replace('        <p id="serviceMessage" role="status" aria-live="polite"></p>\n','')==re.search(r'<main>.*?</main>',new,re.S).group()
assert old.split('</style>',1)[0].split('<style>')[0]==new.split('</style>',1)[0].split('<style>')[0]
assert old.split('<footer>',1)[1]==new.split('<footer>',1)[1]
css=lambda s: s.split('<style>')[1].split('</style>')[0]
strip=lambda s,selector:re.sub(r'(?m)^        '+re.escape(selector)+r' \{[^}]*\}\n\n','',s)
assert strip(css(old),'.note')==strip(strip(css(new),'.setup-instructions'),'#serviceMessage')
assert re.search(r'\.setup-instructions \{[^}]*width: auto;[^}]*max-width: 100%;[^}]*background: black;[^}]*color: white;',new,re.S)
assert 'dialog::backdrop' in new and 'max-height: 85vh' in new
print('PASS HTML: matched elements/IDs, preserved header/description/status/footer/dependencies; three steps/link targets; result dialog labels and Close')
print('PASS CSS: only removed unused .note and added two scoped rules; all existing rules including dialog and responsive intact; compact intrinsic-width rule')
oldjs=(original/'httpdocs/js/etfService.js').read_text()
newjs=(root/'httpdocs/js/etfService.js').read_text()
for start,end in [('function sameSession','function showProvider'),('const label = node','const actions = node'),('const save = button','body.append(actions'),('async function refresh','async function perform'),('const request = fetch','if (!sameSession(token, attempt)) return;'),("document.getElementById('etfMenu').addEventListener",'void restore();\n})();')]:
    def extract(s):
        i=s.index(start);return s[i:s.index(end,i)]
    assert extract(oldjs)==extract(newjs),start
print('PASS JS: exact unchanged session guard, button factory, masked field, credential controls/input validation, status/restore, mutation requests, menu and lifecycle registration')
