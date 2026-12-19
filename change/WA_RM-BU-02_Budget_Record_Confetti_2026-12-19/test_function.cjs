/* Run: node test_function.cjs ORIGINAL_HTTPDOCS FINAL_HTTPDOCS
   Real inline application scripts; synthetic DOM, token and fetch fixtures only. */
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict');
const [orig,final,helperFile]=process.argv.slice(2);
const helper=fs.readFileSync(helperFile,"utf8");
const cfgs={
'BinForm.html':['In','in','UserInID',true],
'BoutForm.html':['Out','out','UserOutID',true],
'BsubscriptionForm.html':['Subscription','subscriptions','UserSubscriptionID',false],
'BloanForm.html':['Loan','loans','UserLoanID',false],
'BleaseRentForm.html':['Lease/Rent','lease-rent','UserLeaseRentID',false],
'BestimateAllowanceForm.html':['Estimate/Allowance','estimates','UserEstimateID',true],
'BcardForm.html':['Credit Card','cards','UserCardID',false]};
const clone=x=>JSON.parse(JSON.stringify(x));
const wait=ms=>new Promise(r=>setTimeout(r,ms));
function boot(dir,name,cfg){
 const [label,route,key,desc]=cfg,endpoint='/budget/'+route;
 const file=fs.readFileSync(path.join(dir,name),'utf8'),script=file.match(/<script>([\s\S]*?)<\/script>/)[1];
 const elements={},log=[],scrolls=[],events=[],timers=[],warnings=[],state={row:null,failMethod:null,failList:false,failDesc:false,descDelay:0,listDelay:0,confirm:true};
 let resets=0;
 function el(id,tag='div'){
   let value='',html='',text='',classes=new Set();
   const e={id,tagName:tag.toUpperCase(),checked:false,style:{},dataset:{},children:[],handlers:{},get value(){return value},set value(v){value=String(v??'')},
    get textContent(){return text},set textContent(v){text=String(v)},
    get innerHTML(){return html},set innerHTML(v){html=v;this.children=[]},
    get options(){return this.children},
    className:'',classList:{add:x=>classes.add(x),remove:x=>classes.delete(x),contains:x=>classes.has(x)},
    addEventListener(k,fn){this.handlers[k]=fn},appendChild(c){this.children.push(c)},querySelectorAll(){return []},
    scrollIntoView(o){scrolls.push({id,options:clone(o),message:elements.formMessage.textContent});events.push(['scroll',id])},
    reset(){resets++;for(const k of inputs){elements[k].value=defaults[k].value;elements[k].checked=defaults[k].checked}},
    click(){return this.handlers.click?.({target:this,preventDefault(){}})}};
   return e;
 }
 const inputs=[],defaults={};
 for(const m of file.matchAll(/<(\w+)\b([^>]*\bid="([^"]+)"[^>]*)>/g)){
   const [,tag,attrs,id]=m;
   if(elements[id])continue;
   const e=elements[id]=el(id,tag);
   if(['input','select','textarea'].includes(tag)){
     inputs.push(id);e.value=attrs.match(/\bvalue="([^"]*)"/)?.[1]||'';e.checked=/\bchecked\b/.test(attrs);
     if(id==='inOrOut')e.value='In';
     if(id==='frequencyType')e.value='OneTime';
     defaults[id]={value:e.value,checked:e.checked};
   }
 }
 const get=id=>elements[id]||(elements[id]=el(id));
 const location={hostname:'localhost',port:'8080',origin:'http://localhost:8080',href:'',search:''};
 const document={handlers:{},getElementById:get,createElement:tag=>el('',tag),querySelectorAll:s=>s==='#recordsBody tr'?get('recordsBody').children:[],querySelector:s=>s.includes('recordsBody')?get('recordsBody').children[0]:null,addEventListener(k,fn){this.handlers[k]=fn}};
 const response=(ok,obj,status=ok?200:400)=>({ok,status,json:async()=>clone(obj)});
 async function fetch(url,options={}){
  const u=new URL(url),method=options.method||'GET',body=options.body?JSON.parse(options.body):null;
  log.push({method,path:u.pathname+u.search,body,headers:clone(options.headers||{})});events.push(['request',method,u.pathname]);
  if(method!=='GET'){
    if(u.pathname==='/budget/descriptions')return response(true,{message:'Synthetic description created'},201);
    if(state.mutationDelay)await wait(state.mutationDelay);
    events.push(['response',method]);
    if(state.failMethod===method)return response(false,{error:'Synthetic rejection(be)'});
    if(method==='DELETE')state.row=null;
    else state.row={...body,[key]:7};
    return response(true,{message:'Budget record '+({POST:'created',PUT:'updated',DELETE:'deleted'}[method])+'(be)'},method==='POST'?201:200);
  }
  if(u.pathname==='/budget/descriptions'){await wait(state.descDelay);return state.failDesc?response(false,{error:'Synthetic description read failure(be)'},503):response(true,[{Description:'Synthetic item'}])}
  if(u.pathname===endpoint){await wait(state.listDelay);return state.failList?response(false,{error:'Synthetic table read failure(be)'},503):response(true,state.row?[state.row]:[])}
  if(u.pathname===endpoint+'/7')return response(true,state.row);
  throw Error('Unexpected endpoint '+u.pathname);
 }
 const env={...elements,document,navigator:{},location,URLSearchParams,localStorage:{getItem:k=>'synthetic-token'},fetch,confirm:()=>state.confirm,alert:()=>{},console:{...console,warn:(...a)=>warnings.push(a[0])},scrollTo:o=>scrolls.push({id:'window',options:clone(o)}),setTimeout:(cb,ms)=>{if(ms===1500){events.push(['timer',ms]);if(state.realTimer)return setTimeout(cb,ms);timers.push(cb);return 1}return setTimeout(cb,ms)},clearTimeout,confetti:options=>{events.push(['confetti',clone(options)]);if(state.throwAnimation)throw Error('synthetic effect error')}};env.window=env;
 vm.createContext(env);vm.runInContext(helper,env,{filename:'confetti.js'});vm.runInContext(script,env,{filename:name});
 function fill(){
  for(const id of inputs){const e=get(id);if(['freqBegin','freqEnd','frequencyType','frequencySummary','occurrenceCount','newDescription'].includes(id))continue;
    if(/date/i.test(id))e.value=/end/i.test(id)?'2027-12-31':'2026-12-19';
    else if(id==='last4')e.value='1234';
    else if(id==='inOrOut')e.value='In';
    else if(id==='alternativeAmount')e.value='25.1';
    else if(/amount|balance|minimumDue|creditLine/i.test(id))e.value='10.1';
    else e.value='Synthetic item';
    if(['active','estimated','loanEstimated','paymentEstimated','autoRenew','includePayment'].includes(id))e.checked=true;
  }
 }
 const run=async(id,event)=>{const e=get(id);assert(e.handlers[event],id+':'+event);await e.handlers[event]({preventDefault(){},target:e});await wait(15)};
 const mutations=()=>log.filter(x=>['POST','PUT','DELETE'].includes(x.method));
 const msg=()=>get('formMessage').textContent,cls=()=>get('formMessage').className;
 return {get,fill,run,log,scrolls,events,timers,warnings,state,mutations,msg,cls,doc:document,context:env,resets:()=>resets,read:expr=>vm.runInContext(expr,env)};
}
const until=async predicate=>{for(let i=0;i<200;i++){if(predicate())return;await wait(2)}throw Error('Timed out waiting for expected event')};
const spray=b=>b.events.filter(x=>x[0]==='confetti');
const expected={particleCount:300,spread:180,origin:{x:0,y:1},colors:['#007bff','#f80738','#f0f20d']};
const init=async(dir,n,cfg)=>{const b=boot(dir,n,cfg);await b.doc.handlers.DOMContentLoaded();await wait(5);return b};
const submit=b=>b.run('entryForm','submit');
const assertReveal=(b,msg,kind='success')=>{assert.equal(b.msg(),msg);assert.equal(b.cls(),'message show '+kind);assert.deepEqual(b.scrolls.at(-1),{id:'formMessage',options:{block:'start',behavior:'auto'},message:msg})};
async function cycle(dir,name,cfg,revised){
 const [label,route,key]=cfg,b=await init(dir,name,cfg);
 b.fill();b.state.mutationDelay=30;
 const p=submit(b);await wait(5);assert.equal(spray(b).length,0);assert.equal(b.scrolls.length,0);
 if(revised){
  await until(()=>b.timers.length===1);
  assert.deepEqual(spray(b),[['confetti',expected]]);
  assert(b.events.findIndex(x=>x[0]==='response'&&x[1]==='POST')<b.events.findIndex(x=>x[0]==='confetti'));
  await until(()=>b.get('recordsBody').children.length===1);
  assert.equal(b.scrolls.length,0);assert.equal(b.msg(),'');
  b.timers.shift()();
 }
 await p;assertReveal(b,label+' record created');assert.equal(b.mutations().length,1);
 assert.equal(b.get('recordsBody').children.length,1);assert.equal(b.get('saveBtn').textContent,'Save');
 await b.get('recordsBody').children[0].handlers.click();await wait(5);
 assert.equal(b.read('selectedId'),7);b.get('note').value='Changed note';
 await submit(b);assertReveal(b,label+' record updated');assert.equal(b.timers.length,0);
 await b.get('recordsBody').children[0].handlers.click();
 b.state.confirm=false;await b.run('deleteBtn','click');assert.equal(b.mutations().length,2);
 b.state.confirm=true;await b.run('deleteBtn','click');assertReveal(b,label+' record deleted');assert.equal(b.get('recordsBody').children.length,0);
 assert.equal(b.timers.length,0);assert.equal(spray(b).length,revised?1:0);assert.equal(b.mutations().length,3);
 return clone(b.mutations());
}
async function cases(name,cfg){
 const label=cfg[0];let b=await init(final,name,cfg);
 if(cfg[3]){
  b.get('newDescription').value='Synthetic description';await b.run('saveDescription','click');
  assert.equal(b.mutations().length,1);assert.equal(b.mutations()[0].path,'/budget/descriptions');assert.equal(spray(b).length,0);assert.equal(b.timers.length,0);assert.equal(b.msg(),'');
  b=await init(final,name,cfg);
 }
 await submit(b);assert.equal(b.mutations().length,0);assert.equal(spray(b).length,0);assert.match(b.cls(),/error/);
 b.fill();b.state.failMethod='POST';await submit(b);assert.equal(b.msg(),'Synthetic rejection');assert.equal(spray(b).length,0);assert.equal(b.timers.length,0);assert.equal(b.get('note').value,'Synthetic item');
 // Missing dependency and synchronous failure must not delay or mislabel an accepted mutation.
 for(const mode of ['missing-library','missing-helper','throw']){
  b=await init(final,name,cfg);b.fill();
  if(mode==='missing-library')delete b.context.confetti;
  if(mode==='missing-helper')b.context.triggerConfetti=undefined;
  if(mode==='throw')b.state.throwAnimation=true;
  await submit(b);assertReveal(b,label+' record created');assert.equal(b.timers.length,0);assert.equal(b.mutations().length,1);
  assert.equal(spray(b).length,mode==='throw'?1:0);assert.equal(b.warnings.length,mode==='throw'?1:0);
 }
 // Confirmed POST, normal refresh warning and exceptional refresh path, both await celebration.
 for(const mode of ['failed-list','slow-list','throw-refresh']){
  b=await init(final,name,cfg);b.fill();
  if(mode==='failed-list'){b.state.failList=true;if(cfg[3])b.state.failDesc=true;}
  if(mode==='slow-list')b.state.listDelay=80;
  if(mode==='throw-refresh')b.get('entryForm').reset=()=>{throw Error('synthetic reset exception')};
  const p=submit(b);await until(()=>b.timers.length===1);assert.equal(spray(b).length,1);assert.equal(b.scrolls.length,0);
  if(mode==='slow-list'){b.timers.shift()();await wait(10);assert.equal(b.scrolls.length,0);}
  else {await wait(15);assert.equal(b.scrolls.length,0);b.timers.shift()();}
  await p;assert.equal(b.mutations().length,1);
  if(mode==='slow-list')assertReveal(b,label+' record created');
  else if(mode==='throw-refresh')assertReveal(b,label+' record created. Unable to refresh the page. Reload to review the saved items.','error');
  else {assert.match(b.msg(),new RegExp('^'+label+' record created\\. Unable to refresh'));assert.match(b.msg(),/Items table/);if(cfg[3])assert.match(b.msg(),/refresh descriptions/);assertReveal(b,b.msg(),'error')}
 }
}
(async()=>{for(const [name,cfg] of Object.entries(cfgs)){
 const before=await cycle(orig,name,cfg,false),after=await cycle(final,name,cfg,true);
 assert.deepEqual(after,before);
 console.log('PASS '+name+' POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical');
 await cases(name,cfg);
 console.log('PASS '+name+' invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure');
}
 const n='BinForm.html',b=await init(final,n,cfgs[n]);b.fill();b.state.realTimer=true;
 const t=performance.now();await submit(b);const elapsed=performance.now()-t;
 assert(elapsed>=1490,'real timer too short');assertReveal(b,'In record created');
 console.log('PASS BinForm.html real Node 1500 ms timer, elapsed '+Math.round(elapsed)+' ms (mock renderer, actual timer)');
})().catch(e=>{console.error(e);process.exitCode=1});
