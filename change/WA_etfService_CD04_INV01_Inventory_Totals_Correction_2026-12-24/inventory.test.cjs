'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const root=path.resolve(process.env.WA_INVTOTAL_ROOT||'invtotal_app');
const original=path.resolve(process.env.WA_INVTOTAL_ORIGINAL||'invtotal_original');
const file='httpdocs/etfActivity.html';
const read=base=>fs.readFileSync(path.join(base,file),'utf8');
const src=read(root), old=read(original);
const warning='Some price information may be incomplete. Check provider limits and try again later.';
const note='Subtotals and grand totals for market value and performance exclude holdings with unavailable prices.';
const fake='http://wa-inventory-fixture.invalid';
function row(category,symbol,cost,value){
 return {category,symbol,name:'Synthetic '+symbol,shares:10,avgCostPerShare:cost/10,inventoryCost:cost,
 currentPrice:value===null?null:value/10,totalValue:value,changeAmount:value===null?null:value-cost};
}
function response(data,partial=false){return {message:'Success',data,...(partial?{partial:true,warning:'Synthetic safe warning'}:{})};}
const money=n=>'$'+n.toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2});
const total=(cost,value,change,percent)=>[money(cost),'',value===null?'N/A':money(value),change===null?'N/A':money(change),percent===null?'N/A':percent.toFixed(2)+'%'];
async function open(body,{html=src,status=200}={}){
 const els=new Map(),errors=[],unexpected=[],requests=[];
 let payload=body,http=status;
 const el=id=>{if(!els.has(id))els.set(id,{textContent:'',innerHTML:'',style:{},appendChild(){}});return els.get(id);};
 const document={getElementById:el,querySelectorAll:()=>[],createElement:()=>({})};
 const sandbox={document,localStorage:{getItem:()=> 'SYNTHETIC_FIXTURE_TOKEN'},window:{location:{search:'?section=inventory'}},URLSearchParams,alert:m=>unexpected.push(m),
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
 return {capture,requests,errors,unexpected,async refresh(next,nextStatus=200){payload=next;http=nextStatus;await vm.runInContext('loadInventory()',sandbox);},
 async close(){assert.deepEqual(errors,[]);assert.deepEqual(unexpected,[]);}};
}
async function withPage(data,fn,opts){const f=await open(data,opts);try{await fn(f,await f.capture());}finally{await f.close();}}
test('whole source outside approved loadInventory function is byte-equivalent; actual inline JS parses',()=>{
 const start='async function loadInventory() {', end='// SALES REPORT';
 const split=s=>[s.slice(0,s.indexOf(start)),s.slice(s.indexOf(start),s.indexOf(end)),s.slice(s.indexOf(end))];
 const [a,b,c]=split(src),[x,y,z]=split(old);assert.equal(a,x);assert.equal(c,z);
 // Output row markup, all table headers and footer markup remain exact.
 assert.equal(b.match(/html\.push\(`<tr>[\s\S]+?<\/tr>`\);/)[0],y.match(/html\.push\(`<tr>[\s\S]+?<\/tr>`\);/)[0]);
 const scripts=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)];assert.equal(scripts.length,1);new vm.Script(scripts[0][1]);
});
test('fully priced complete report generated markup exactly equivalent to authoritative original, request path and auth unchanged',async()=>{
 const data=response([row('A','A1',100,120),row('A','A2',300,270),row('B','B1',100,150)]);
 const a=await open(data),b=await open(data,{html:old});
 try{const r=await a.capture(),o=await b.capture();assert.deepEqual(r,o);assert.deepEqual(a.requests,b.requests);
 assert.deepEqual(a.requests.map(q=>[q.method,q.path,q.auth]),[['GET','/etf/category','Bearer SYNTHETIC_FIXTURE_TOKEN'],['GET','/etf/category','Bearer SYNTHETIC_FIXTURE_TOKEN'],['GET','/etf/activity/inventory','Bearer SYNTHETIC_FIXTURE_TOKEN']]);
 assert.deepEqual(r.subtotals,[total(400,390,-10,-2.5),total(100,150,50,50)]);
 assert.deepEqual(r.grand,total(500,540,40,8));assert.equal(r.message,'');}
 finally{await a.close();await b.close();}
});
test('one N/A: subtotals and grand total use priced cost only, unpriced row unchanged, both warning texts retained',async()=>{
 const data=response([row('A','A1',100,120),row('A','A2',300,null),row('B','B1',100,80)],true);
 await withPage(data,async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(400,120,20,20),total(100,80,-20,-20)]);
 assert.deepEqual(r.grand,total(500,200,0,0));assert.equal(r.message,warning+' '+note);assert.ok(r.warningPresent);
 assert.deepEqual(r.rows[1].slice(4),['$300.00','N/A','N/A','N/A','N/A']);
 const oldPage=await open(data,{html:old});try{const o=await oldPage.capture();assert.deepEqual(r.rows,o.rows);assert.deepEqual(o.grand,total(500,null,null,null));}finally{await oldPage.close();}
 });
});
test('multiple missing across categories; weighted percent uses priced basis, not average of subtotals',async()=>{
 await withPage(response([row('A','A1',100,120),row('A','A2',600,null),row('B','B1',400,300),row('B','B2',200,null)],true),async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(700,120,20,20),total(600,300,-100,-25)]);assert.deepEqual(r.grand,total(1300,420,-80,-16));});
});
test('all-unpriced category does not poison grand total',async()=>{
 await withPage(response([row('A','A1',100,null),row('A','A2',200,null),row('B','B1',300,270)],true),async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(300,null,null,null),total(300,270,-30,-10)]);assert.deepEqual(r.grand,total(600,270,-30,-10));});
});
test('all holdings unpriced: costs retained, values and changes N/A; no fabricated zero',async()=>{
 await withPage(response([row('A','A1',100,null),row('B','B1',200,null)],true),async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(100,null,null,null),total(200,null,null,null)]);assert.deepEqual(r.grand,total(300,null,null,null));assert.ok(r.message.includes(note));});
});
test('zero cost priced holding: market value and change shown, percent N/A if priced basis zero',async()=>{
 await withPage(response([row('A','A1',0,25),row('A','A2',200,null)],true),async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(200,25,25,null)]);assert.deepEqual(r.grand,total(200,25,25,null));});
});
test('zero market value and break-even are numeric, not missing',async()=>{
 await withPage(response([row('A','A1',100,0),row('B','B1',50,50)]),async(f,r)=>{
 assert.deepEqual(r.subtotals,[total(100,0,-100,-100),total(50,50,0,0)]);assert.deepEqual(r.grand,total(150,50,-100,-100/150*100));assert.equal(r.message,'');});
});
test('partial provider warning with all prices recovered retains original message and arithmetic',async()=>{
 await withPage(response([row('A','A1',200,210)],true),async(f,r)=>{assert.equal(r.message,warning);assert.deepEqual(r.grand,total(200,210,10,5));});
});
test('missing price note shown even if partial flag omitted',async()=>{
 await withPage(response([row('A','A1',200,null)]),async(f,r)=>{assert.equal(r.message,note);assert.deepEqual(r.grand,total(200,null,null,null));});
});
test('empty inventory and HTTP error retain original messages and no totals',async()=>{
 for(const [p,status,message] of [[response([]),200,'No inventory found.'],[{message:'Synthetic unavailable'},503,'Error loading inventory: Synthetic unavailable']]){
  const a=await open(p,{status}),b=await open(p,{status,html:old});try{const r=await a.capture();assert.deepEqual(r,await b.capture());assert.equal(r.message,message);assert.equal(r.content,'');}finally{await a.close();await b.close();}
 }
});
test('refresh partial → complete → all missing recalculates and clears stale note/values; note and controls retained',async()=>{
 await withPage(response([row('A','A1',100,90),row('A','A2',200,null)],true),async(f,r)=>{
 assert.equal(r.message,warning+' '+note);assert.deepEqual(r.controls,['Refresh','Print']);assert.ok(r.warningPresent);assert.ok(r.sections.some(([id,display])=>id==='inventorySection'&&display==='block'));
 await f.refresh(response([row('A','A1',100,90),row('A','A2',200,220)]));let next=await f.capture();
 assert.equal(next.message,'');assert.deepEqual(next.grand,total(300,310,10,10/300*100));
 await f.refresh(response([row('A','A1',300,null)],true));next=await f.capture();assert.deepEqual(next.grand,total(300,null,null,null));assert.equal(next.message,warning+' '+note);
 assert.equal(f.requests.filter(q=>q.path==='/etf/activity/inventory').length,3);
 });
});
