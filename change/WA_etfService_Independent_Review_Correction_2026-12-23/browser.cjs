const {test}=require('node:test');const assert=require('node:assert/strict');const fs=require('node:fs');const vm=require('node:vm');
test('actual browser cache functions: wider coverage fetch, narrowed and re-expanded render, partial never cached, session isolation',async()=>{
 const src=fs.readFileSync('stepB_app/httpdocs/etfCompare.html','utf8').replace(/\r\n/g,'\n');
 const a=src.indexOf('const CACHE_TTL_MS'),b=src.indexOf('// Render table —',a);
 const c=src.indexOf('let lastFullCurrent'),d=src.indexOf('</script>',c);
 const elements=new Map(),alerts=[],rendered=[],calls=[];
 const el=id=>{if(!elements.has(id))elements.set(id,{value:'',textContent:'2026-01-01',addEventListener(){}});return elements.get(id);};
 el('category').value='ALL';el('rows').value='5';el('sortBy').value='YTD';el('order').value='desc';
 let partial=false, session='token';
 const sandbox={token:'token',localStorage:{getItem:k=> k==='token'?session:null},document:{getElementById:el,querySelectorAll:()=>[]},
 window:{addEventListener(){},location:{reload(){}}},console:{log(){},error(){}},URLSearchParams,alert:m=>alerts.push(m),
 loadInventorySymbols:async()=>{},renderTable:(id,data)=>rendered.push({id,n:data.length}),
 fetchWithAuth:async url=>{calls.push(url);let v=new URL('https://example.invalid'+url).searchParams.get('rows');const n=v==='all'?35:Number(v);
 const rows=Array.from({length:n},(_,i)=>({symbol:'S'+i,returns:{YTD:String(i)}}));return {current:rows,past:rows,partial};}};
 vm.createContext(sandbox);vm.runInContext(src.slice(a,b)+src.slice(c,d),sandbox);
 const load=()=>vm.runInContext('loadTables()',sandbox);
 await load();assert.equal(calls.length,1);assert.equal(rendered.at(-1).n,5);
 el('rows').value='25';await load();assert.equal(calls.length,2);assert.equal(rendered.at(-1).n,25);
 el('rows').value='5';vm.runInContext('refreshTablesFromCache()',sandbox);assert.equal(rendered.at(-1).n,5);
 el('rows').value='25';vm.runInContext('refreshTablesFromCache()',sandbox);assert.equal(rendered.at(-1).n,25);assert.equal(calls.length,2);
 await load();assert.equal(calls.length,2);
 partial=true;el('category').value='B';await load();await load();assert.equal(calls.length,4);assert.equal(alerts.length,2);
 session='different';await load();assert.equal(calls.length,4);
});
