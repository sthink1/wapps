"""Static preservation of the candidate against exact originals. Read-only."""
import re
import os
from pathlib import Path
from html.parser import HTMLParser
class Markup(HTMLParser):
    def __init__(self):
        super().__init__()
        self.events, self.ids, self.scripts, self.handlers = [], [], [], []
    def handle_starttag(self, tag, attrs):
        self.events.append((tag, attrs))
        for k,v in attrs:
            if k == 'id':
                self.ids.append(v)
            if k.startswith('on'):
                self.handlers.append((k,v))
        if tag == 'script':
            self.scripts.append(attrs)
    def handle_endtag(self, tag):
        self.events.append(('/'+tag, []))
o=Path(os.environ.get('WA_FC_ORIGINAL','final_fc_original'))
f=Path(os.environ.get('WA_FC_ROOT','final_fc_app'))
a=(o/'httpdocs/etfCompare.html').read_text()
b=(f/'httpdocs/etfCompare.html').read_text()
assert re.findall(r'<style>(.*?)</style>', a, re.S) == re.findall(r'<style>(.*?)</style>', b, re.S)
pa,pb=Markup(),Markup()
pa.feed(a)
pb.feed(b)
assert pa.ids == pb.ids and pa.scripts == pb.scripts and len(pa.events)==len(pb.events)
d=[(x,y) for x,y in zip(pa.events,pb.events) if x!=y]
assert d == [(('button',[('onclick','window.print()')]),('button',[('onclick','printReport()')]))]
def funcs(s):
    return set(re.findall(r'^\s*(?:async )?function (\w+)\(',s,re.M))
assert funcs(b)-funcs(a)=={'invalidatePageSession','requireCurrentSession','printReport'}
assert funcs(a)<=funcs(b)
print(f'Compare: {len(pa.events)} markup events, {len(pa.ids)} IDs, {len(pa.scripts)} scripts, {len(pa.handlers)} inline handlers preserved; one guarded Print Report onclick change; CSS unchanged; three added functions; none removed.')
a=(o/'routes/etf.js').read_text()
b=(f/'routes/etf.js').read_text()
def routes(s):
    return re.findall(r'router\.(get|post|put|delete|patch|use)\(\s*([\'\"][^\'\"]+[\'\"])',s)
assert routes(a)==routes(b) and funcs(a)==funcs(b)
assert b.replace('withTransaction, withSnapshotRetryTransaction, handleDbError','withTransaction, handleDbError').replace('      // Replay the DB-only sale transaction after a confirmed snapshot-conflict rollback.\n      await withSnapshotRetryTransaction','      await withTransaction')==a
print(f'ETF routes: {len(routes(a))} route registrations, {len(funcs(a))} named functions unchanged; exact source reversal after removing the approved import/wrapper/comment.')
assert (f/'install/INSTALL.md').read_bytes().endswith((o/'install/INSTALL.md').read_bytes())
print('Installer: exact prior instructions retained as historical suffix.')
