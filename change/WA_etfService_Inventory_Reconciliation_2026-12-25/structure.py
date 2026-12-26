"""Offline exact comparison and forward/reverse patch validation."""
import os, re, hashlib, subprocess, tempfile
from html.parser import HTMLParser
from pathlib import Path

root = Path(os.environ.get("WA_INVFINAL_ROOT", "invfinal_app")).resolve()
original = Path(os.environ.get("WA_INVFINAL_ORIGINAL", "invfinal_original")).resolve()
evidence = root / "change/WA_etfService_Inventory_Reconciliation_2026-12-25"
paths = ["httpdocs/etfActivity.html", "install/INSTALL.md"]
expected = [
    ("c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094", "ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5"),
    ("b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8", "7e0bb915dadf0731470131322c464f881f2c3a907b3cb33954e475b86afc0a4e"),
]
for rel, (oh, fh) in zip(paths, expected):
    a, b = (original / rel).read_bytes(), (root / rel).read_bytes()
    assert hashlib.sha256(a).hexdigest() == oh
    assert hashlib.sha256(b).hexdigest() == fh
    diff = evidence / (rel.replace("/", "_") + ".diff")
    with tempfile.TemporaryDirectory() as tmp:
        # Git apply --no-index preserves raw CRLF and verifies patch context.
        t = Path(tmp) / rel
        t.parent.mkdir(parents=True)
        t.write_bytes(a)
        subprocess.run(["git", "apply", "--no-index", "--whitespace=nowarn", str(diff)], cwd=tmp, check=True)
        assert t.read_bytes() == b
        subprocess.run(["git", "apply", "--no-index", "--whitespace=nowarn", "--reverse", str(diff)], cwd=tmp, check=True)
        assert t.read_bytes() == a
    print(rel, "original/final SHA-256 and forward/reverse patch: PASS")

class Structure(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=False)
        self.events = []
    def handle_starttag(self, tag, attrs):
        self.events.append(("start", tag, tuple(attrs)))
    def handle_startendtag(self, tag, attrs):
        self.events.append(("empty", tag, tuple(attrs)))
    def handle_endtag(self, tag):
        self.events.append(("end", tag))

a = (original / paths[0]).read_bytes()
b = (root / paths[0]).read_bytes()
start, end = b"async function loadInventory() {", b"// SALES REPORT"
a1, b1 = a.index(start), b.index(start)
a2, b2 = a.index(end, a1), b.index(end, b1)
assert a[:a1] == b[:b1] and a[a2:] == b[b2:]
sa, sb = Structure(), Structure()
sa.feed(a.decode()); sb.feed(b.decode())
assert sa.events == sb.events
assert re.findall(rb"<style[^>]*>([\s\S]*?)</style>",a) == re.findall(rb"<style[^>]*>([\s\S]*?)</style>",b)
assert re.findall(rb"(?:async )?function\s+(\w+)\s*\(",a) == re.findall(rb"(?:async )?function\s+(\w+)\s*\(",b)
assert re.findall(rb'<script[^>]*src="([^"]+)"',a) == re.findall(rb'<script[^>]*src="([^"]+)"',b)
assert a[a1:a2].count(b"fetchWithAuth('/etf/activity/inventory')")==b[b1:b2].count(b"fetchWithAuth('/etf/activity/inventory')")==1
assert (root/paths[1]).read_bytes().endswith((original/paths[1]).read_bytes())
with tempfile.TemporaryDirectory() as tmp:
    f = Path(tmp)/"inline.js"
    f.write_bytes(re.search(rb"<script>([\s\S]*?)</script>",b).group(1))
    subprocess.run(["node","--check",str(f)],check=True)
ids=[v for op,*rest in sa.events if op in ("start","empty") for k,v in rest[1] if k=="id"]
handlers=[v for op,*rest in sa.events if op in ("start","empty") for k,v in rest[1] if k.startswith("on")]
functions = len(re.findall(rb"(?:async )?function\s+(\w+)\s*\(",a))
print(f"HTML events {len(sa.events)}, IDs {len(ids)}, inline handlers {len(handlers)}, named functions {functions}: identical")
print("CSS (including print), external scripts, entire source outside loadInventory, named JS functions, exact previous INSTALL suffix and syntax: PASS")
