'use strict';
// Executes actual source sections from both files. No real API/network/database.
// Usage: TZ=America/New_York node test_delete.cjs ORIGINAL FINAL
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const [old,final]=process.argv.slice(2).map(p=>fs.readFileSync(p,'utf8'));
function section(s,a,b){const i=s.indexOf(a),j=s.indexOf(b,i+a.length);assert(i>=0&&j>i);return s.slice(i,j);}
function code(s){return [
 section(s,'        function escapeHtml(value)',"        if ('serviceWorker'"),
 section(s,'        function waLocalPath(url)','        // Function to fetch and render data'),
 section(s,'        async function fetchAndRenderData()','        // Initial data load'),
 section(s,'        function closeAllModals()','        // Fetch all activities for dropdowns'),
 section(s,'        // Delete Button and Modal Logic','// Search Button and Modal Logic')
 ].join('\n');}
const fixture=[
 {WeightID:4,UserWeightID:104,DateWeight:'2026-11-01',Weight:'171.0'},
 {WeightID:1,UserWeightID:101,DateWeight:'2024-02-29',Weight:'170.0'},
 {WeightID:3,UserWeightID:103,DateWeight:'2026-03-08',Weight:'169.5'},
 {WeightID:2,UserWeightID:102,DateWeight:'2026-03-07',Weight:'172.5'},
 {WeightID:5,UserWeightID:105,DateWeight:'2026-11-01',Weight:'171.0'}
];
const links=[{WeightID:2,ActivityID:1},{WeightID:2,ActivityID:2},{WeightID:4,ActivityID:1}];
const activities=[{ActivityID:1,Activity:'Walk & run'},{ActivityID:2,Activity:'<Cycle>'}];
const clone=x=>JSON.parse(JSON.stringify(x));
class El{
 constructor(){this.children=[];this.style={display:'none'};this.textContent='';this.value='';this.hidden=false;const set=new Set();this.classList={add:v=>set.add(v),contains:v=>set.has(v)};}
 set innerHTML(v){this.html=v;this.children=[];}
 get innerHTML(){return this.html||'';}
 appendChild(el){this.children.push(el);return el;}
}
function setup(source,{data=fixture,range=null,deleteStatus=200,success=true,network=false}={}){
 const els={}, get=id=>els[id]??=new El, table=get('table'), chart=get('weightChart');
 chart.clientWidth=640;chart.clientHeight=240;
 let rows=clone(data), requests=[], alerts=[], logs=[], assignmentCount=0, handler, resets=0;
 Object.defineProperty(get('deleteForm'),'onsubmit',{get:()=>handler,set:f=>{assignmentCount++;handler=f;}});
 get('deleteForm').reset=()=>{resets++;get('deleteStartDate').value='';get('deleteEndDate').value='';};
 const reply=(status,body)=>({ok:status>=200&&status<300,status,json:async()=>clone(body),clone:()=>reply(status,body)});
 const ctx={
  BASE_URL:'http://fixture.invalid',window:{location:{origin:'http://fixture.invalid'}},
  URL,URLSearchParams,Headers,Date,TypeError,Error,navigator:{onLine:true},
  dateRangeSelection:range?'range':'all',startDate:range?.[0]??null,endDate:range?.[1]??null,
  earliestDate:null,latestDate:null,
  document:{getElementById:get,querySelector:q=>{assert.equal(q,'#combinedTable tbody');return table;},createElement:()=>new El},
  alert:x=>alerts.push(x),console:{info:(...x)=>logs.push(x.map(String)),error:(...x)=>logs.push(x.map(String))},
  ...Object.fromEntries(['dateRangeModal','colorModal','addWeightModal','addActivityModal','editModal','editWeightModal'].map(x=>[x,get(x)])),
  WA:{api:{request:async(path,opt)=>{
   const url=new URL(path,'http://fixture.invalid'),method=opt.method||'GET';
   requests.push({method,path,body:opt.body??null,contentType:opt.headers.get('Content-Type'),authorization:opt.headers.get('Authorization')});
   if(method==='DELETE'){
    assert.equal(url.pathname,'/weights/range');
    if(network)throw new TypeError('synthetic network error');
    if(deleteStatus!==200)return reply(deleteStatus,{error:'Synthetic failure'});
    if(!success)return reply(200,{success:false});
    const {startDate,endDate}=JSON.parse(opt.body);
    const previous=rows.length;rows=rows.filter(w=>w.DateWeight<startDate||w.DateWeight>endDate);
    return reply(200,{success:true,message:(previous-rows.length)+' weight entries deleted successfully'});
   }
   assert.equal(method,'GET');
   if(url.pathname==='/weights'){
    const a=url.searchParams.get('startDate'),b=url.searchParams.get('endDate');
    return reply(200,rows.filter(w=>(!a||w.DateWeight>=a)&&(!b||w.DateWeight<=b)));
   }
   if(url.pathname==='/weightActivities')return reply(200,links);
   if(url.pathname==='/activities')return reply(200,activities);
   throw Error('Unexpected request '+path);
  }}}
 };
 vm.createContext(ctx);vm.runInContext(code(source),ctx);
 const e={preventDefault(){this.prevented=true;}};
 return {ctx,get,requests,alerts,logs,assignments:()=>assignmentCount,resets:()=>resets,rows:()=>clone(rows),
   open:()=>get('btnDelete').onclick(),cancel:()=>get('cancelDelete').onclick(),
   render:()=>ctx.fetchAndRenderData(),
   submit:async(a,b)=>{get('deleteStartDate').value=a;get('deleteEndDate').value=b;e.prevented=false;await handler(e);assert(e.prevented);},
   writes:()=>requests.filter(x=>x.method==='DELETE'),
   snapshot:()=>({rows:table.children.map(x=>[x.classList.contains('expandable-row'),x.innerHTML]),chart:chart.innerHTML,label:get('dateRangeLabel').textContent,earliest:ctx.earliestDate,latest:ctx.latestDate}),
   state:()=>({modal:get('deleteModal').style.display,error:get('deleteError').textContent,start:get('deleteStartDate').value,end:get('deleteEndDate').value,alerts:clone(alerts),requests:clone(requests)})
 };
}
function expectedRequest(a,b){return {method:'DELETE',path:'/weights/range',body:JSON.stringify({startDate:a,endDate:b}),contentType:'application/json',authorization:null};}
let count=0;
async function test(name,fn){await fn();console.log('PASS '+(++count)+' '+name);}
async function ready(source,opt){const x=setup(source,opt);await x.render();return x;}
async function main(){
 await test('baseline reproduces observed toISOString failure; revised opens blank, resets stale values/errors and closes other modals',async()=>{
  const a=await ready(old),b=await ready(final);
  assert.equal(a.assignments(),2);assert.equal(b.assignments(),1);
  assert.throws(()=>a.open(),/earliestDate.toISOString is not a function/);
  for(const id of ['dateRangeModal','colorModal','addWeightModal','addActivityModal','editModal','editWeightModal']) b.get(id).style.display='flex';
  b.get('deleteStartDate').value='2026-03-07';b.get('deleteEndDate').value='2026-03-08';b.get('deleteError').textContent='stale';
  b.open();assert.deepEqual([b.state().modal,b.state().start,b.state().end,b.state().error],['flex','','','']);assert.equal(b.resets(),1);
  for(const id of ['dateRangeModal','colorModal','addWeightModal','addActivityModal','editModal','editWeightModal']) assert.equal(b.get(id).style.display,'none');
  b.cancel();assert.equal(b.state().modal,'none');assert.equal(b.writes().length,0);
  b.open();assert.equal(b.resets(),2);assert.equal(b.state().start,'');assert.equal(b.state().end,'');
 });
 const cases=[
 ['both missing','','','Both start and end dates are required.'],
 ['start missing','','2026-03-08','Both start and end dates are required.'],
 ['end missing','2026-03-08','','Both start and end dates are required.'],
 ['reversed range','2026-03-08','2026-03-07','Start date cannot be after end date.'],
 ['before lower boundary','2024-02-28','2026-03-07','Selected dates are outside the available data range.'],
 ['after upper boundary','2026-03-08','2026-11-02','Selected dates are outside the available data range.'],
 ['both before lower boundary','2023-01-01','2023-12-31','Selected dates are outside the available data range.'],
 ['both after upper boundary','2026-11-02','2026-11-03','Selected dates are outside the available data range.'],
 ['noncanonical input','2026-3-07','2026-03-08','Dates must use YYYY-MM-DD format.'],
 ['five-digit year','2026-03-07','10000-01-01','Dates must use YYYY-MM-DD format.'],
 ];
 for(const [name,a,b,message] of cases)await test(name+' rejected, no DELETE or refresh',async()=>{
   const x=await ready(final);x.open();const n=x.requests.length;await x.submit(a,b);
   assert.equal(x.state().error,message);assert.equal(x.state().modal,'flex');assert.equal(x.requests.length,n);assert.equal(x.writes().length,0);assert.deepEqual(x.rows(),fixture);
 });
 await test('original boundary bug reproduced: outside range actually reaches synthetic API',async()=>{
  const x=await ready(old,{deleteStatus:404});await x.submit('2024-02-28','2026-11-02');
  assert.deepEqual(x.writes(),[expectedRequest('2024-02-28','2026-11-02')]);
 });
 for(const [name,a,b] of [
  ['inclusive earliest/leap day','2024-02-29','2024-02-29'],
  ['inclusive latest/fall DST transition','2026-11-01','2026-11-01'],
  ['exact complete bounds','2024-02-29','2026-11-01'],
  ['spring DST transition and offscreen interior record','2026-03-07','2026-03-08'],
  ['valid range without matching rows, existing server error path','2026-03-01','2026-03-02']
 ])await test(name+' request/response/refresh differential parity',async()=>{
  const options=name.includes('without matching')?{deleteStatus:404}:{};
  const x=await ready(old,options),y=await ready(final,options);
  const initial=x.snapshot();assert.deepEqual(y.snapshot(),initial);
  await x.submit(a,b);await y.submit(a,b);
  assert.deepEqual(y.writes(),[expectedRequest(a,b)]);
  assert.deepEqual(y.requests,x.requests);assert.deepEqual(y.rows(),x.rows());assert.deepEqual(y.snapshot(),x.snapshot());assert.deepEqual(y.alerts,x.alerts);
  assert.equal(y.state().error,x.state().error);
  const ids=y.snapshot().rows.filter(r=>!r[0]).map(r=>Number(r[1].match(/<td>(\d+)<\/td>/)[1]));
  const expected=y.rows().slice().sort((a,b)=>b.DateWeight.localeCompare(a.DateWeight)).map(w=>w.UserWeightID);
  assert.deepEqual(ids,expected);
 });
 await test('successful modal flow: one DELETE, success alert, close, actual refresh with remaining newest-first rows and unchanged group/weight calculations',async()=>{
  const y=await ready(final);y.open();await y.submit('2026-03-08','2026-03-08');
  assert.deepEqual(y.writes(),[expectedRequest('2026-03-08','2026-03-08')]);
  assert.equal(y.state().modal,'none');assert.deepEqual(y.alerts,['1 weight entries deleted successfully']);
  assert.deepEqual(y.requests.slice(4).map(q=>q.path).sort(),['/activities','/weightActivities','/weights']);
  const main=y.snapshot().rows.filter(r=>!r[0]);
  assert.deepEqual(main.map(r=>Number(r[1].match(/<td>(\d+)<\/td>/)[1])),[104,105,102,101]);
  assert.match(main[0][1],/class="decrease">-1.5/);assert.match(main[2][1],/class="increase">2.5/);
  assert.equal(y.snapshot().rows.filter(r=>r[0]).length,2);
 });
 await test('filtered-result boundaries enforced, not viewport position',async()=>{
  const y=await ready(final,{range:['2026-03-01','2026-03-31']});
  assert.deepEqual([y.snapshot().earliest,y.snapshot().latest],['2026-03-07','2026-03-08']);
  y.open();await y.submit('2026-03-06','2026-03-08');assert.equal(y.writes().length,0);
  await y.submit('2026-03-07','2026-03-08');assert.deepEqual(y.writes(),[expectedRequest('2026-03-07','2026-03-08')]);
  assert(y.requests.some(r=>r.path==='/weights?startDate=2026-03-01&endDate=2026-03-31'));
 });
 await test('no bounds: preserve owner-approved ability to submit a range; synthetic server may reject',async()=>{
  const a=await ready(old,{data:[],deleteStatus:404}),b=await ready(final,{data:[],deleteStatus:404});
  assert.equal(b.snapshot().earliest,null);assert.equal(b.snapshot().latest,null);
  a.open();b.open();await a.submit('2026-03-07','2026-03-08');await b.submit('2026-03-07','2026-03-08');
  assert.deepEqual(b.writes(),[expectedRequest('2026-03-07','2026-03-08')]);assert.deepEqual(b.state(),a.state());
 });
 for(const status of [400,401,403,404,423,500])await test('HTTP '+status+' error parity; modal stays open, no refresh or simulated deletion',async()=>{
  const a=await ready(old,{deleteStatus:status}),b=await ready(final,{deleteStatus:status});
  a.get('deleteModal').style.display='flex';b.open();await a.submit('2026-03-07','2026-03-08');await b.submit('2026-03-07','2026-03-08');
  assert.deepEqual(b.state(),a.state());assert.deepEqual(b.rows(),fixture);assert.equal(b.requests.length,4);
  assert.equal(b.state().error,status===401?'Please log in to use Weights.':status===403?'Your subscription does not include Weights.':'Synthetic failure');
 });
 for(const [label,options] of [['network rejection',{network:true}],['success:false',{success:false}]])await test(label+' behavior parity, no refresh or simulated deletion',async()=>{
  const a=await ready(old,options),b=await ready(final,options);
  a.get('deleteModal').style.display='flex';b.open();await a.submit('2026-03-07','2026-03-08');await b.submit('2026-03-07','2026-03-08');
  assert.deepEqual(b.state(),a.state());assert.deepEqual(b.rows(),fixture);assert.equal(b.requests.length,4);
 });
 console.log(count+'/'+count+' PASS in '+Intl.DateTimeFormat().resolvedOptions().timeZone+' (Node VM, synthetic DOM/API only)');
}
main().catch(e=>{console.error(e);process.exitCode=1;});
