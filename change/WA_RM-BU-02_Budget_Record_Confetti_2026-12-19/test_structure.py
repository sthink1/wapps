"""Run python test_structure.py ORIGINAL_DIR PACKAGE_DIR."""
import sys,pathlib,subprocess,tempfile,hashlib,json,re
from lxml import html
orig,package=map(pathlib.Path,sys.argv[1:]);manifest=json.loads((package/'change/source_manifest.json').read_text())
def digest(b):return hashlib.sha256(b).hexdigest()
def structure(doc,remove=False):
 root=html.document_fromstring(doc)
 if remove:
  for src in ('https://cdn.jsdelivr.net/npm/canvas-confetti@1.9.3/dist/confetti.browser.min.js','js/confetti.js'):
   nodes=root.xpath('//script[@src=$src]',src=src);assert len(nodes)==1
   node=nodes[0]; assert node.getparent().tag=='head';node.getparent().remove(node)
 def walk(e):
  return (e.tag,sorted(e.attrib.items()),'[inline JS]' if e.tag=='script' and not e.get('src') else e.text if e.text and e.text.strip() else None, [walk(c) for c in e],e.tail if e.tail and e.tail.strip() else None)
 return walk(root),{t:len(root.xpath('//'+t)) for t in ['form','input','select','textarea','button','table','script','style']},len(root.xpath('//*[@id]'))
for m in manifest:
 name=pathlib.Path(m['file']).name; a=(orig/name).read_bytes();b=(package/m['file']).read_bytes()
 assert digest(a)==m['original_sha256'] and digest(b)==m['final_sha256']
 diff=package/'change'/(name+'.diff')
 with tempfile.TemporaryDirectory() as tmp:
  file=pathlib.Path(tmp)/name;file.write_bytes(a)
  for rev,expected in [(False,b),(True,a)]:
   r=subprocess.run(['patch','--binary','--batch',*(['-R'] if rev else []),str(file),str(diff.resolve())],capture_output=True)
   assert r.returncode==0 and file.read_bytes()==expected,(name,r.stdout,r.stderr)
 assert re.findall(rb'<style[^>]*>(.*?)</style>',a,re.S)==re.findall(rb'<style[^>]*>(.*?)</style>',b,re.S)
 base,cnt,ids=structure(a); final,newcnt,newids=structure(b,True);assert base==final and cnt==newcnt and ids==newids
 assert re.findall(rb'<script[^>]*src="([^"]+)"',a)==[x for x in re.findall(rb'<script[^>]*src="([^"]+)"',b) if x not in (b'https://cdn.jsdelivr.net/npm/canvas-confetti@1.9.3/dist/confetti.browser.min.js',b'js/confetti.js')]
 print(f'PASS {name} complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {cnt}, IDs={ids}; forward/reverse patch exact')
