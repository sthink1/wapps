'use strict';
/* Execute exact delivered source against isolated DOM, storage and API fixtures. */
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const crypto=require('node:crypto');
const root=process.env.WA_TEST_ROOT ? path.resolve(process.env.WA_TEST_ROOT) : fs.existsSync(path.join(process.cwd(),'httpdocs','js','FTPrivacy.js')) ? process.cwd() : path.resolve(__dirname,'delivery');
const read=p=>fs.readFileSync(path.join(root,p),'utf8');
const code='FT-SYNTHETIC';
const origin='http://localhost:8080';
const privateID=237,publicID=235,otherID=238;
const key='TEST-KEY';
const capKey='FTPrivacyRelatedEntry';
function storage(){const m=new Map();return {getItem:k=>m.has(k)?m.get(k):null,setItem:(k,v)=>m.set(k,String(v)),removeItem:k=>m.delete(k),clear:()=>m.clear(),m};}
function el(tag='div') {
    const classes=new Set();
    return {tag,style:{visibility:''},textContent:'',innerHTML:'',value:'',checked:false,disabled:false,children:[],dataset:{},files:[],
        classList:{add:(...v)=>v.forEach(x=>classes.add(x)),remove:(...v)=>v.forEach(x=>classes.delete(x)),contains:x=>classes.has(x),toggle:(x,b)=>{if(b??!classes.has(x))classes.add(x);else classes.delete(x);}},
        appendChild(x){this.children.push(x);return x;},append(...v){this.children.push(...v);},after(){},remove(){this.removed=true;},removeAttribute(){},setAttribute(){},focus(){},querySelector(){return null;},querySelectorAll(){return [];},addEventListener(type,fn){this['on'+type]=fn;},replaceChildren(...v){this.children=v;},closest(){return null;}};
}
function fixture(){
    const local=storage(),session=storage(),requests=[],unlocks=[],issued=new Map();
    local.setItem('token','ordinary');let serial=0, now=1000000;
    const persons=[{PersonID:privateID,FirstName:'Private',LastName:'Alpha',BirthDate:'1990-01-01',IsPrivate:true,Died:0},{PersonID:publicID,FirstName:'Public',LastName:'Beta',BirthDate:'1991-02-03',IsPrivate:false,Died:0},{PersonID:otherID,FirstName:'Other',LastName:'Gamma',BirthDate:'1992-03-04',IsPrivate:true,Died:0}];
    const contacts=[{ContactID:1,ContactType:'Phone',ContactValue:'SYNTHETIC',ContactNote:'fixture',IsPrimary:0}];
    const events=[{EventID:1,EventType:'Test Event',EventDate:'2020-01-01',EventDescription:'fixture'}];
    const result=(data,status=200)=>({ok:status>=200&&status<300,status,json:async()=>data});
    async function nativeFetch(input,opts={}){
        const u=new URL(input instanceof Request?input.url:String(input),origin), headers=new Headers(opts.headers??(input instanceof Request?input.headers:undefined));
        const method=opts.method||'GET',bearer=(headers.get('authorization')||'').replace('Bearer ','');
        const token=headers.get('x-ft-page-token');
        const req={url:u.href,path:u.pathname,query:u.searchParams,headers,method,token,bearer,redirect:opts.redirect,body:opts.body};requests.push(req);
        if(u.origin!==origin||!u.pathname.startsWith('/familytree/'))return result({});
        if(!['ordinary','other','admin'].includes(bearer))return result({message:'Unauthorized'},401);
        let m=u.pathname.match(/^\/familytree\/privacy\/(status|unlock)\/(\d+)$/);
        if(m){const id=Number(m[2]),isPrivate=id!==publicID,isAdmin=bearer==='admin';const current=issued.get(`${bearer}:${id}`);
            if(m[1]==='unlock'){
                const body=JSON.parse(opts.body);if(body.keyCode!==key)return result({message:'Incorrect key code.'},403);
                const value=(++serial).toString(16).padStart(64,'0');issued.set(`${bearer}:${id}`,{token:value,expiry:now+1200000});unlocks.push({bearer,id,token:value});return result({pageToken:value});
            }
            return result({PersonID:id,IsPrivate:isPrivate,IsAdmin:isAdmin,Authorized:!isPrivate||isAdmin||Boolean(current&&token===current.token&&current.expiry>now)});
        }
        if(u.pathname==='/familytree/split-view')return result({trees:[{FamilyTreeCode:code,isCurrent:true,persons}],currentFamilyTreeCode:code,originalFamilyTreeCode:code});
        m=u.pathname.match(/^\/familytree\/persons\/(\d+)(.*)$/);const search=u.pathname==='/familytree/network/search';
        if(m||search){const id=m?Number(m[1]):Number(u.searchParams.get('PersonID')),suffix=m?m[2]:'/search';const current=issued.get(`${bearer}:${id}`);
            if(id!==publicID&&bearer!=='admin'&&!(current&&token===current.token&&current.expiry>now))return result({message:'This Person is private. Enter the key code.',code:'PRIVATE_LOCKED'},423);
            if(method!=='GET')return result({message:'Synthetic operation saved.'});
            if(!suffix)return result({person:persons.find(x=>x.PersonID===id),FamilyTreeCode:code});
            if(suffix==='/contacts')return result({contacts});if(suffix==='/events')return result({events});
            if(suffix==='/relationships')return result({parents:[],siblings:[],partners:[],children:[]});
            if(suffix==='/pictures')return result({images:[{ImageID:1,ImageType:'Profile',Caption:'Synthetic profile',url:origin+'/images/test.svg'}]});
            if(suffix==='/network')return result({profile:{PersonID:id,NetworkNote:'Synthetic network',IncludeInSearch:0,VerificationStatus:'NOT_REQUESTED'}});
            if(suffix==='/search')return result({results:[]});
            return result({});
        }
        return result({message:'Synthetic route not implemented'},404);
    }
    function page(name,id=privateID,options={}){
        const els=new Map(),documentEvents={},windowEvents={},navigation=[],alerts=[],prompts=[],answers=[...(options.answers??[key])];
        const href=`${origin}/${name}.html?PersonID=${id}&familyTreeCode=${code}`;
        let u=new URL(href);
        const location={get href(){return u.href;},set href(v){navigation.push(String(v));},get origin(){return u.origin;},get hostname(){return u.hostname;},get port(){return u.port;},get pathname(){return u.pathname;},get search(){return u.search;},reload(){navigation.push('reload');},replace(v){navigation.push(String(v));}};
        const get=id=>{if(!els.has(id))els.set(id,el());return els.get(id);};
        const doc={baseURI:href,referrer:options.referrer||'',documentElement:el('html'),body:el('body'),createElement:tag=>el(tag),getElementById:get,querySelector:()=>null,querySelectorAll:()=>[],addEventListener:(type,fn)=>(documentEvents[type]??=[]).push(fn)};
        const nativeAppend=doc.body.appendChild;
        doc.body.appendChild=function(node){nativeAppend.call(this,node);const panel=node.children[0];if(panel){const title=panel.children.find(x=>x.tag==='h2');const input=panel.children.find(x=>x.tag==='input');const buttons=panel.children.filter(x=>x.tag==='button');if(buttons.length){prompts.push(title?.textContent);queueMicrotask(()=>{if(input){const answer=answers.length?answers.shift():null;if(answer===null)buttons.find(b=>b.textContent==='CANCEL').onclick();else {input.value=answer;buttons.find(b=>b.textContent==='VERIFY KEY').onclick();}}else buttons.find(b=>b.textContent==='OK').onclick();});}}return node;};
        const FakeDate=class extends Date{static now(){return now;}};
        const ctx={URL,URLSearchParams,Headers,Request,FormData,Date:FakeDate,console,document:doc,location,localStorage:local,sessionStorage:session,history:{length:options.historyLength??2,back(){navigation.push('back');},replaceState(){}},fetch:nativeFetch,alert:x=>alerts.push(x),confirm:()=>true,scrollTo(){},setTimeout,clearTimeout,queueMicrotask,addEventListener:(type,fn)=>(windowEvents[type]??=[]).push(fn),innerWidth:800,innerHeight:600,
            FTPictures:{mountEntry(){},clearEntry(){},renderMetadata(){},bindOptions(){},unbindOptions(){}}};ctx.window=ctx;vm.createContext(ctx);
        vm.runInContext(read('httpdocs/js/FTPrivacy.js'),ctx,{filename:'FTPrivacy.js'});
        if(options.script!==false)vm.runInContext(read(`httpdocs/js/${name}.js`),ctx,{filename:`${name}.js`});
        const start=async()=>{for(const fn of documentEvents.DOMContentLoaded||[])await fn();await settle();};
        const event=async(type,data)=>{for(const fn of windowEvents[type]||[])await fn(data);await settle();};
        return {ctx,get,start,event,navigation,alerts,prompts,answers,location,doc};
    }
    return {local,session,requests,unlocks,issued,persons,page,advance:ms=>now+=ms,expire:(user,id)=>issued.delete(`${user}:${id}`),cap:(user='ordinary',id=privateID)=>issued.get(`${user}:${id}`)?.token};
}
const settle=()=>new Promise(r=>setImmediate(r));
const last=(f,p,method)=>f.requests.filter(x=>x.path===p&&(!method||x.method===method)).at(-1);
const personUrl=`${origin}/FTPerson.html?PersonID=${privateID}&familyTreeCode=${code}`;
async function initialized(f,name,id=privateID,opts={}){const p=f.page(name,id,opts);await p.start();return p;}
function checkAuthorized(f,p,method='GET'){const req=last(f,p,method);assert.ok(req,p);assert.equal(req.token,f.cap());assert.equal(req.redirect,'error');}
async function fromPerson(f,page,btn){const p=await initialized(f,'FTPerson');const count=f.unlocks.length;assert.equal(count,1);await p.get(btn).onclick();await settle();assert.match(p.navigation.at(-1),new RegExp(page+'\\.html'));const child=await initialized(f,page,privateID,{referrer:personUrl,answers:[]});assert.equal(f.unlocks.length,count);assert.equal(child.prompts.length,0);assert.equal(f.session.getItem(capKey),null);return {p,child};}

test('initial private Person authorization applies to picture/contact/event and preserves modals',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');assert.equal(f.unlocks.length,1);checkAuthorized(f,'/familytree/persons/237/pictures');checkAuthorized(f,'/familytree/persons/237/contacts');checkAuthorized(f,'/familytree/persons/237/events');assert.equal(p.get('contactBtn').textContent,'CONTACT (1)');p.get('addPictureBtn').onclick();assert.ok(p.get('addPictureModal').classList.contains('show'));p.get('cancelPictureBtn').onclick();p.get('deletePictureBtn').onclick();assert.ok(p.get('deletePictureModal').classList.contains('show'));assert.match(p.get('deletePictureChoices').innerHTML,/Profile Picture/);p.get('cancelDeletePicturesBtn').onclick();assert.equal(p.get('deletePictureModal').classList.contains('show'),false);
});
test('Contact same-Person continuation and explicit Back on fresh Person document',async()=>{
    const f=fixture(),{child}=await fromPerson(f,'FTContact','contactBtn');assert.match(child.get('contactBody').innerHTML,/SYNTHETIC/);checkAuthorized(f,'/familytree/persons/237/contacts');child.get('backBtn').onclick();assert.equal(child.navigation.at(-1),'back');assert.ok(f.session.getItem(capKey));const p=await initialized(f,'FTPerson',privateID,{answers:[]});assert.equal(p.prompts.length,0);assert.equal(f.unlocks.length,1);assert.equal(f.session.getItem(capKey),null);
});
test('Event same-Person continuation, history modal, and explicit Back',async()=>{
    const f=fixture(),{child}=await fromPerson(f,'FTEvent','eventBtn');assert.match(child.get('eventBody').innerHTML,/Test Event/);checkAuthorized(f,'/familytree/persons/237/events');child.get('showHistoryBtn').onclick();assert.equal(child.get('eventsHistoryModal').style.display,'flex');child.get('closeHistoryBtn').onclick();assert.equal(child.get('eventsHistoryModal').style.display,'none');child.get('backBtn').onclick();const p=await initialized(f,'FTPerson',privateID,{answers:[]});assert.equal(p.prompts.length,0);assert.equal(f.unlocks.length,1);
});
test('Networking modal revalidates current private capability and reads profile',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');await p.get('networkBtn').onclick();await settle();assert.ok(p.get('networkModal').classList.contains('show'));assert.equal(p.get('nNote').value,'Synthetic network');assert.equal(f.unlocks.length,1);checkAuthorized(f,'/familytree/persons/237/network');
});
test('Search Networking page and request carry capability, Back retains access',async()=>{
    const f=fixture(),{child}=await fromPerson(f,'FTNetwork','searchNetworkingBtn');assert.equal(child.get('searchBtn').disabled,false);child.get('BusinessSeekingVendor').checked=true;await child.get('searchBtn').onclick();await settle();assert.equal(child.get('status').textContent,'0 matches found.');checkAuthorized(f,'/familytree/network/search');child.get('backBtn').onclick();const p=await initialized(f,'FTPerson',privateID,{answers:[]});assert.equal(p.prompts.length,0);assert.equal(f.unlocks.length,1);
});
test('Expired same-page Networking access requires new key',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');f.advance(1200001);p.answers.push(key);await p.get('networkBtn').onclick();await settle();assert.equal(f.unlocks.length,2);assert.ok(p.get('networkModal').classList.contains('show'));checkAuthorized(f,'/familytree/persons/237/network');
});
test('Expired related-page server capability cannot grant access even if handoff is fresh',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');p.get('contactBtn').onclick();f.expire('ordinary',privateID);const child=await initialized(f,'FTContact',privateID,{answers:[null]});assert.equal(child.get('formStatus').textContent,'Private Person access was not authorized.');assert.equal(child.get('contactBody').innerHTML,'');assert.equal(f.session.getItem(capKey),null);
});
test('Expired handoff transit window, even while server capability remains valid',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');p.get('eventBtn').onclick();f.advance(30001);const child=await initialized(f,'FTEvent',privateID,{answers:[null]});assert.equal(child.prompts.length,1);assert.equal(child.get('eventBody').innerHTML,'');assert.equal(f.session.getItem(capKey),null);
});
test('Different private Person cannot consume same-Person handoff',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');p.get('eventBtn').onclick();const child=await initialized(f,'FTEvent',otherID,{answers:[null]});assert.equal(child.prompts.length,1);assert.equal(child.get('eventBody').innerHTML,'');assert.equal(f.session.getItem(capKey),null);
});
test('Wrong destination cannot consume related-page capability',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');p.get('contactBtn').onclick();const child=await initialized(f,'FTEvent',privateID,{answers:[null]});assert.equal(child.prompts.length,1);assert.equal(child.get('eventBody').innerHTML,'');assert.equal(f.session.getItem(capKey),null);
});
test('One-use handoff is not reusable on reload or direct reopen',async()=>{
    const f=fixture();await fromPerson(f,'FTContact','contactBtn');const child=await initialized(f,'FTContact',privateID,{answers:[null]});assert.equal(child.prompts.length,1);assert.equal(child.get('formStatus').textContent,'Private Person access was not authorized.');assert.equal(child.get('contactBody').innerHTML,'');
});
test('Another account cannot use prior handoff',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');p.get('contactBtn').onclick();f.local.setItem('token','other');const child=await initialized(f,'FTContact',privateID,{answers:[null]});assert.equal(child.prompts.length,1);assert.equal(child.get('contactBody').innerHTML,'');assert.equal(f.session.getItem(capKey),null);
});
test('Legacy Person List entry handoff remains supported',async()=>{
    const f=fixture(),list=f.page('FTPersonList',privateID,{script:false});await list.ctx.FTPrivacy.openPerson(privateID,code);assert.ok(f.session.getItem('FTPrivacyEntry:237'));assert.match(list.navigation.at(-1),/FTPerson.html/);const p=await initialized(f,'FTPerson',privateID,{answers:[]});assert.equal(p.prompts.length,0);assert.equal(f.session.getItem('FTPrivacyEntry:237'),null);assert.equal(f.unlocks.length,1);
});
test('Public Person and verified admin related pages do not prompt or attach capability',async()=>{
    const f=fixture();const p=await initialized(f,'FTPerson',publicID,{answers:[]});p.get('contactBtn').onclick();const c=await initialized(f,'FTContact',publicID,{answers:[]});assert.equal(c.prompts.length,0);assert.match(c.get('contactBody').innerHTML,/SYNTHETIC/);assert.equal(last(f,'/familytree/persons/235/contacts').token,null);f.local.setItem('token','admin');const a=await initialized(f,'FTEvent',privateID,{answers:[]});assert.equal(a.prompts.length,0);assert.match(a.get('eventBody').innerHTML,/Test Event/);assert.equal(last(f,'/familytree/persons/237/events').token,null);
});
test('Back-forward cached page revalidates and consumes handoff before redisplay',async()=>{
    const f=fixture(),{p,child}=await fromPerson(f,'FTContact','contactBtn');await p.event('pagehide',{persisted:true});assert.equal(p.doc.documentElement.style.visibility,'hidden');child.get('backBtn').onclick();await p.event('pageshow',{persisted:true});assert.equal(await p.ctx.FTPrivacy.resumeReady(),true);assert.equal(p.doc.documentElement.style.visibility,'');assert.equal(f.session.getItem(capKey),null);assert.equal(p.navigation.includes('reload'),false);
});
test('Expired cached page remains hidden and reloads rather than displaying stale private data',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');await p.event('pagehide',{persisted:true});f.advance(1200001);await p.event('pageshow',{persisted:true});assert.equal(await p.ctx.FTPrivacy.resumeReady(),false);assert.equal(p.doc.documentElement.style.visibility,'hidden');assert.equal(p.navigation.at(-1),'reload');
});
test('Capability is not sent to external origins, non-Family Tree paths, or changed account; redirects fail closed',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');await p.ctx.fetch('https://external.invalid/familytree/test',{headers:{'X-FT-Page-Token':f.cap()}});assert.equal(last(f,'/familytree/test').token,null);await p.ctx.fetch('/users/session-status',{headers:{'X-FT-Page-Token':f.cap()}});assert.equal(last(f,'/users/session-status').token,null);await p.ctx.fetch('/familytree/persons/237/pictures');assert.equal(last(f,'/familytree/persons/237/pictures').redirect,'error');f.local.setItem('token','other');await p.ctx.fetch('/familytree/persons/237/pictures',{headers:{Authorization:'Bearer other'}});assert.equal(last(f,'/familytree/persons/237/pictures').token,null);
});
test('Contact actual save/delete handlers retain authorized mutation headers',async()=>{
    const f=fixture(),{child:c}=await fromPerson(f,'FTContact','contactBtn');c.get('contactType').value='Phone';c.get('contactValue').value='SYNTHETIC NEW';await c.get('saveContactBtn').onclick();await settle();checkAuthorized(f,'/familytree/persons/237/contacts','POST');await vm.runInContext('deleteContact(1)',c.ctx);checkAuthorized(f,'/familytree/persons/237/contacts/1','DELETE');
});
test('Event actual save/delete handlers retain authorized mutation headers',async()=>{
    const f=fixture(),{child:c}=await fromPerson(f,'FTEvent','eventBtn');c.get('eventType').value='Synthetic';await c.get('saveEventBtn').onclick();await settle();checkAuthorized(f,'/familytree/persons/237/events','POST');await vm.runInContext('deleteEvent(1)',c.ctx);checkAuthorized(f,'/familytree/persons/237/events/1','DELETE');
});
test('Networking save/delete handlers retain capability and existing requests',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');await p.get('networkBtn').onclick();await settle();p.get('nNote').value='Synthetic update';await vm.runInContext('saveNetwork()',p.ctx);checkAuthorized(f,'/familytree/persons/237/network','PUT');await vm.runInContext('deleteNetwork()',p.ctx);checkAuthorized(f,'/familytree/persons/237/network','DELETE');
});
test('Refresh clears both filters and controls, reloads, retains count/Tree and displays no rows',async()=>{
    const f=fixture(),p=await initialized(f,'FTPersonList',privateID);const g=p.get;assert.match(g('treeSections').innerHTML,/Choose a letter or All to display persons\./);assert.doesNotMatch(g('treeSections').innerHTML,/class="pid/);g('letterSelect').value='ALL';g('letterSelect').onchange({target:g('letterSelect')});assert.equal((g('treeSections').innerHTML.match(/class="pid/g)||[]).length,3);g('filterInput').value='alpha';g('filterInput').oninput({target:g('filterInput')});assert.equal((g('treeSections').innerHTML.match(/class="pid/g)||[]).length,1);const before=f.requests.filter(x=>x.path==='/familytree/split-view').length;g('refreshBtn').onclick();await settle();assert.equal(g('filterInput').value,'');assert.equal(g('letterSelect').value,'');assert.equal(vm.runInContext('filterText',p.ctx),'');assert.equal(vm.runInContext('selectedLetter',p.ctx),'');assert.match(g('treeSections').innerHTML,/Choose a letter or All to display persons\./);assert.doesNotMatch(g('treeSections').innerHTML,/class="pid/);assert.equal(g('codeDisplay').textContent,code);assert.equal(g('listSummary').textContent,'3 persons in 1 Family Tree.');assert.equal(f.requests.filter(x=>x.path==='/familytree/split-view').length,before+1);
});
test('After Refresh, normal letter selection and text-filter precedence are preserved',async()=>{
    const f=fixture(),p=await initialized(f,'FTPersonList');const g=p.get;g('refreshBtn').onclick();await settle();g('letterSelect').value='B';g('letterSelect').onchange({target:g('letterSelect')});assert.match(g('treeSections').innerHTML,/Beta, Public/);g('filterInput').value='alpha';g('filterInput').oninput({target:g('filterInput')});assert.match(g('treeSections').innerHTML,/Alpha, Private/);assert.doesNotMatch(g('treeSections').innerHTML,/Beta, Public/);g('filterInput').value='';g('filterInput').oninput({target:g('filterInput')});assert.match(g('treeSections').innerHTML,/Beta, Public/);
});

// Actual candidate server middleware, with isolated query and verified-admin fixtures.
function backendFixture(opts={}){
    const expected=new WeakSet();const validToken='a'.repeat(64);const validHash=crypto.createHash('sha256').update(validToken).digest('hex');
    const queries=[];let released=0;
    const query=async(sql,params=[])=>{
        queries.push({sql,params});
        if(sql.includes('JOIN FTFamilyTreeUserT'))return [[...(opts.treeAllowed===false?[]:[{FamilyTreeID:10,FamilyTreeCode:code}])]];
        if(sql.includes('MergedIntoFamilyTreeID')&&sql.includes('FROM FamilyTreeT'))return [[]];
        if(sql.includes('SELECT 1 AS n FROM FTFamilyTreePersonT'))return [[...(opts.personInTree===false?[]:[{n:1}])]];
        if(sql.includes('SELECT PersonID,IsPrivate FROM FTPersonPrivacyT'))return [[{PersonID:params[0],IsPrivate:opts.private===false?0:1}]];
        if(sql.includes('FTPrivacyUnlockT'))return [[...(opts.expired||params[0]!==privateID||params[1]!==7||params[2]!==validHash?[]:[{yes:1}])]];
        if(sql.includes('SELECT PersonID FROM FTPersonPrivacyT WHERE IsPrivate=1'))return [[{PersonID:otherID}]];
        throw new Error('Unexpected synthetic query '+sql);
    };
    const pool={query,getConnection:async()=>({query,release(){released++;}})};
    const r=()=>({get(){},post(){}});
    const ctx={module:{exports:{}},exports:{},console:{error(){}},process:{env:{}},require(spec){if(spec==='express')return {Router:r};if(spec==='crypto')return crypto;if(spec==='../dbConnection')return {pool};if(spec==='../services/notificationService')return {sendNotification:async()=>{}};if(spec==='../services/stage6ExpectedClientError')return {markExpectedClientError:e=>(expected.add(e),e),isExpectedClientError:e=>expected.has(e)};if(spec==='../services/administratorAccess')return {isVerifiedAdministrator:async({userId})=>Boolean(opts.admin&&userId===7)};throw new Error('Unexpected import '+spec);}};
    vm.createContext(ctx);vm.runInContext(read('routes/ftPrivacy.js'),ctx,{filename:'routes/ftPrivacy.js'});
    async function invoke(path='/network/search',id=privateID,token,method='GET',user=7){const req={path,method,user:{userId:user},query:{familyTreeCode:code,PersonID:String(id)},headers:token?{'x-ft-page-token':token}:{}};let next=0;let body;const res={statusCode:200,status(n){this.statusCode=n;return this;},json(v){body=v;return this;},send(v){body=v;return this;}};await ctx.module.exports.protection(req,res,()=>next++);return {req,res,next,body:()=>body};}
    return {invoke,validToken,queries,released:()=>released};
}
test('Server search privacy gate rejects private focal without capability',async()=>{const f=backendFixture();const x=await f.invoke();assert.equal(x.res.statusCode,423);assert.equal(x.next,0);assert.equal(x.body().code,'PRIVATE_LOCKED');assert.equal(f.released(),1);});
test('Server search accepts valid focal capability without granting full disclosure of other Persons',async()=>{const f=backendFixture();const x=await f.invoke('/network/search',privateID,f.validToken);assert.equal(x.next,1);assert.equal(x.req._privacyFullPersonID,undefined);x.res.json({results:[{PersonID:otherID,FirstName:'Other',Name:'Private name',Matches:['SECRET']}]});await settle();assert.equal(x.body().results[0].IsPrivate,true);assert.equal(x.body().results[0].Matches,undefined);assert.equal(x.body().results[0].Name,undefined);});
test('Server search rejects expired, wrong-Person, and wrong-user capabilities',async()=>{for(const [opts,id,user] of [[{expired:true},privateID,7],[{},otherID,7],[{},privateID,8]]){const f=backendFixture(opts);const x=await f.invoke('/network/search',id,f.validToken,'GET',user);assert.equal(x.res.statusCode,423);assert.equal(x.next,0);}});
test('Server search public focal and verified administrator remain permitted',async()=>{for(const opts of [{private:false},{admin:true}]){const f=backendFixture(opts);const x=await f.invoke();assert.equal(x.next,1);assert.equal(x.res.statusCode,200);}});
test('Server search still rejects unrelated Person and unauthorized Tree',async()=>{for(const [opts,status] of [[{personInTree:false},404],[{treeAllowed:false},403]]){const f=backendFixture(opts);const x=await f.invoke();assert.equal(x.res.statusCode,status);assert.equal(x.next,0);}});
test('Server search route variants and HEAD also enforce privacy',async()=>{for(const [p,m] of [['/network/search/','GET'],['/NETWORK/SEARCH','GET'],['/network/search','HEAD']]){const f=backendFixture();const x=await f.invoke(p,privateID,undefined,m);assert.equal(x.res.statusCode,423);assert.equal(x.next,0);}});
test('Existing picture, contacts, event and network Person-path privacy checks remain effective',async()=>{for(const suffix of ['pictures','contacts','events','network']){const f=backendFixture();let x=await f.invoke(`/persons/${privateID}/${suffix}`);assert.equal(x.res.statusCode,423);x=await f.invoke(`/persons/${privateID}/${suffix}`,privateID,f.validToken);assert.equal(x.next,1);assert.equal(x.req._privacyFullPersonID,privateID);}});

test('Wrong Tree or malformed handoff is consumed without granting access',async()=>{
    for(const modify of [e=>({...e,code:'FT-WRONG'}),e=>({...e,token:'invalid'}),()=>null]){
        const f=fixture(),p=await initialized(f,'FTPerson');p.get('contactBtn').onclick();const e=JSON.parse(f.session.getItem(capKey));f.session.setItem(capKey,JSON.stringify(modify(e)));const c=await initialized(f,'FTContact',privateID,{answers:[null]});assert.equal(c.get('formStatus').textContent,'Private Person access was not authorized.');assert.equal(f.session.getItem(capKey),null);
    }
});
test('Unapproved navigation destination is rejected; unrelated Back stages no capability',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');assert.throws(()=>p.ctx.FTPrivacy.navigateRelated('https://external.invalid/',privateID,code),/Invalid related Person page/);assert.equal(f.session.getItem(capKey),null);const child=await initialized(f,'FTContact',privateID,{referrer:origin+'/FTPersonList.html'});child.get('backBtn').onclick();assert.equal(child.navigation.at(-1),'back');assert.equal(f.session.getItem(capKey),null);
});
test('Request-object explicit capability precedence and redirect refusal remain intact',async()=>{
    const f=fixture(),p=await initialized(f,'FTPerson');const explicit='b'.repeat(64);await p.ctx.fetch(new Request(origin+'/familytree/persons/237/pictures',{headers:{Authorization:'Bearer ordinary','X-FT-Page-Token':explicit}}));const r=last(f,'/familytree/persons/237/pictures');assert.equal(r.token,explicit);assert.equal(r.redirect,'error');await p.ctx.fetch(new Request('https://external.invalid/familytree/test',{headers:{'X-FT-Page-Token':explicit}}));assert.equal(last(f,'/familytree/test').token,null);
});

test('Refresh uses newly retrieved server count and clears a letter-only selection',async()=>{
    const f=fixture(),p=await initialized(f,'FTPersonList');const g=p.get;g('letterSelect').value='B';g('letterSelect').onchange({target:g('letterSelect')});f.persons.push({PersonID:239,FirstName:'New',LastName:'Delta'});g('refreshBtn').onclick();await settle();assert.equal(g('listSummary').textContent,'4 persons in 1 Family Tree.');assert.equal(g('letterSelect').value,'');assert.match(g('treeSections').innerHTML,/Choose a letter or All to display persons\./);assert.doesNotMatch(g('treeSections').innerHTML,/class="pid/);
});
