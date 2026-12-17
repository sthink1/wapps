'use strict';
// Offline differential test. Usage: node test_weights.cjs ORIGINAL FINAL
const fs = require('node:fs'), vm = require('node:vm'), assert = require('node:assert/strict');
const [original, final] = process.argv.slice(2).map(p=>fs.readFileSync(p,'utf8'));
const section = (s, start, end) => {
  const a=s.indexOf(start), b=s.indexOf(end,a+start.length);
  assert(a>=0&&b>a); return s.slice(a,b);
};
const extract = s => section(s,'        function escapeHtml(value)',"        if ('serviceWorker'")+
 section(s,'        async function fetchAndRenderData()','        // Initial data load')+
 section(s,'        function toggleExpandRow(mainRow)','        // Delete Button and Modal Logic')+
 section(s,'        dateRangeForm.onsubmit = async','        // Color Selection Modal Logic') ;
const handlers = s => extract(s)+
 section(s,'        addWeightForm.onsubmit = async','        function toggleExpandRow(mainRow)')+
 section(s,"        document.getElementById('submitEditWeight').addEventListener",'        // Handle the "CANCEL" button')+
 section(s,'        deleteForm.onsubmit = async (e) => {\r\n            e.preventDefault();','// Search Button and Modal Logic')+
 section(s,'searchForm.onsubmit = async','// Print results');
const fixture = [
 {WeightID:4,UserWeightID:104,DateWeight:'2026-12-12',Weight:'171.0'},
 {WeightID:2,UserWeightID:102,DateWeight:'2026-11-10',Weight:'172.5'},
 {WeightID:5,UserWeightID:105,DateWeight:'2026-12-12',Weight:'171.0'},
 {WeightID:1,UserWeightID:101,DateWeight:'2026-10-01',Weight:'170.0'},
 {WeightID:3,UserWeightID:103,DateWeight:'2026-11-20',Weight:'169.5'}];
const links=[{WeightID:1,ActivityID:1},{WeightID:2,ActivityID:1},{WeightID:2,ActivityID:2},{WeightID:4,ActivityID:2},{WeightID:4,ActivityID:3},{WeightID:5,ActivityID:99}];
const activities=[{ActivityID:1,Activity:'Walk & run'},{ActivityID:2,Activity:'<Cycle>'},{ActivityID:3,Activity:'Swim "laps"'}];
const clone=x=>JSON.parse(JSON.stringify(x));
class El {
 constructor(){this.children=[];this.style={};this.attrs={};this.textContent='';this.hidden=false;this.value='';const set=new Set;this.classList={add:x=>set.add(x),contains:x=>set.has(x)};this.listeners={};}
 set innerHTML(v){this.html=v;this.children=[];}
 get innerHTML(){return this.html||'';}
 appendChild(x){if(x.parentNode){const a=x.parentNode.children;a.splice(a.indexOf(x),1);}x.parentNode=this;this.children.push(x);return x;}
 get nextSibling(){return this.parentNode?.children[this.parentNode.children.indexOf(this)+1];}
 get childNodes(){return this.children;}
 querySelector(q){if(q==='.m-button'){return this.button??=new El;}return null;}
 getAttribute(k){return this.attrs[k]??'false';}
 setAttribute(k,v){this.attrs[k]=String(v);}
 addEventListener(k,f){this.listeners[k]=f;}
}
function setup(source, weights=fixture) {
 let data=clone(weights), status=200, offline=false, selected='all', editRows=[];
 const nodes={}, get=id=>nodes[id]??=new El, table=get('table'), chart=get('weightChart'), calls=[], alerts=[], logs=[], stored={};
 chart.clientWidth=640;chart.clientHeight=240;
 const form=get('addWeightForm');form.dateWeight={value:'2026-12-17'};form.weight={value:'173.2'};
 const response=(obj,s=200)=>({ok:s>=200&&s<300,status:s,json:async()=>clone(obj)});
 const c={BASE_URL:'http://fixture.invalid',URLSearchParams,Date,TypeError,Error, navigator:{onLine:true},
   console:{info:(...x)=>logs.push(x.map(String)),error:(...x)=>logs.push(x.map(String))},
   document:{getElementById:get,createElement:()=>new El,querySelector:q=>q==='#combinedTable tbody'?table:{value:selected},querySelectorAll:q=>q==='.change-checkbox:checked'?editRows:q==='#editWeightTableBody tr'?editRows:[]},
   dateRangeSelection:'all',startDate:null,endDate:null,earliestDate:null,latestDate:null,
   dateRangeForm:get('dateRangeForm'),dateRangeModal:get('dateRangeModal'),localStorage:{setItem:(k,v)=>stored[k]=v},alert:x=>alerts.push(x),
   addWeightForm:form,activityCount:0,validateUniqueActivities:()=>true,triggerConfetti:()=>logs.push(['confetti']),addWeightModal:get('addWeightModal'),closeAllModals:()=>logs.push(['close']),
   deleteForm:get('deleteForm'),deleteModal:get('deleteModal'),deleteError:get('deleteError'),
   searchForm:get('searchForm'),weightError:get('weightError'),activityError:get('activityError'),dateError:get('dateError'),searchResults:get('searchResults'),searchResultsBody:get('searchResultsBody'),
   weightCheckbox:{checked:true},activityCheckbox:{checked:false},dateCheckbox:{checked:false},weightInput:{value:'171'},activitySelect:{value:''},dateInput:{value:''},
   authenticatedResponse:async (url,opt={})=>{
     const path=new URL(url),method=opt.method||'GET';calls.push([method,path.pathname+path.search,opt.body||null]);
     if(offline)throw new TypeError('offline');
     if(path.pathname==='/weights'&&method==='GET'){
       if(status!==200)return response({},status);
       const a=path.searchParams.get('startDate'),b=path.searchParams.get('endDate');
       return response(data.filter(w=>(!a||w.DateWeight>=a)&&(!b||w.DateWeight<=b)));
     }
     if(path.pathname==='/weightActivities')return response(links);
     if(path.pathname==='/activities')return response(activities);
     if(path.pathname==='/weights'&&method==='POST'){const v=JSON.parse(opt.body);data.push({WeightID:9,UserWeightID:109,...v});return response({success:true});}
     throw Error('Unexpected URL '+url);
   },
   makeAuthenticatedRequest:async(url,opt)=>{
     const path=new URL(url);calls.push([opt.method,path.pathname+path.search,opt.body||null]);
     if(opt.method==='PUT'){const id=+path.pathname.split('/')[2];Object.assign(data.find(x=>x.UserWeightID===id),JSON.parse(opt.body));return {success:true};}
     if(opt.method==='DELETE'){const {startDate,endDate}=JSON.parse(opt.body);data=data.filter(x=>x.DateWeight<startDate||x.DateWeight>endDate);return {success:true};}
     if(path.pathname==='/weights/search')return clone(data.filter(x=>Number(x.Weight)===171).sort((a,b)=>a.DateWeight.localeCompare(b.DateWeight)));
     throw Error('Unexpected request');
   }
 };
 vm.createContext(c);vm.runInContext(handlers(source),c);
 const wait=()=>new Promise(resolve=>setImmediate(resolve));
 const event={preventDefault(){}};
 return {c,get,table,calls,alerts,logs,stored,data:()=>data,
   render:()=>c.fetchAndRenderData(),
   range:async (type,a='',b='')=>{selected=type;get('startDate').value=a;get('endDate').value=b;await c.dateRangeForm.onsubmit(event);},
   add:async()=>{await form.onsubmit(event);await wait();},
   edit:async(id,date)=>{get('displayEditWeightId').textContent=String(id);editRows=[{querySelector:q=>q==='.change-checkbox'?{checked:true,dataset:{type:'date'}}:q==='.change-input'?{value:date}:{textContent:''}}];await get('submitEditWeight').listeners.click();await wait();},
   del:async(a,b)=>{get('deleteStartDate').value=a;get('deleteEndDate').value=b;await c.deleteForm.onsubmit(event);},
   search:()=>c.searchForm.onsubmit(event),
   error:(s,off=false)=>{status=s;offline=off;c.navigator.onLine=!off;},
   result:()=>({chart:chart.innerHTML,label:get('dateRangeLabel').textContent,earliest:c.earliestDate,latest:c.latestDate,error:get('weightsLoadError').textContent,hidden:get('weightsLoadError').hidden,calls:clone(calls),alerts:clone(alerts),logs:clone(logs),stored:clone(stored)})
 };
}
const groups=t=>{let list=[];for(const r of t.children){if(!r.classList.contains('expandable-row')){const id=Number(r.innerHTML.match(/<td>(\d+)<\/td>/)[1]);list.push({id,rows:[]});}assert(list.length);list.at(-1).rows.push(r.innerHTML);}return list;};
let passed=0;
function check(name,a,b,ids){
 const x=groups(a.table),y=groups(b.table);
 assert.deepEqual(y.map(g=>g.id),ids);
 assert.deepEqual(y,ids.map(id=>x.find(g=>g.id===id)));
 assert.equal(x.length,y.length);
 assert.deepEqual(b.result(),a.result());
 console.log('PASS '+(++passed)+' '+name+' final IDs='+ids.join(','));
}
async function main(){
 let a=setup(original),b=setup(final);
 const both=async(fn)=>{await fn(a);await fn(b);};
 await both(x=>x.render());check('unsorted input; ties; grouped activities; chart/date/error/API parity',a,b,[104,105,103,102,101]);
 const r=groups(b.table);assert.match(r[0].rows[0],/class="increase">1.5/);assert.match(r[1].rows[0],/class="noChange">0.0/);assert.match(r[2].rows[0],/class="decrease">-3.0/);assert.match(r[4].rows[0],/class="noChange">N\/A/);assert.match(r[0].rows[1],/&lt;Cycle&gt;/);assert.match(r[3].rows[1],/Walk &amp; run/);assert.match(r[1].rows[0],/Unknown/);
 console.log('PASS '+(++passed)+' independent chronological delta, escaping, missing activity assertions');
 for(const x of [a,b]){
   const row=x.table.children.find(e=>e.innerHTML.includes('<td>104</td>'));
   x.c.toggleExpandRow(row);
   assert.equal(row.querySelector('.m-button').getAttribute('aria-expanded'),'true');
   assert(x.table.children.filter(e=>e.classList.contains('expandable-row')).every(e=>e.style.display==='table-row'));
   x.c.toggleExpandRow(row);
   assert(x.table.children.filter(e=>e.classList.contains('expandable-row')).every(e=>e.style.display==='none'));
 }
 console.log('PASS '+(++passed)+' existing Multiple toggle expands/collapses all child rows in both versions');
 await both(x=>x.range('range','2026-11-10','2026-11-20'));check('actual date-range submit & filtered response',a,b,[103,102]);assert.equal(b.result().earliest,'2026-11-10');assert.equal(b.result().latest,'2026-11-20');
 await both(x=>x.range('all'));check('actual all-dates submit restores full table',a,b,[104,105,103,102,101]);
 await both(x=>x.range('month'));check('actual month submit based on latest date',a,b,[104,105,103]);
 await both(x=>x.range('all'));
 await both(x=>x.add());check('actual add submit with synthetic successful POST & refresh',a,b,[109,104,105,103,102,101]);assert.equal(b.calls.filter(x=>x[0]==='POST').length,1);
 await both(x=>x.edit(101,'2026-12-18'));check('actual edit submit with synthetic successful PUT & refresh',a,b,[101,109,104,105,103,102]);assert.equal(b.calls.filter(x=>x[0]==='PUT').length,1);
 await both(x=>x.del('2026-12-17','2026-12-18'));check('actual delete submit with synthetic successful DELETE & refresh',a,b,[104,105,103,102]);assert.equal(b.calls.filter(x=>x[0]==='DELETE').length,1);
 await both(x=>x.search());assert.deepEqual(b.get('searchResultsBody').children.map(x=>x.innerHTML),a.get('searchResultsBody').children.map(x=>x.innerHTML));check('actual search submit (separate result order and markup unchanged)',a,b,[104,105,103,102]);
 for(const status of [401,403,423,500]){await both(async x=>{x.error(status);await x.render();});check('HTTP '+status+' error and existing table preserved',a,b,[104,105,103,102]);assert.equal(b.result().hidden,false);}
 await both(async x=>{x.error(200,true);await x.render();});check('offline/network failure',a,b,[104,105,103,102]);
 await both(async x=>{x.error(200);await x.render();});check('recovery and repeat refresh after error',a,b,[104,105,103,102]);assert.equal(b.result().hidden,true);
 for(const [name,rows,ids] of [['empty',[],[]],['single',[fixture[0]],[104]],['same-date-only',[fixture[2],fixture[0]],[105,104]]]){
   a=setup(original,rows);b=setup(final,rows);await a.render();await b.render();check(name+' baseline chart/label parity',a,b,ids);
 }
 console.log(passed+'/'+passed+' differential test cases PASS (Node VM, synthetic DOM/API; not live browser/backend)');
}
main().catch(e=>{console.error(e);process.exitCode=1;});
