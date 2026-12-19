'use strict';
// Node VM, synthetic DOM and HTTP only. Usage: node test_home.cjs ORIGINAL FINAL WA_PLATFORM_JS
const fs=require('node:fs'), vm=require('node:vm'), assert=require('node:assert/strict');
const [old,final,platform]=process.argv.slice(2).map(p=>fs.readFileSync(p,'utf8'));
const code=s=>[...s.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)].map(x=>x[1]).find(x=>x.trim());
const jwt=(username,exp=Date.now()/1000+3600)=>'e30.'+Buffer.from(JSON.stringify({username,exp})).toString('base64url')+'.synthetic';
const standardToken=jwt('fixture-user'), otherToken=jwt('different-user'), expiredToken=jwt('fixture-user',1);
class El{
 constructor(attrs={}){
  this.attrs=attrs;this.disabled='disabled'in attrs;this.style={display:(attrs.style||'').match(/display:\s*([^;]+)/)?.[1]||''};
  if((attrs.class||'').split(/\s+/).includes('admin-only-btn'))this.style.display='none';
  this.dataset={};for(const [k,v]of Object.entries(attrs))if(k.startsWith('data-'))this.dataset[k.slice(5).replace(/-([a-z])/g,(_,a)=>a.toUpperCase())]=v;
  this.handlers={};this.classes=new Set((attrs.class||'').split(/\s+/));this.classList={add:x=>this.classes.add(x),remove:x=>this.classes.delete(x),contains:x=>this.classes.has(x)};
  this._text='';this.children=[];this.title=attrs.title||'';
 }
 set textContent(v){this._text=String(v);this.children=[];} get textContent(){return this._text+this.children.map(x=>x.textContent).join('');}
 appendChild(x){this.children.push(x);}
 addEventListener(k,f){(this.handlers[k]??=[]).push(f);}
 removeAttribute(k){delete this.attrs[k];if(k==='title')this.title='';}
 focus(){this.focused=true;}
 async click(){if(this.disabled||this.style.display==='none')return;for(const f of this.handlers.click||[])await f.call(this,{preventDefault(){},stopPropagation(){}});}
}
function setup(html,opts={}){
 const calls=[],alerts=[],logs=[],windowHandlers={},docHandlers={},els=[],idMap={},store=new Map;
 if(opts.token!==null)store.set('token',opts.token||standardToken);
 if(opts.explicit)store.set('wa_explicit_logout','1');
 const gates={};
 function gate(name){let resolve;const promise=new Promise(r=>resolve=r);gates[name]={promise,resolve};}
 for(const name of opts.gates||[])gate(name);
 const attrs=s=>Object.fromEntries([...s.matchAll(/([\w:-]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+)))?/g)].map(x=>[x[1],x[2]??x[3]??x[4]??'']));
 const markup=html.split('<script')[0].replace(/<!--[\s\S]*?-->/g,'');
 for(const m of markup.matchAll(/<(a|button|div|h2|p|span)\b([^>]*?)>/gi)){
  const a=attrs(m[2]);const el=new El(a);els.push(el);if(a.id)idMap[a.id]=el;
 }
 const get=id=>{assert(idMap[id],id);return idMap[id];};
 const sel=q=>{
  if(q.startsWith('#familyTreeStartModal '))return els.filter(e=>e.dataset.ftDestination);
  if(q.startsWith('.')){const m=q.match(/^\.([\w-]+)(?:\[data-page="([^"]+)"\])?$/);assert(m,q);return els.filter(e=>e.classes.has(m[1])&&(!m[2]||e.dataset.page===m[2]));}
  const m=q.match(/^\[data-app-key="([^"]+)"\]$/);assert(m,q);return els.filter(e=>e.dataset.appKey===m[1]);
 };
 const storage={getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,String(v)),removeItem:k=>store.delete(k)};
 let countStatus=0, timeOffset=0;
 class Clock extends Date { static now(){return Date.now()+timeOffset;} }
 const json=(status,body)=>({status,ok:status>=200&&status<300,clone:()=>json(status,body),json:async()=>{if(body==='BAD_JSON')throw Error('synthetic JSON error');return structuredClone(body);},text:async()=>String(body)});
 const request=async(path,opt={})=>{
  const url=new URL(path,'http://localhost:8080'),headers=new Headers(opt.headers||{}),p=url.pathname;
  calls.push({path:p,method:opt.method||'GET',auth:headers.get('Authorization'),body:opt.body||null,cache:opt.cache});
  if(gates[p])await gates[p].promise;
  if(p==='/users/session-status'){
   countStatus++;
   if(opts.statusNetwork)throw TypeError('synthetic offline');
   if(opts.badJSON)return json(200,'BAD_JSON');
   if(opts.statusCode)return json(opts.statusCode,{error:'synthetic status'});
   if(opts.secondaryStatusCode&&countStatus>1)return json(opts.secondaryStatusCode,{error:'synthetic secondary status'});
   return json(200,{authenticated:true,userId:7,username:'fixture-user',client:'web',keepMeLoggedIn:opts.kmli===true});
  }
  if(p==='/users/refresh-session'){
   if(opts.refreshCode)return json(opts.refreshCode,{error:'LOGIN_REQUIRED'});
   return json(200,{token:standardToken});
  }
  if(p==='/users/logout')return json(opts.logoutCode||200,{message:'logged out'});
  if(p==='/subscriptions/status'){
   if(opts.subNetwork)throw TypeError('synthetic subscriptions outage');
   if(opts.subCode)return json(opts.subCode,{error:'synthetic status'});
   return json(200,{subscription:{exists:true,accessType:opts.admin?'ADMIN':'DEVELOPMENT_TRIAL',planName:'Fixture'},apps:els.filter(e=>e.dataset.appKey).map(e=>({appKey:e.dataset.appKey,allowed:e.dataset.appKey!=='budget',reason:'PLAN_TOO_LOW',minimumPlanName:'Fixture Plus'}))});
  }
  if(p==='/users/is-admin')return json(opts.adminCode||200,{isAdmin:opts.admin===true});
  if(p.startsWith('/track/')||p==='/subscriptions/usage')return json(200,{message:'Success'});
  if(p==='/weighIn.html')return json(200,'<div class="app-description">Fixture description</div>');
  throw Error('Unexpected path '+p);
 };
 const ctx={URL,Headers,Date:Clock,atob,decodeURIComponent,Map,Error,TypeError,localStorage:storage,
  navigator:{onLine:!opts.offline,...(opts.noLocks?{}:{locks:{request:async(_n,_o,f)=>f()}})},
  location:{hostname:'localhost',port:'8080',origin:'http://localhost:8080',pathname:'/home.html',href:'home.html'},
  fetch:request,alert:x=>alerts.push(x),console:{log:(...x)=>logs.push(x),warn:(...x)=>logs.push(x),error:(...x)=>logs.push(x)},
  document:{getElementById:get,querySelectorAll:sel,querySelector:q=>sel(q)[0]||null,createElement:()=>new El,addEventListener:(k,f)=>{docHandlers[k]=f;}},
  DOMParser:class{parseFromString(){return{querySelector:q=>q==='.app-description'?{innerHTML:'Fixture description'}:null};}},
  addEventListener:(k,f)=>{(windowHandlers[k]??=[]).push(f);}
 };
 ctx.window=ctx;vm.createContext(ctx);if(!opts.missingModule)vm.runInContext(platform,ctx);
 vm.runInContext(code(html),ctx);
 const visible=id=>get(id).style.display!=='none';
 return {ctx,get,sel,calls,alerts,logs,storage,gates,visible,
  init:()=>docHandlers.DOMContentLoaded(),release:p=>gates[p].resolve(),count:p=>calls.filter(c=>c.path===p).length,
  app:key=>sel('[data-app-key="'+key+'"]')[0],
  snapshot:()=>({identity:get('userDisplay').textContent,subscription:get('subscriptionStatus').textContent,apps:sel('.restricted-btn').map(e=>[e.dataset.page,e.disabled,e.title]),other:['subscriptionBtn','notificationsBtn'].map(id=>get(id).disabled),admin:sel('.admin-only-btn').map(e=>e.style.display),change:visible('changePasswordLink')}),
  unload:()=>{for(const f of windowHandlers.beforeunload||[])f();},advance:ms=>{timeOffset+=ms;}
 };
}
const tick=()=>new Promise(r=>setImmediate(r));
const status='/users/session-status',sub='/subscriptions/status',admin='/users/is-admin';
function signedIn(x){assert(!x.visible('loginLink'));assert(!x.visible('createAccountLink'));assert(x.visible('logoutBtn'));assert(x.visible('changePasswordLink'));assert.match(x.get('userDisplay').textContent,/Logged in as: fixture-user/);}
function signedOut(x){assert(x.visible('loginLink'));assert(x.visible('createAccountLink'));assert(!x.visible('logoutBtn'));assert(!x.visible('changePasswordLink'));}
function restricted(x){assert(x.sel('.restricted-btn').every(e=>e.disabled));}
let n=0;async function test(name,f){await f();console.log('PASS '+(++n)+' '+name);}
async function run(){
 await test('ordinary login differential: one fewer session-status request; unchanged entitlement, administrator, navigation, tracking and KMLI',async()=>{
  const a=setup(old,{kmli:true,admin:true}),b=setup(final,{kmli:true,admin:true});await a.init();await b.init();signedIn(b);
  assert.equal(a.count(status),2);assert.equal(b.count(status),1);assert.deepEqual(b.snapshot(),a.snapshot());
  for(const p of [sub,admin,'/track/log/page'])assert.equal(b.count(p),1);
  assert.equal(b.get('logoutBtn').disabled,false);assert.equal(b.app('budget').disabled,true);
  await a.app('weigh_in').click();await b.app('weigh_in').click();assert.equal(b.ctx.location.href,a.ctx.location.href);assert.equal(b.count('/subscriptions/usage'),1);
  await b.app('family_tree').click();assert(b.get('familyTreeStartModal').classList.contains('show'));
  await b.sel('#familyTreeStartModal [data-ft-destination]')[0].click();assert.equal(b.ctx.location.href,b.sel('#familyTreeStartModal [data-ft-destination]')[0].dataset.ftDestination);
  await b.get('trackActivityBtn').click();assert.equal(b.ctx.location.href,'track.html');assert.equal(b.count(admin),2);
 });
 await test('controlled delays: before restore no identity/buttons granted; after restore identity early; subscriptions gated; admin not blocking regular actions',async()=>{
  const a=setup(old,{gates:[status,sub,admin],kmli:true,admin:true}),b=setup(final,{gates:[status,sub,admin],kmli:true,admin:true});const pa=a.init(),pb=b.init();await tick();
  restricted(b);assert.equal(b.get('userDisplay').textContent,'');assert(!b.visible('logoutBtn'));assert(!b.visible('loginLink'));
  a.release(status);b.release(status);await tick();signedIn(b);assert.equal(a.get('userDisplay').textContent,'');restricted(b);assert.equal(b.count(sub),1);assert.equal(b.count(admin),0);
  assert.equal(b.get('logoutBtn').disabled,true);
  a.release(sub);b.release(sub);await tick();assert.equal(b.app('weigh_in').disabled,false);assert.equal(b.get('logoutBtn').disabled,false);assert.equal(b.get('trackActivityBtn').style.display,'none');assert.equal(a.get('userDisplay').textContent,'');
  assert.equal(b.count(admin),1);await b.app('weigh_in').click();assert.equal(b.ctx.location.href,'weighIn.html');
  a.release(admin);b.release(admin);await pa;await pb;assert.equal(b.get('trackActivityBtn').style.display,'inline-block');
 });
 await test('nonremembered authenticated: no KMLI, normal app/Other/Contact and admin denial',async()=>{let a=setup(old),b=setup(final);await a.init();await b.init();signedIn(b);assert.deepEqual(b.snapshot(),a.snapshot());assert(!b.get('userDisplay').textContent.includes('KMLI'));assert.equal(b.get('trackActivityBtn').style.display,'none');await b.get('subscriptionBtn').click();assert.equal(b.ctx.location.href,'subscription.html');await b.get('notificationsBtn').click();assert.equal(b.ctx.location.href,'notificationPreferences.html');await b.sel('.restricted-btn').find(e=>e.dataset.page==='ContactUs.html').click();assert.equal(b.ctx.location.href,'ContactUs.html');});
 for(const [name,opt] of [['explicit logout',{token:null,explicit:true}],['no token/refresh denied',{token:null,refreshCode:401}],['expired ordinary session',{token:expiredToken,refreshCode:401}]]){
  await test(name+' signed-out controls, Login Required popup and routes',async()=>{const a=setup(old,opt),b=setup(final,opt);await a.init();await b.init();signedOut(b);assert.deepEqual(b.snapshot(),a.snapshot());assert.equal(b.get('userDisplay').textContent,'Not Logged In');assert(b.sel('.restricted-btn').every(e=>!e.disabled));await b.app('weigh_in').click();assert.equal(b.get('modalTitle').textContent,'Login Required');assert.match(b.get('modalMessage').textContent,/Create Account/);assert.equal(b.ctx.location.href,'home.html');b.ctx.redirectToRegister();assert.equal(b.ctx.location.href,'register.html');b.ctx.redirectToLogin();assert.equal(b.ctx.location.href,'login.html');await b.get('subscriptionBtn').click();assert.equal(b.get('modalTitle').textContent,'Login Required');await b.get('notificationsBtn').click();assert.equal(b.get('modalTitle').textContent,'Login Required');assert.equal(b.count(sub),0);assert.equal(b.count(admin),0);});
 }
 await test('expired remembered session refresh uses actual shared facade and one status lookup for KMLI',async()=>{let a=setup(old,{token:expiredToken,kmli:true}),b=setup(final,{token:expiredToken,kmli:true});await a.init();await b.init();signedIn(b);assert.deepEqual(b.snapshot(),a.snapshot());assert.equal(b.count('/users/refresh-session'),1);assert.equal(b.count(status),1);assert.match(b.get('userDisplay').textContent,/KMLI/);});
 await test('optional KMLI lookup failure never infers remembered state',async()=>{let b=setup(final,{token:expiredToken,statusCode:500});await b.init();signedIn(b);assert(!b.get('userDisplay').textContent.includes('KMLI'));assert.equal(b.count(status),1);assert.equal(b.count(sub),1);});
 for(const [name,opt] of [['offline/network',{offline:true,statusNetwork:true}],['status server error',{statusCode:500}],['malformed restore JSON',{badJSON:true}],['no Web Locks',{token:expiredToken,noLocks:true}],['missing auth module',{missingModule:true}],['refresh unavailable',{token:expiredToken,refreshCode:503}]]){
  await test(name+' fail closed; recovery controls, no protected navigation',async()=>{let b=setup(final,opt);await b.init();signedOut(b);restricted(b);assert.equal(b.get('subscriptionBtn').disabled,true);assert.equal(b.get('notificationsBtn').disabled,true);assert.equal(b.count(sub),0);assert.equal(b.count(admin),0);assert.equal(b.count('/track/log/page'),0);assert(!b.get('userDisplay').textContent.includes('Logged in as'));});
 }
 await test('subscription 401 clears same credential and stale identity; restricted remain disabled',async()=>{let a=setup(old,{subCode:401}),b=setup(final,{subCode:401});await a.init();await b.init();signedOut(b);restricted(b);assert.equal(b.storage.getItem('token'),null);assert.equal(b.count(admin),0);assert.deepEqual(b.snapshot(),a.snapshot());});
 for(const opt of [{subCode:503},{subNetwork:true}])await test('subscription outage preserves verified identity but fails closed for apps',async()=>{let a=setup(old,opt),b=setup(final,opt);await a.init();await b.init();signedIn(b);restricted(b);assert.deepEqual(b.snapshot(),a.snapshot());assert.match(b.get('subscriptionStatus').textContent,/unavailable/);});
 await test('credential replacement during restore rejects stale identity and does not clear replacement credential',async()=>{let b=setup(final,{gates:[status]});let p=b.init();await tick();b.storage.setItem('token',otherToken);b.release(status);await p;signedOut(b);restricted(b);assert.equal(b.storage.getItem('token'),otherToken);assert.equal(b.count(sub),0);});
 for(const opt of [{},{subCode:401}])await test('credential replacement during subscription response does not grant old entitlements or clear new credential',async()=>{let b=setup(final,{gates:[sub],...opt});let p=b.init();await tick();signedIn(b);b.storage.setItem('token',otherToken);b.release(sub);await p;signedOut(b);restricted(b);assert.equal(b.storage.getItem('token'),otherToken);assert.equal(b.count(admin),0);});
 await test('administrator failure leaves controls hidden; normal app access preserved',async()=>{let a=setup(old,{admin:true,adminCode:500}),b=setup(final,{admin:true,adminCode:500});await a.init();await b.init();assert.deepEqual(b.snapshot(),a.snapshot());assert.equal(b.get('trackActivityBtn').style.display,'none');});
 for(const logoutCode of [200,503])await test('logout '+logoutCode+' unchanged shared revocation and redirect; stale admin response cannot show privileges',async()=>{let b=setup(final,{gates:[admin],admin:true,logoutCode});let p=b.init();await tick();signedIn(b);assert.equal(b.get('logoutBtn').disabled,false);await b.get('logoutBtn').click();assert.equal(b.count('/users/logout'),1);assert.equal(b.storage.getItem('token'),null);assert.equal(b.storage.getItem('wa_explicit_logout'),'1');assert.equal(b.ctx.location.href,'home.html');assert.equal(b.alerts[0],logoutCode===200?'You have been logged out.':'Signed out of this browser. Server logout could not be confirmed.');b.release(admin);await p;assert.equal(b.get('trackActivityBtn').style.display,'none');});
 await test('time-spent tracking differential and exact payload preserved',async()=>{let a=setup(old),b=setup(final);await a.init();await b.init();a.advance(2500);b.advance(2500);a.unload();b.unload();await tick();const x=a.calls.filter(c=>c.path==='/track/log/time-spent'),y=b.calls.filter(c=>c.path==='/track/log/time-spent');assert.equal(y.length,1);assert.deepEqual(y,x);assert.deepEqual(JSON.parse(y[0].body),{page:'/home.html',duration:2,token:standardToken});});
 await test('administrator response after credential replacement leaves admin hidden',async()=>{let b=setup(final,{gates:[admin],admin:true});let p=b.init();await tick();b.storage.setItem('token',otherToken);b.release(admin);await p;assert.equal(b.get('trackActivityBtn').style.display,'none');});
 await test('information modal remains independent of login and app description is fetched only once',async()=>{let b=setup(final,{token:null,explicit:true});await b.init();let info=b.sel('.app-info-btn')[0];await info.click();await tick();assert.equal(b.get('appInfoDescription').innerHTML,'Fixture description');await info.click();await tick();assert.equal(b.count('/weighIn.html'),1);});
 console.log(n+'/'+n+' targeted scenarios PASS (actual Home inline JS and WA platform in Node VM; synthetic DOM/API; no real timing measurement)');
}
run().catch(e=>{console.error(e);process.exitCode=1;});
