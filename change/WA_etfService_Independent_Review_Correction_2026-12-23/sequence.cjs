const test=require('node:test');const assert=require('node:assert/strict');const fs=require('node:fs');
const vm=require('node:vm');const path=require('node:path');
const base=path.resolve('stepB_app');
const src=p=>fs.readFileSync(path.join(base,p),'utf8');
function load(p,stubs,extra={}){const m={exports:{}};vm.runInNewContext('(function(require,module,exports){'+src(p)+'\n})',{process,setInterval:()=>({unref(){}}),...extra})(n=>Object.hasOwn(stubs,n)?stubs[n]:require(n),m,m.exports);return m.exports;}
function poolFixture(capacity){
 let busy=0,max=0,waiters=[],store=new Map(),lock=Promise.resolve(),acquisitions=0;
 const pool={on(){},async getConnection(){
  if(busy>=capacity)await new Promise(r=>waiters.push(r));else busy++;
  acquisitions++;max=Math.max(max,busy);
  let unlock, local, began=false;
  return {async beginTransaction(){began=true;const old=lock;lock=new Promise(r=>unlock=r);await old;local=new Map(store);},
   async execute(sql,args){assert.ok(began);const key=args.join(':');if(sql.includes('INSERT INTO UserSequenceT')){assert.match(sql,/ON DUPLICATE KEY UPDATE NextID = NextID \+ 1/);local.set(key,(local.get(key)||0)+1);return [{affectedRows:1}];}return [[{NextID:local.get(key)}]];},
   async query(){return [[{SessionTimeZone:'+00:00'}]];},
   async commit(){store=local;began=false;unlock();},async rollback(){if(began){began=false;unlock();}},release(){const next=waiters.shift();if(next)next();else busy--;}};
 }};
 const processStub={env:{DB_HOST:'test',DB_USER:'test',DB_PASSWORD:'test',DB_NAME:'test',DB_PORT:'3306',DB_CONNECTION_LIMIT:String(capacity)},exit(){assert.fail()}};
 const lib=load('dbConnection.js',{'dotenv':{config(){}},'mysql2/promise':{createPool:()=>pool},'./logger':{error(){},info(){}}},{process:processStub});
 return {pool,lib,get acquisitions(){return acquisitions},get max(){return max}};
}
for(const capacity of [1,5])test('actual allocator with synthetic bounded pool '+capacity+'; 20 concurrent calls, caller-owned rollback and standalone',async()=>{
 const f=poolFixture(capacity);await f.lib.ready;
 const calls=await Promise.all(Array.from({length:20},()=>f.lib.getNextUserSpecificID(1,'Test','ID')));
 assert.deepEqual(calls.sort((a,b)=>a-b),Array.from({length:20},(_,i)=>i+1));
 const conn=await f.pool.getConnection();await conn.beginTransaction();const before=f.acquisitions;
 assert.equal(await f.lib.getNextUserSpecificID(1,'Test','ID',conn),21);assert.equal(f.acquisitions,before);
 await conn.rollback();conn.release();assert.equal(await f.lib.getNextUserSpecificID(1,'Test','ID'),21);assert.ok(f.max<=capacity);
});
function routeFixture(file,commitFails=false){
 const registrations=[],chain=new Proxy(function(){return chain},{get:()=>chain}),router={};
 for(const method of ['get','post','put','delete','use'])router[method]=(...args)=>registrations.push({method,args});
 let committed=false,count=0;
 const conn={async query(sql){if(sql.includes('SELECT WeightID, DateWeight, Weight FROM WeightsT'))return [[{WeightID:7,DateWeight:'2026-01-01',Weight:100}]];if(sql.includes('SELECT 1 FROM etfSymbolT'))return [[{}]];if(sql.includes('totalBought'))return [[{totalBought:9}]];if(sql.includes('totalSold'))return [[{totalSold:0}]];if(sql.includes('SELECT'))return [[]];return [{insertId:7,affectedRows:1}];}};
 const handleDbError=(e,r)=>r.status(500).json({error:'fixture'});
 const stub={'express':{Router:()=>router},'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>true})},'../dbConnection':{pool:conn,getNextUserSpecificID:async(u,t,k,c)=>{assert.equal(c,conn);count++;return 1;}},
 '../utils':{holidays:[],handleDbError,withTransaction:async cb=>{const result=await cb(conn);if(commitFails)throw Error('commit failed');committed=true;return result;}},'../middleware/auth':()=>{},'../middleware/handleValidationErrors':()=>{},'../logger':{error(){},warn(){}}};
 stub['../services/etfCredentials']={...require(path.join(base,'services/etfCredentials.js')),requireProviderReadiness(){}};
 load(file,stub);
 return {registrations,get count(){return count},async invoke(method,endpoint,body){const handler=registrations.find(x=>x.method===method&&x.args[0]===endpoint).args.at(-1);const r={statusCode:200,status(n){this.statusCode=n;return this},json(b){if(this.statusCode<400)assert.equal(committed,true,'success before commit');this.body=b;return this}};await handler({body,query:{},params:{},user:{userId:1}},r);return r;}};
}
for(const [file,ep,body,ids,status] of [
 ['routes/etf.js','/activity/buy',{etfCategoryID:1,etfSymbolID:1,TransactionDate:'2026-01-01',Shares:2,PurchaseCost:1},1,200],
 ['routes/etf.js','/activity/sell',{etfCategoryID:1,etfSymbolID:1,TransactionDate:'2026-01-01',Shares:2,SalePrice:1},1,200],
 ['routes/weights.js','/',{DateWeight:'2026-01-01',Weight:100,Activities:[{ActivityName:'Walk'}]},2,201],
 ['routes/activities.js','/',{activity:'Walk'},1,201],
 ['routes/weights.js','/:userWeightId/full',{DateWeight:'2026-01-01',Weight:101,Activities:[{ActivityName:'Walk'}]},1,200]
])test(file+' '+ep+' allocator and no premature success; commit failure',async()=>{
 for(const fail of [false,true]){const f=routeFixture(file,fail);const r=await f.invoke(ep.includes('/full')?'put':'post',ep,body);assert.equal(f.count,ids);assert.equal(r.statusCode,fail?500:status);}
});

test('actual budget recurrence helper uses existing transaction, children preserved, invalid input blocks allocator',async()=>{
 const text=src('routes/budget.js')+'\nmodule.exports = { insertRecurrence };';
 const chain=new Proxy(function(){return chain},{get:()=>chain}), router=new Proxy({},{get:()=>()=>{}});
 let calls=0,queries=[];
 const db={query:async(sql,args)=>{queries.push({sql,args});return [{insertId:9}]}};
 const m={exports:{}};
 new Function('require','module','exports',text)(n=>({'express':{Router:()=>router},'express-validator':{param:chain,validationResult:()=>({isEmpty:()=>true})},'../dbConnection':{pool:db,getNextUserSpecificID:async(u,t,k,c)=>{assert.equal(c,db);calls++;return 5;}},'../middleware/auth':()=>{},'../utils':{handleDbError(){},withTransaction(){}}}[n]),m,m.exports);
 assert.equal(await m.exports.insertRecurrence(db,1,{FrequencyType:'Weekly',IntervalNumber:1,RangeType:'NoEnd',WeeklyDays:['Monday','Friday']}),9);
 assert.equal(calls,1);assert.equal(queries.length,5);assert.equal(queries[0].args[1],5);
 await assert.rejects(m.exports.insertRecurrence(db,1,{FrequencyType:'Invalid'}));assert.equal(calls,1);
});
