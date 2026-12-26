'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const root=path.resolve(process.env.WA_INVFINAL_ROOT||'invfinal_app');
const original=path.resolve(process.env.WA_INVFINAL_ORIGINAL||'invfinal_original');
const file='httpdocs/etfActivity.html';
const read=base=>fs.readFileSync(path.join(base,file),'utf8');
const src=read(root), old=read(original);
const warning='Some price information may be incomplete. Check data availability and try again later.';
const note='Unavailable prices may reflect a discontinued security, provider limits, or a temporary data issue. Affected category subtotals and the grand total show N/A for market value and performance until all included holdings have valid valuations.';
function row(category,symbol,cost,value){
 return {category,symbol,name:'Synthetic '+symbol,shares:10,avgCostPerShare:cost/10,inventoryCost:cost,
 currentPrice:value===null?null:value/10,totalValue:value,changeAmount:value===null?null:value-cost};
}
function response(data,partial=false){return {message:'Success',data,...(partial?{partial:true,warning:'Synthetic safe warning'}:{})};}
const money=n=>'$'+n.toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2});
const total=(cost,value,change,percent)=>[money(cost),'',value===null?'N/A':money(value),change===null?'N/A':money(change),percent===null?'N/A':percent.toFixed(2)+'%'];
async function open(body,{html=src,status=200}={}){
 const els=new Map(),errors=[],unexpected=[],requests=[];
 let payload=body,http=status,printCalls=0;
 const el=id=>{if(!els.has(id))els.set(id,{textContent:'',innerHTML:'',style:{},appendChild(){}});return els.get(id);};
 const document={getElementById:el,querySelectorAll:()=>[],createElement:()=>({})};
 const sandbox={document,localStorage:{getItem:()=> 'SYNTHETIC_FIXTURE_TOKEN'},window:{location:{search:'?section=inventory'},print(){printCalls++;}},URLSearchParams,alert:m=>unexpected.push(m),
 fetch:async(url,options)=>{requests.push({path:url,method:options.method||'GET',auth:options.headers.Authorization});
 if(url==='/etf/category')return {ok:true,json:async()=>({data:[{etfCategoryID:1,category:'A'}]})};
 if(url==='/etf/activity/inventory')return {ok:http>=200&&http<300,json:async()=>payload};
 unexpected.push(url);throw new Error('Unexpected request');}};
 const code=html.match(/<script>([\s\S]*?)<\/script>/)[1];
 vm.createContext(sandbox);vm.runInContext(code,sandbox);
 await sandbox.window.onload();
 function cells(r){return [...r.matchAll(/<td(?:\s[^>]*)?>([\s\S]*?)<\/td>/g)].map(x=>x[1].replace(/<[^>]+>/g,'').trim());}
 function capture(){
  const content=el('inventoryContent').innerHTML;
  const matches=(re)=>[...content.matchAll(re)].map(m=>m[1]);
  return {message:el('inventoryMessage').textContent,content,
    rows:matches(/<tbody>([\s\S]*?)<\/tbody>/g).flatMap(t=>[...t.matchAll(/<tr>([\s\S]*?)<\/tr>/g)].map(m=>cells(m[1]))),
    subtotals:matches(/<tr class="subtotal-row">([\s\S]*?)<\/tr>/g).map(r=>cells(r).slice(1)),
    grand:matches(/<tr class="total-row">([\s\S]*?)<\/tr>/g).flatMap(r=>cells(r).slice(1)),
    sections:[['inventorySection',el('inventorySection').style.display]],
    controls:[...html.match(/<div id="inventorySection"[\s\S]*?<div id="inventoryMessage"/)[0].matchAll(/<button[^>]*>([^<]+)<\/button>/g)].map(m=>m[1]),
    warningPresent:!!el('inventoryMessage').textContent
  };
 }
 return {capture,requests,errors,unexpected,print(){const handler=html.match(/<div id="inventorySection"[\s\S]*?<button onclick="(window\.print\(\))">Print<\/button>/)[1];vm.runInContext(handler,sandbox);return printCalls;},async refresh(next,nextStatus=200){payload=next;http=nextStatus;await vm.runInContext('loadInventory()',sandbox);},
 async close(){assert.deepEqual(errors,[]);assert.deepEqual(unexpected,[]);}};
}
async function withPage(data,fn,opts){const f=await open(data,opts);try{await fn(f,await f.capture());}finally{await f.close();}}
function cents(s) {
  assert.match(s,/^\$-?[\d,]+\.\d{2}$/);
  return Math.round(Number(s.replace(/[$,]/g,''))*100);
}
function reconciles(t) {
  if(t[2]==='N/A') {
    assert.equal(t[3],'N/A');assert.equal(t[4],'N/A');
  } else {
    const cost=cents(t[0]),value=cents(t[2]),change=cents(t[3]);
    assert.equal(value-cost,change);
    assert.equal(t[4],cost?(change/cost*100).toFixed(2)+'%':'N/A');
  }
}
function check(r){r.subtotals.forEach(reconciles);reconciles(r.grand);}
test('exact source unchanged outside loadInventory; original row markup retained; inline JS parses',()=>{
 const start='async function loadInventory() {',end='// SALES REPORT';
 const split=s=>[s.slice(0,s.indexOf(start)),s.slice(s.indexOf(start),s.indexOf(end)),s.slice(s.indexOf(end))];
 const [a,b,c]=split(src),[x,y,z]=split(old);assert.equal(a,x);assert.equal(c,z);
 assert.equal(b.match(/html\.push\(`<tr>[\s\S]+?<\/tr>`\);/)[0],y.match(/html\.push\(`<tr>[\s\S]+?<\/tr>`\);/)[0]);
 const scripts=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)];assert.equal(scripts.length,1);new vm.Script(scripts[0][1]);
});
test('all priced: exact original rendered HTML and requests for ordinary cent amounts',async()=>{
 const data=response([row('A','A1',100,120),row('A','A2',300,270),row('B','B1',100,150)]);
 const a=await open(data),b=await open(data,{html:old});try{
  const r=a.capture();assert.deepEqual(r,b.capture());assert.deepEqual(a.requests,b.requests);
  assert.deepEqual(a.requests.map(q=>[q.method,q.path,q.auth]),[['GET','/etf/category','Bearer SYNTHETIC_FIXTURE_TOKEN'],['GET','/etf/category','Bearer SYNTHETIC_FIXTURE_TOKEN'],['GET','/etf/activity/inventory','Bearer SYNTHETIC_FIXTURE_TOKEN']]);
  assert.deepEqual(r.subtotals,[total(400,390,-10,-2.5),total(100,150,50,50)]);
  assert.deepEqual(r.grand,total(500,540,40,8));check(r);
 }finally{await a.close();await b.close();}
});
test('one N/A: affected category and grand subtotal financial cells suppressed, valid other category retained',async()=>{
 const data=response([row('A','A1',100,120),row('A','A2',300,null),row('B','B1',100,80)],true);
 await withPage(data,async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(400,null,null,null),total(100,80,-20,-20)]);
  assert.deepEqual(r.grand,total(500,null,null,null));assert.equal(r.message,warning+' '+note);
  const prev=await open(data,{html:old});try{
    assert.deepEqual(r.rows,prev.capture().rows);assert.notEqual(r.grand[2],prev.capture().grand[2]);
  }finally{await prev.close();}check(r);
  assert.ok(r.content.includes('<td class="">N/A</td>'));
 });
});
test('reported five-holding mixed-quote regression fixture: complete cost but no partial financial totals',async()=>{
 await withPage(response([row('A','A1',982.96,692.56),row('A','A2',997.40,644.80),row('A','A3',968.70,798.30),row('A','A4',979.50,null),row('A','A5',992.25,882.49)],true),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(4920.81,null,null,null)]);
  assert.deepEqual(r.grand,total(4920.81,null,null,null));assert.equal(r.rows.length,5);
  assert.deepEqual(r.rows[3].slice(4),['$979.50','N/A','N/A','N/A','N/A']);check(r);
 });
});
test('missing first versus last holding cannot restore category completeness',async()=>{
 for(const values of [[null,120],[120,null]])await withPage(response(values.map((v,i)=>row('A','A'+i,100,v))),async(f,r)=>{
  assert.deepEqual(r.grand,total(200,null,null,null));check(r);
 });
});
test('multiple incomplete categories and independently complete category',async()=>{
 await withPage(response([row('A','A1',100,120),row('A','A2',600,null),row('B','B1',400,300),row('B','B2',200,null),row('C','C1',50,60)]),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(700,null,null,null),total(600,null,null,null),total(50,60,10,20)]);
  assert.deepEqual(r.grand,total(1350,null,null,null));check(r);
 });
});
test('all-unpriced category makes grand incomplete even with another valid category',async()=>{
 await withPage(response([row('A','A1',100,null),row('A','A2',200,null),row('B','B1',300,270)],true),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(300,null,null,null),total(300,270,-30,-10)]);
  assert.deepEqual(r.grand,total(600,null,null,null));check(r);
 });
});
test('all prices unavailable: retain every row and recorded cost; no fabricated zero',async()=>{
 await withPage(response([row('A','A1',100,null),row('B','B1',200,null)],true),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(100,null,null,null),total(200,null,null,null)]);
  assert.deepEqual(r.grand,total(300,null,null,null));assert.equal(r.rows.length,2);check(r);
 });
});
test('nonfinite, undefined or nonnumeric valuation fields fail closed for totals',async()=>{
 for(const overrides of [{currentPrice:undefined},{currentPrice:NaN},{currentPrice:'12'},{totalValue:Infinity},{totalValue:null},{changeAmount:undefined},{changeAmount:NaN}]){
  const bad={...row('A','A2',100,120),...overrides};
  await withPage(response([row('A','A1',100,110),bad]),async(f,r)=>{assert.deepEqual(r.grand,total(200,null,null,null));check(r);});
 }
});
test('zero-cost fully priced holding shows value and change; percentage N/A',async()=>{
 await withPage(response([row('A','A1',0,25)]),async(f,r)=>{assert.deepEqual(r.grand,total(0,25,25,null));check(r);});
});
test('numeric zero price/value and no change are valid',async()=>{
 await withPage(response([row('A','A1',100,0),row('B','B1',50,50)]),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(100,0,-100,-100),total(50,50,0,0)]);
  assert.deepEqual(r.grand,total(150,50,-100,-100/150*100));check(r);
 });
});
test('sub-cent cost/value: subtotal and grand change exactly reconcile displayed cents',async()=>{
 await withPage(response([row('A','A1',100.004,100.005),row('B','B1',200.006,199.994)]),async(f,r)=>{
  assert.deepEqual(r.subtotals,[total(100,100.01,.01,.01),total(200.01,199.99,-.02,-.02/200.01*100)]);
  assert.deepEqual(r.grand,total(300.01,300,-.01,-.01/300.01*100));check(r);
 });
});
test('fractional shares/average-cost precision, gain, loss, and exact-zero displayed change',async()=>{
 await withPage(response([row('A','A1',100.001,100.004),row('B','B1',1234.56789,1200.12345),row('C','C1',0.004,0.006)]),async(f,r)=>{
  assert.deepEqual(r.subtotals[0],total(100,100,0,0));assert.deepEqual(r.subtotals[2],total(0,.01,.01,null));check(r);
 });
});
test('partial provider flag with all valid valuations retains neutral warning but does not suppress totals',async()=>{
 await withPage(response([row('A','A1',200,210)],true),async(f,r)=>{assert.equal(r.message,warning);assert.deepEqual(r.grand,total(200,210,10,5));check(r);});
});
test('missing price shows reason-neutral explanation even without partial flag',async()=>{
 await withPage(response([row('A','A1',200,null)]),async(f,r)=>{assert.equal(r.message,note);assert.deepEqual(r.grand,total(200,null,null,null));check(r);});
});
test('empty and HTTP failure retain exact old behavior, no totals or stale warning',async()=>{
 for(const [p,status,message] of [[response([]),200,'No inventory found.'],[{message:'Synthetic unavailable'},503,'Error loading inventory: Synthetic unavailable']]){
  const a=await open(p,{status}),b=await open(p,{status,html:old});try{const r=a.capture();assert.deepEqual(r,b.capture());assert.equal(r.message,message);assert.equal(r.content,'');}finally{await a.close();await b.close();}
 }
});
test('refresh partial → complete → all missing → error: reinitialize state, no extra requests',async()=>{
 await withPage(response([row('A','A1',100,90),row('A','A2',200,null)],true),async(f,r)=>{
  assert.equal(r.message,warning+' '+note);assert.deepEqual(r.controls,['Refresh','Print']);
  assert.ok(r.sections.some(([id,display])=>id==='inventorySection'&&display==='block'));
  await f.refresh(response([row('A','A1',100,90),row('A','A2',200,220)]));let n=f.capture();
  assert.equal(n.message,'');assert.deepEqual(n.grand,total(300,310,10,10/300*100));check(n);
  await f.refresh(response([row('A','A1',300,null)],true));n=f.capture();assert.deepEqual(n.grand,total(300,null,null,null));assert.equal(n.message,warning+' '+note);check(n);
  await f.refresh({message:'Synthetic unavailable'},503);n=f.capture();assert.equal(n.content,'');assert.equal(n.message,'Error loading inventory: Synthetic unavailable');
  assert.equal(f.requests.filter(q=>q.path==='/etf/activity/inventory').length,4);
 });
});
test('print control invokes unchanged window.print using current reconciled report, no network',async()=>{
 await withPage(response([row('A','A1',100,120),row('B','B1',100,null)],true),async(f,r)=>{
  const before=f.requests.length;assert.equal(f.print(),1);assert.deepEqual(f.capture(),r);assert.equal(f.requests.length,before);
  assert.deepEqual(r.grand,total(200,null,null,null));check(r);
  assert.equal(src.match(/@media print\s*\{[\s\S]*?<\/style>/)[0],old.match(/@media print\s*\{[\s\S]*?<\/style>/)[0]);
 });
});
