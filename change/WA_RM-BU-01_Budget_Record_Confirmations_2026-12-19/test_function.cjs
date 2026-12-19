/* Run: node test_function.cjs ORIGINAL_HTTPDOCS FINAL_HTTPDOCS
   Real inline application scripts; synthetic DOM, token and fetch fixtures only. */
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict');
const [orig,final]=process.argv.slice(2);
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
 const elements={},log=[],scrolls=[],state={row:null,failMethod:null,failList:false,failDesc:false,descDelay:0,listDelay:0,confirm:true};
 let resets=0;
 function el(id,tag='div'){
   let value='',html='',text='',classes=new Set();
   const e={id,tagName:tag.toUpperCase(),checked:false,style:{},dataset:{},children:[],handlers:{},get value(){return value},set value(v){value=String(v??'')},
    get textContent(){return text},set textContent(v){text=String(v)},
    get innerHTML(){return html},set innerHTML(v){html=v;this.children=[]},
    get options(){return this.children},
    className:'',classList:{add:x=>classes.add(x),remove:x=>classes.delete(x),contains:x=>classes.has(x)},
    addEventListener(k,fn){this.handlers[k]=fn},appendChild(c){this.children.push(c)},querySelectorAll(){return []},
    scrollIntoView(o){scrolls.push({id,options:clone(o),message:elements.formMessage.textContent})},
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
  log.push({method,path:u.pathname+u.search,body,headers:clone(options.headers||{})});
  if(method!=='GET'){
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
 const env={...elements,document,navigator:{},location,URLSearchParams,localStorage:{getItem:k=>'synthetic-token'},fetch,confirm:()=>state.confirm,alert:()=>{},console,scrollTo:o=>scrolls.push({id:'window',options:clone(o)}),setTimeout,clearTimeout};env.window=env;
 vm.createContext(env);vm.runInContext(script,env,{filename:name});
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
 return {get,fill,run,log,scrolls,state,mutations,msg,cls,doc:document,context:env,resets:()=>resets,read:expr=>vm.runInContext(expr,env)};
}
async function cycle(dir,name,cfg,revised){
 const [label,route,key,desc]=cfg,b=boot(dir,name,cfg);
 await b.doc.handlers.DOMContentLoaded();await wait(15);
 b.fill();await b.run('entryForm','submit');
 assert.equal(b.mutations().length,1);assert.equal(b.mutations()[0].method,'POST');assert.equal(b.get('recordsBody').children.length,1);
 if(revised){assert.equal(b.msg(),label+' record created');assert.equal(b.cls(),'message show success');assert.equal(b.scrolls.at(-1).id,'formMessage');assert.equal(b.scrolls.at(-1).options.block,'start');assert.equal(b.scrolls.at(-1).message,b.msg())}
 else if(['In','Out'].includes(label))assert.equal(b.msg(),'');
 assert.equal(b.get('saveBtn').textContent,'Save');
 const row=b.get('recordsBody').children[0];await row.handlers.click();await wait(15);
 assert.equal(b.get('saveBtn').textContent,'Save Changes');assert.equal(b.read('selectedId'),7);assert(row.classList.contains('selected'));
 assert.equal(b.scrolls.at(-1).id,'window');
 b.get('note').value='Changed note';await b.run('entryForm','submit');
 assert.equal(b.mutations()[1].method,'PUT');assert.equal(b.mutations()[1].path,'/budget/'+route+'/7');assert.equal(b.mutations()[1].body.Note,'Changed note');
 if(revised){assert.equal(b.msg(),label+' record updated');assert.equal(b.scrolls.at(-1).id,'formMessage')}
 await b.get('recordsBody').children[0].handlers.click();await wait(15);
 b.state.confirm=false;await b.run('deleteBtn','click');assert.equal(b.mutations().length,2);
 b.state.confirm=true;await b.run('deleteBtn','click');assert.equal(b.mutations()[2].method,'DELETE');assert.equal(b.mutations()[2].path,'/budget/'+route+'/7');
 assert.equal(b.get('recordsBody').children.length,0);assert.match(b.get('recordsBody').innerHTML,/No .* items have been entered/);
 if(revised){assert.equal(b.msg(),label+' record deleted');assert.equal(b.scrolls.at(-1).id,'formMessage')}
 assert.equal(b.get('saveBtn').textContent,'Save');assert.equal(b.get('deleteBtn').style.display,'none');
 await b.run('newBtn','click');assert.equal(b.msg(),'');assert.equal(b.mutations().length,3);
 await b.run('budgetBtn','click');assert.equal(b.context.location.href,'budget.html');
 return clone(b.mutations());
}
async function failures(name,cfg){
 const [label,route,key,desc]=cfg,b=boot(final,name,cfg);
 await b.doc.handlers.DOMContentLoaded();await wait(15);
 // Empty native-required field is simulated by invoking the actual JS handler directly.
 const resets=b.resets();await b.run('entryForm','submit');assert.equal(b.mutations().length,0);assert.match(b.cls(),/error/);assert.equal(b.resets(),resets);
 b.fill();
 if(label==='Credit Card'){b.get('alternativeAmount').value='1';await b.run('entryForm','submit');assert.equal(b.mutations().length,0);assert.match(b.msg(),/greater than Minimum Payment Due/);b.get('alternativeAmount').value='25.1';}
 b.state.failMethod='POST';await b.run('entryForm','submit');assert.equal(b.mutations().length,1);assert.equal(b.msg(),'Synthetic rejection');assert.equal(b.resets(),resets);assert.equal(b.get('note').value,'Synthetic item');assert.equal(b.scrolls.length,0);
 b.state.failMethod=null;b.state.failList=true;
 if(desc){b.state.failDesc=true;b.state.descDelay=30;b.state.listDelay=1}
 await b.run('entryForm','submit');assert.equal(b.mutations().length,2);
 assert(b.msg().startsWith(label+' record created. Unable to refresh'));assert.match(b.msg(),/Existing .* Items table/);
 if(desc)assert.match(b.msg(),/Unable to refresh descriptions/);
 assert.equal(b.cls(),'message show error');assert.equal(b.scrolls.at(-1).message,b.msg());assert.equal(b.get('saveBtn').textContent,'Save');
 b.state.failList=false;b.state.failDesc=false;await b.read('loadRecords()');await b.get('recordsBody').children[0].handlers.click();await wait(15);
 b.get('note').value='Preserve on failure';b.state.failMethod='PUT';await b.run('entryForm','submit');assert.equal(b.get('note').value,'Preserve on failure');assert.equal(b.read('selectedId'),7);assert.equal(b.msg(),'Synthetic rejection');
 b.state.failMethod='DELETE';await b.run('deleteBtn','click');assert.equal(b.read('selectedId'),7);assert.equal(b.msg(),'Synthetic rejection');assert.equal(b.get('deleteBtn').style.display,'inline-block');
 assert.equal(b.mutations().length,4); // no retries
 if(desc){
   b.state.failMethod=null;b.state.failDesc=true;b.state.descDelay=1;b.state.listDelay=30;
   await b.run('entryForm','submit');assert.equal(b.msg(),label+' record updated. Unable to refresh descriptions.');assert.equal(b.get('recordsBody').children.length,1);assert.equal(b.scrolls.at(-1).message,b.msg());assert.equal(b.mutations().length,5);
   b.state.failDesc=false;b.state.failList=true;b.state.descDelay=1;b.state.listDelay=30;
   b.fill();await b.run('entryForm','submit');assert.equal(b.msg(),label+' record created. Unable to refresh the Existing '+label+' Items table.');assert.equal(b.mutations().length,6);
 }
}
(async()=>{for(const [name,cfg] of Object.entries(cfgs)){
 const before=await cycle(orig,name,cfg,false),after=await cycle(final,name,cfg,true);
 assert.deepEqual(after,before,'mutation payload/method/authorization drift: '+name);
 console.log('PASS '+name+' create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll');
 await failures(name,cfg);
 console.log('PASS '+name+' validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry'+(cfg[3]?', delayed and fast description failure, table-only refresh failure':''));
}})().catch(e=>{console.error(e);process.exitCode=1});
