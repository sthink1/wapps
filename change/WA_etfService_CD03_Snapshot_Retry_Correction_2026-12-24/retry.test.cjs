'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const root=path.resolve(process.env.WA_RETRY_ROOT || 'cd03_app');
const original=path.resolve(process.env.WA_RETRY_ORIGINAL || 'cd03_original');
const error=code=>Object.assign(new Error(code),{code});
function read(p,base=root){return fs.readFileSync(path.join(base,p),'utf8');}
function evaluate(file,stubs,globals={},base=root){
 const m={exports:{}};
 const wrapper=vm.runInNewContext('(function(require,module,exports){'+read(file,base)+'\n})',{...globals});
 wrapper(n=>Object.hasOwn(stubs,n)?stubs[n]:require(n),m,m.exports);
 return m.exports;
}
const log={error(){},info(){}};
function fixture({begin,commit,rollback,acquire,queryFailure,existingActivity=false}={}){
 const events=[],delays=[],logs=[];
 let live=0,counter=0,applied=[];
 const pool={async getConnection(){
  events.push('acquire');if(acquire)throw acquire;
  assert.equal(live,0,'no connection held across attempts');live++;
  const id=++counter;let draft=[];
  return {id,async beginTransaction(){events.push('begin');if(begin)throw begin;},
   async commit(){events.push('commit');if(commit)throw commit;applied.push(...draft);draft=[];},
   async rollback(){events.push('rollback');if(rollback)throw rollback;draft=[];},
   release(){assert.equal(live,1);live--;events.push('release');},
   destroy(){assert.equal(live,1);live--;events.push('destroy');},
   stage(x){draft.push(x);},
   async query(sql,args){
     events.push('query');
     if(sql.includes('SELECT 1 FROM ActivitiesT'))return [existingActivity?[{}]:[]];
     if(sql.includes('SELECT ActivityID FROM ActivitiesT'))return [[]];
     if(sql.includes('SELECT WeightID, DateWeight, Weight FROM WeightsT'))return [[{WeightID:7,DateWeight:'2026-01-01',Weight:100}]];
     if(sql.includes('SELECT ActivityID FROM WeightActivitiesT'))return [[]];
     if(sql.includes('SELECT'))return [[]];
     draft.push({sql,args});
     if(queryFailure?.(id,sql))throw error('ER_CHECKREAD');
     return [{insertId:7,affectedRows:1}];
   }};
 }};
 const stubs={'./dbConnection':{pool},'./logger':{...log,info:x=>logs.push(x)}};
 const globals={setTimeout(fn,ms){assert.equal(live,0,'connection released before delay');delays.push(ms);queueMicrotask(fn);},Math:{random:()=>0.5,floor:Math.floor}};
 const utils=evaluate('utils.js',stubs,globals);
 return {pool,utils,stubs,globals,events,delays,logs,get applied(){return applied},get attempts(){return counter}};
}
test('normal success uses exactly one transaction; return only after commit',async()=>{
 const f=fixture();let count=0;
 const v=await f.utils.withSnapshotRetryTransaction(async c=>{count++;c.stage('write');return 'result';});
 assert.equal(v,'result');assert.equal(count,1);assert.deepEqual(f.applied,['write']);assert.deepEqual(f.events,['acquire','begin','commit','release']);assert.deepEqual(f.delays,[]);
});
test('ER_CHECKREAD after staged write retries full callback, releases then backs off and commits once',async()=>{
 const f=fixture();let seen=[];
 const result=await f.utils.withSnapshotRetryTransaction(async c=>{seen.push(c.id);c.stage('write');if(c.id===1)throw error('ER_CHECKREAD');return 42;});
 assert.equal(result,42);assert.deepEqual(seen,[1,2]);assert.deepEqual(f.applied,['write']);
 assert.deepEqual(f.events,['acquire','begin','rollback','release','acquire','begin','commit','release']);assert.deepEqual(f.delays,[50]);assert.equal(f.logs.length,1);
});
test('retry success on fourth attempt; bounded backoff',async()=>{
 const f=fixture();await f.utils.withSnapshotRetryTransaction(async c=>{c.stage('write');if(c.id<4)throw error('ER_CHECKREAD');});
 assert.equal(f.attempts,4);assert.deepEqual(f.applied,['write']);assert.deepEqual(f.delays,[50,75,125]);assert.equal(f.logs.length,3);
});
test('retry exhaustion: four attempts, three waits, no writes or held connections',async()=>{
 const f=fixture();await assert.rejects(f.utils.withSnapshotRetryTransaction(async c=>{c.stage('write');throw error('ER_CHECKREAD');}),{code:'ER_CHECKREAD'});
 assert.equal(f.attempts,4);assert.equal(f.applied.length,0);assert.equal(f.events.filter(x=>x==='release').length,4);assert.equal(f.delays.length,3);
});
for(const code of ['ER_DUP_ENTRY','VALIDATION_FAILURE','ER_LOCK_DEADLOCK','ER_LOCK_WAIT_TIMEOUT','PROTOCOL_CONNECTION_LOST','OTHER'])test('no retry for '+code,async()=>{
 const f=fixture();await assert.rejects(f.utils.withSnapshotRetryTransaction(async c=>{c.stage('write');throw error(code)}),{code});
 assert.equal(f.attempts,1);assert.equal(f.applied.length,0);assert.equal(f.delays.length,0);
});
for(const stage of ['acquire','begin','commit'])test('no retry of '+stage+' error even if ER_CHECKREAD',async()=>{
 const f=fixture({[stage]:error('ER_CHECKREAD')});await assert.rejects(f.utils.withSnapshotRetryTransaction(async c=>c.stage('write')),{code:'ER_CHECKREAD'});
 assert.equal(f.events.filter(x=>x==='acquire').length,1);assert.equal(f.delays.length,0);assert.equal(f.applied.length,0);
});
test('failed rollback prevents replay and discards connection',async()=>{
 const f=fixture({rollback:error('CONNECTION_LOST')});await assert.rejects(f.utils.withSnapshotRetryTransaction(async c=>{c.stage('write');throw error('ER_CHECKREAD')}),{code:'CONNECTION_LOST'});
 assert.deepEqual(f.events,['acquire','begin','rollback','destroy']);assert.equal(f.delays.length,0);
});
test('legacy transaction helper behavior and error path exactly equivalent to original',async()=>{
 for(const code of [null,'ER_CHECKREAD','ER_DUP_ENTRY']){
  const a=fixture(),b=fixture();
  const before=evaluate('utils.js',b.stubs,b.globals,original);
  const cb=async c=>{c.stage('write');if(code)throw error(code);return 'ok';};
  if(code){await assert.rejects(a.utils.withTransaction(cb),{code});await assert.rejects(before.withTransaction(cb),{code});}
  else assert.equal(await a.utils.withTransaction(cb),await before.withTransaction(cb));
  assert.deepEqual(a.events,b.events);assert.deepEqual(a.applied,b.applied);assert.deepEqual(a.delays,[]);
 }
});
function routeFixture(file,f,valid=true,base=root){
 const registrations=[],router={};
 for(const method of ['get','post','put','delete','use'])router[method]=(...args)=>registrations.push({method,args});
 const chain=new Proxy(function(){return chain},{get:()=>chain});
 let counts=[];
 const db={pool:f.pool,getNextUserSpecificID:async(...args)=>{const c=args[3];assert.ok(c?.id);counts.push([c.id,args[1]]);c.stage({sequence:args[1]});return 9;}};
 evaluate(file,{'express':{Router:()=>router},'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>valid,array:()=>[{msg:'fixture validation'}]})},'../dbConnection':db,
 '../utils':f.utils,'../middleware/auth':()=>{},'../middleware/handleValidationErrors':()=>{},'../logger':log},{},base);
 return {registrations,counts,async invoke(method,ep,body){
  const cb=registrations.find(x=>x.method===method&&x.args[0]===ep).args.at(-1);
  const r={statusCode:200,body:null,status(n){this.statusCode=n;return this},json(b){
   if(this.statusCode<400)assert.equal(f.events.at(-1),'release','no success before committed and released');
   this.body=JSON.parse(JSON.stringify(b));return this;
  }};
  await cb({body,query:{},params:{userWeightId:9},user:{userId:1}},r);return r;
 }};
}
for(const scenario of [
 {file:'routes/weights.js',method:'post',ep:'/',body:{DateWeight:'2026-01-01',Weight:100,Activities:[{ActivityName:'W'}]},status:201,seq:2,write:'INSERT INTO WeightActivitiesT'},
 {file:'routes/weights.js',method:'put',ep:'/:userWeightId/full',body:{Weight:101,Activities:[{ActivityName:'W'}]},status:200,seq:1,write:'INSERT INTO WeightActivitiesT'},
 {file:'routes/activities.js',method:'post',ep:'/',body:{activity:'A'},status:201,seq:1,write:'INSERT INTO ActivitiesT'}
]){
 const {file,method,ep,body,status,seq,write}=scenario;
 test(file+' '+method+' '+ep+' actual handler successful replay after partial writes',async()=>{
  const f=fixture({queryFailure:(id,sql)=>id===1&&sql.includes(write)});
  const r=routeFixture(file,f);const response=await r.invoke(method,ep,body);
  assert.equal(response.statusCode,status);assert.equal(f.attempts,2);
  assert.equal(r.counts.length,seq*2);
  assert.equal(f.applied.filter(x=>x.sequence).length,seq);
  assert.equal(f.applied.filter(x=>x.sql?.includes(write)).length,1);
  const normal=fixture();const before=routeFixture(file,normal,true,original);
  const expected=await before.invoke(method,ep,body);
  assert.deepEqual(response.body,expected.body);
  assert.deepEqual(JSON.parse(JSON.stringify(f.applied)),JSON.parse(JSON.stringify(normal.applied)));
 });
 test(file+' '+method+' '+ep+' actual handler exhausted retries retains original safe failure',async()=>{
  const f=fixture({queryFailure:(id,sql)=>sql.includes(write)});const r=routeFixture(file,f);const res=await r.invoke(method,ep,body);
  assert.equal(res.statusCode,500);assert.equal(f.attempts,4);assert.equal(f.applied.length,0);assert.ok(res.body.error);
 });
 test(file+' '+method+' '+ep+' uncertain commit failure not retried',async()=>{
  const f=fixture({commit:error('ER_CHECKREAD')});const r=routeFixture(file,f);const res=await r.invoke(method,ep,body);
  assert.equal(res.statusCode,500);assert.equal(f.attempts,1);assert.equal(f.delays.length,0);
 });
}
test('both Weights validation failures execute no transactions',async()=>{
 for(const [method,ep] of [['post','/'],['put','/:userWeightId/full']]){
  const f=fixture(),r=routeFixture('routes/weights.js',f,false);
  assert.equal((await r.invoke(method,ep,{})).statusCode,400);assert.equal(f.attempts,0);
 }
});
test('route method/path inventory unchanged for both files',()=>{
 for(const file of ['routes/weights.js','routes/activities.js']){
  const a=routeFixture(file,fixture()).registrations.map(x=>[x.method,x.args[0],x.args.length]);
  const b=routeFixture(file,fixture(),true,original).registrations.map(x=>[x.method,x.args[0],x.args.length]);
  assert.deepEqual(a,b);
 }
});

test('existing activity duplicate retains original 400 and allocates no IDs',async()=>{
 const f=fixture({existingActivity:true}), g=fixture({existingActivity:true});
 const r=routeFixture('routes/activities.js',f), old=routeFixture('routes/activities.js',g,true,original);
 const a=await r.invoke('post','/',{activity:'Existing'}), b=await old.invoke('post','/',{activity:'Existing'});
 assert.equal(a.statusCode,400);assert.equal(a.statusCode,b.statusCode);assert.deepEqual(a.body,b.body);
 assert.equal(f.attempts,1);assert.equal(r.counts.length,0);assert.equal(f.applied.length,0);
});
test('unexpected null thrown by callback is not converted or retried',async()=>{
 const f=fixture();let seen=false;
 try{await f.utils.withSnapshotRetryTransaction(async()=>{throw null});assert.fail('expected throw');}catch(e){assert.equal(e,null);seen=true;}
 assert.ok(seen);assert.equal(f.attempts,1);assert.deepEqual(f.events,['acquire','begin','rollback','release']);
});
