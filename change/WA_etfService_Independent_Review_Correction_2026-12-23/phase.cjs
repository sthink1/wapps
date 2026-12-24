'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const fs = require('node:fs');
const vm = require('node:vm');
const { EventEmitter } = require('node:events');
const base = path.resolve(process.env.WA_TEST_CANDIDATE || 'candidate');
const C = require(path.join(base,'services/etfCredentials.js'));
const env = { ETF_TOKEN_KEY_V1: '11'.repeat(32) };
const providers = ['TIINGO','FINNHUB','MASSIVE'].map((ProviderCode,i)=>({etfProviderID:i+1,ProviderCode,ProviderName:ProviderCode,IsRequired:1,IsActive:1,DisplayOrder:i+1}));
const clone = r => ({...r});
function fixture() {
    const rows = new Map();
    let calls=0, mode='valid', last;
    const defs=providers.map(clone);
    const pool={ async query(sql,args){
        if(sql.includes('LEFT JOIN')) return [defs.filter(p=>p.IsActive || rows.has(args[0]+':'+p.etfProviderID)).map(p=>({...p,...rows.get(args[0]+':'+p.etfProviderID)}))];
        if(sql.startsWith('INSERT')) {
            const [UserID,etfProviderID,EncryptedToken,InitializationVector,AuthenticationTag,EncryptionKeyVersion]=args;
            rows.set(UserID+':'+etfProviderID,{UserID,etfProviderID,EncryptedToken,InitializationVector,AuthenticationTag,EncryptionKeyVersion,CredentialStatus:'VERIFIED',VerifiedAt:'fixture'});return [{affectedRows:1}];
        }
        if(sql.startsWith('DELETE')) {rows.delete(args.join(':'));return [{affectedRows:1}];}
        if(sql.startsWith('UPDATE')) {
            const [u,p,iv]=args, r=rows.get(u+':'+p);
            if(!r||!r.InitializationVector.equals(iv))return [{affectedRows:0}];
            r.CredentialStatus=sql.includes("='REAUTH_REQUIRED'")?'REAUTH_REQUIRED':'VERIFIED';return [{affectedRows:1}];
        }
        throw Error('Unexpected SQL');
    }};
    async function fetchImpl(url,options) {
        calls++;last={url,options};
        if(mode==='timeout')throw Error('fixture timeout');
        if(mode==='limit')return Response.json({}, {status:429});
        if(mode==='invalid')return Response.json({message:'Auth Token was not correct'}, {status:url.includes('tiingo')?200:401});
        if(mode==='plan')return Response.json({message:'not entitled'}, {status:403});
        if(mode==='malformed')return Response.json({message:'unknown'});
        if(url.includes('tiingo'))return Response.json({message:'You successfully sent a request'});
        if(url.includes('finnhub'))return Response.json({c:100});
        return Response.json({status:'OK',results:{ticker:'SPY'}});
    }
    const axios={async get(url,options){last={url,options};calls++;
        if(mode==='invalid')throw {response:{status:401,data:{message:'Invalid API key'}}};
        if(mode==='limit')throw {response:{status:429,data:{}}};
        if(mode==='plan')throw {response:{status:403,data:{message:'not entitled'}}};
        if(mode==='200invalid')return {status:200,data:{message:'Auth Token was not correct'}};
        return {status:200,data:{c:100}};
    }};
    const service=C.createCredentialService({pool,env,fetchImpl,axios});
    return {service,rows,defs,set mode(v){mode=v},get calls(){return calls},get last(){return last}};
}
async function fill(f,u=1) {for(const p of providers)await f.service.manage(u,p.ProviderCode,'save','synthetic-'+u+'-'+p.ProviderCode);}
test('AES round trip, random IV, ciphertext, version, mismatch, cross-account/provider and tag tampering',()=>{
    const k=C.keyring(env), value='synthetic-test-123';
    const r={etfProviderID:1,...C.encrypt(value,3,1,k)};
    const second=C.encrypt(value,3,1,k);
    assert.notDeepEqual(r.InitializationVector,second.InitializationVector);
    assert.notDeepEqual(r.EncryptedToken,Buffer.from(value));
    assert.equal(C.decrypt(r,3,k).toString(),value);
    assert.throws(()=>C.decrypt(r,4,k));
    assert.throws(()=>C.decrypt({...r,etfProviderID:2},3,k));
    assert.throws(()=>C.decrypt({...r,AuthenticationTag:Buffer.alloc(16)},3,k));
    assert.throws(()=>C.decrypt(r,3,C.keyring({ETF_TOKEN_KEY_V1:'22'.repeat(32)})));
    assert.throws(()=>C.encrypt(value,3,1,C.keyring({})));
    assert.ok(C.matches(Buffer.from(value),value));
    assert.ok(!C.matches(Buffer.from(value),'other'));
});
test('all providers save, status only metadata, dynamic rule, no verification on status or compare',async()=>{
    const f=fixture();assert.equal((await f.service.status(1)).ready,false);
    for(const p of providers) {
        await f.service.manage(1,p.ProviderCode,'save','key-'+p.ProviderCode);
        assert.ok(!f.last.url.includes('key-'));
        assert.equal(f.last.options.redirect,'error');
    }
    const before=f.calls,s=await f.service.status(1);
    assert.equal(s.requiredCount,3);assert.equal(s.verifiedCount,3);assert.equal(s.ready,true);
    assert.ok(!JSON.stringify(s).includes('EncryptedToken'));
    assert.ok(!JSON.stringify(s).includes('key-'));
    assert.deepEqual(await f.service.manage(1,'TIINGO','compare','key-TIINGO'),{matches:true});
    assert.deepEqual(await f.service.manage(1,'TIINGO','compare','wrong'),{matches:false});
    assert.equal(f.calls,before);
    f.defs.push({etfProviderID:4,ProviderCode:'FUTURE',ProviderName:'Future',IsRequired:1,IsActive:1});
    assert.equal((await f.service.status(1)).requiredCount,4);
    assert.equal((await f.service.status(1)).ready,false);
    await assert.rejects(f.service.loadRequired(1),{code:'ETF_SERVICES_REQUIRED'});
});
test('invalid replacement retains original, saved key can be tested and replaced, removal affects readiness',async()=>{
    const f=fixture();await fill(f);
    const before=f.rows.get('1:1');f.mode='invalid';
    await assert.rejects(f.service.manage(1,'TIINGO','save','bad'),{code:'TOKEN_REJECTED'});
    assert.deepEqual(f.rows.get('1:1'),before);
    f.mode='valid';await f.service.manage(1,'TIINGO','test');
    assert.equal(f.last.options.headers.Authorization,'Token synthetic-1-TIINGO');
    await f.service.manage(1,'TIINGO','save','replacement');
    assert.deepEqual(await f.service.manage(1,'TIINGO','compare','replacement'),{matches:true});
    await f.service.manage(1,'TIINGO','remove');
    assert.equal((await f.service.status(1)).ready,false);
});
test('provider limits, plan denial, malformed response and timeout preserve credentials',async()=>{
    const f=fixture();await fill(f);
    for(const [mode,code] of [['limit','PROVIDER_LIMIT'],['plan','PROVIDER_PLAN'],['malformed','PROVIDER_UNAVAILABLE'],['timeout','PROVIDER_UNAVAILABLE']]){
        f.mode=mode;await assert.rejects(f.service.manage(1,'FINNHUB','test'),{code});
        assert.equal((await f.service.status(1)).ready,true);
    }
    f.mode='invalid';await assert.rejects(f.service.manage(1,'FINNHUB','test'),{code:'TOKEN_REJECTED'});
    assert.equal((await f.service.status(1)).ready,false);
    f.mode='valid';await f.service.manage(1,'FINNHUB','test');assert.equal((await f.service.status(1)).ready,true);
});
test('user isolation, provider header routing, no fallback, revision changes and old rejection cannot overwrite replacement',async()=>{
    const f=fixture();await fill(f,1);assert.equal((await f.service.status(2)).ready,false);await fill(f,2);
    const a=await f.service.loadRequired(1),b=await f.service.loadRequired(2);
    assert.notEqual(a.revision,b.revision);
    for(const [code,header,value] of [['TIINGO','Authorization','Token synthetic-1-TIINGO'],['FINNHUB','X-Finnhub-Token','synthetic-1-FINNHUB'],['MASSIVE','Authorization','Bearer synthetic-1-MASSIVE']]){
        await f.service.request(1,a,code,'/test');
        assert.equal(f.last.options.headers[header],value);
        assert.equal(f.last.options.maxRedirects,0);
        assert.ok(!f.last.url.includes('synthetic'));
    }
    await assert.rejects(f.service.request(1,a,'TIINGO','//other.example/key'),{code:'PROVIDER_UNAVAILABLE'});
    await f.service.manage(1,'TIINGO','save','new-key');const newer=await f.service.loadRequired(1);
    assert.notEqual(a.revision,newer.revision);
    f.mode='invalid';await assert.rejects(f.service.request(1,a,'TIINGO','/test'),{code:'TOKEN_REJECTED'});
    assert.equal((await f.service.status(1)).ready,true);assert.equal((await f.service.status(2)).ready,true);
    f.mode='200invalid';await assert.rejects(f.service.request(1,newer,'TIINGO','/test'),{code:'TOKEN_REJECTED'});
    assert.equal((await f.service.status(1)).ready,false);assert.equal((await f.service.status(2)).ready,true);
    a.clear();b.clear();newer.clear();
});
test('wrong keyring and corrupt ciphertext fail readiness safely',async()=>{
    const f=fixture();await fill(f);
    f.rows.get('1:1').AuthenticationTag=Buffer.alloc(16);
    assert.equal((await f.service.status(1)).providers[0].state,'UNAVAILABLE');
    await assert.rejects(f.service.loadRequired(1),{code:'CREDENTIAL_SERVICE_UNAVAILABLE'});
});

function loadModule(rel, stubs) {
    const module={exports:{}};
    vm.runInThisContext('(function(require,module,exports){'+fs.readFileSync(path.join(rel==='routes/etfService.js'?'stepB_git':base,rel),'utf8')+'\n})')(
        name=>{if(Object.hasOwn(stubs,name))return stubs[name];return require(name);},module,module.exports);
    return module.exports;
}
function routerStub() {
    const registrations=[];
    const router={registrations};
    for(const method of ['get','post','put','delete','use'])router[method]=(...args)=>registrations.push({method,args});
    return router;
}
function res() {
    const r=new EventEmitter();
    Object.assign(r,{statusCode:200,headers:{},set(k,v){this.headers[k]=v;return this},status(n){this.statusCode=n;return this},json(v){this.body=v;return this}});
    return r;
}
test('actual service route handlers: login, origin, malformed input, compare, rate limit, no-store',async()=>{
    const f=fixture(),router=routerStub();
    const mod=loadModule('routes/etfService.js',{'express':{Router:()=>router},'../services/etfCredentials':C});
    mod.createEtfServiceRouter({publicOrigin:'http://localhost:8080',service:f.service});
    const middleware=router.registrations[0].args[0],post=router.registrations.find(x=>x.method==='post').args[1];
    let r=res();middleware({},r,()=>assert.fail());assert.equal(r.statusCode,401);assert.equal(r.headers['Cache-Control'],'no-store');
    const req=(action,apiKey,origin='http://localhost:8080')=>({user:{userId:1,client:'web'},params:{provider:'TIINGO',action},
        get:()=>origin,is:()=>true,body:apiKey===undefined?{}:{apiKey}});
    r=res();await post(req('save','key','https://other.example'),r);assert.equal(r.statusCode,403);
    r=res();await post(req('save','bad key'),r);assert.equal(r.statusCode,400);
    r=res();const q=req('save','key');await post(q,r);assert.equal(r.body.verified,true);assert.equal(q.body.apiKey,undefined);
    r=res();await post(req('compare','key'),r);assert.equal(r.body.matches,true);
    for(let i=0;i<3;i++){r=res();await post(req('test'),r);assert.equal(r.statusCode,200);}
    r=res();await post(req('remove'),r);assert.equal(r.statusCode,429);
});
test('actual ETF route registration and nine personal request references; manual routes ungated',()=>{
    const router=routerStub(),auth=()=>{},gate=()=>{};
    const chain=new Proxy(function(){return chain},{get:()=>chain});
    loadModule('routes/etf.js',{'express':{Router:()=>router},'../services/etfCredentials':{...C,requireProviderReadiness:gate},
        'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>true})},
        '../logger':{},'../dbConnection':{},'../utils':{holidays:[]},'../middleware/auth':auth});
    const external=new Set(['post:/symbol','get:/compare','get:/finnhub-quote','get:/tiingo-proxy','get:/polygon-proxy','get:/activity/inventory']);
    for(const r of router.registrations) assert.equal(r.args.includes(gate),external.has(r.method+':'+r.args[0]),r.method+':'+r.args[0]);
    const s=fs.readFileSync(path.join(base,'routes/etf.js'),'utf8');
    assert.equal([...s.matchAll(/await providerGet\(/g)].length,9);
    assert.ok(!/process\.env\.(TIINGO|FINNHUB|POLYGON)_API_KEY/.test(s));
});
test('actual original and revised ETF handlers: comparison/inventory calculations, symbol save, quote and historical proxies', async()=>{
    const oldBase=path.resolve('stepB_original');
    const mockPrices = [];
    const today=new Date();
    for(let i=0;i<2300;i++){
        const d=new Date(today);d.setDate(d.getDate()-i);
        if(d.getDay()!==0&&d.getDay()!==6)mockPrices.push({date:d.toISOString().slice(0,10),close:100+i/100,adjClose:90+i/100});
    }
    const symbols=[{symbol:'SPY',name:'Fixture ETF',listDate:'2000-01-01'},{symbol:'QQQ',name:'Fixture 2',listDate:'2000-01-01'}];
    let calls=0;
    function provider(path){
        calls++;
        if(path.includes('/v3/reference'))return {data:{status:'OK',results:{active:true,name:'Fixture ETF',list_date:'2000-01-01'}}};
        if(path.includes('/quote'))return {data:{c:111}};
        if(path.includes('/prices'))return {data:mockPrices};
        return {data:{results:[{c:99}]}};
    }
    const inserts=[];
    const conn={async query(sql,args){
        if(sql.includes('totalBought'))return [[{...symbols[0],etfSymbolID:7,etfCategoryID:1,category:'Test',totalBought:10,totalSold:2,totalCostBasis:1000}]];
        if(sql.includes('SELECT s.symbol'))return [symbols];
        if(sql.includes('SELECT 1 FROM etfSymbolT'))return [[]];
        if(sql.includes('SELECT 1 FROM etfCategoryT'))return [[{exists:1}]];
        if(sql.includes('INSERT INTO etfSymbolT')){inserts.push(args);return [{affectedRows:1}];}
        throw Error('Unexpected fixture query '+sql);
    }};
    const chain=new Proxy(function(){return chain},{get:()=>chain});
    function register(root){
        const router=routerStub();
        const stubs={'express':{Router:()=>router},'axios':{get:async url=>provider(url)},
            '../services/etfCredentials':{...C,requireProviderReadiness:()=>{},getCredentialService:()=>({request:async (u,c,p,url)=>provider(url)})},
            'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>true})},
            '../logger':{error(){},warn(){},info(){}},'../dbConnection':{pool:conn},'../utils':{holidays:[],withTransaction:async fn=>fn(conn)},'../middleware/auth':()=>{}};
        const module={exports:{}};
        vm.runInThisContext('(function(require,module,exports){'+fs.readFileSync(path.join(root,'routes/etf.js'),'utf8')+'\n})')(
            name=>Object.hasOwn(stubs,name)?stubs[name]:require(name),module,module.exports);
        return router;
    }
    const old=register(oldBase),final=register(base);
    async function invoke(router,method,ep,query={},body={},userId=1,revision='r1'){
        const handler=router.registrations.find(r=>r.method===method&&r.args[0]===ep).args.at(-1);
        const response=res();
        await handler({query,body,user:{userId},etfCredentials:{revision}},response);
        assert.equal(response.statusCode,200,JSON.stringify(response.body));
        return response.body;
    }
    // Old quote route checks the legacy env var; synthetic fixture only.
    const previous=process.env.FINNHUB_API_KEY;process.env.FINNHUB_API_KEY='synthetic';
    try {
        for(const [method,ep,query,body] of [
            ['get','/compare',{category:'ALL',rows:'all',sortBy:'YTD'},{}],
            ['get','/activity/inventory',{},{}],
            ['post','/symbol',{}, {symbol:'SPY',etfCategoryID:1}],
            ['get','/finnhub-quote',{symbol:'SPY'},{}],
            ['get','/tiingo-proxy',{symbol:'SPY',date:'2026-12-21'},{}],
            ['get','/polygon-proxy',{symbol:'SPY',date:'2026-12-21'},{}]
        ]) assert.deepEqual(await invoke(final,method,ep,query,body),await invoke(old,method,ep,query,body),ep);
        assert.deepEqual(inserts[0],inserts[1]);
        const previousCalls=calls;
        const q={category:'ALL',rows:'all',sortBy:'YTD'};
        await invoke(final,'get','/compare',q);
        await invoke(final,'get','/compare',{...q,sortBy:'1M'});
        assert.equal(calls,previousCalls,'cache hit on repeated request and sort change');
        await invoke(final,'get','/compare',q,{},2);
        assert.ok(calls>previousCalls,'separate user cannot use cache');
        const c=calls;
        await invoke(final,'get','/compare',q,{},1,'r2');
        assert.ok(calls>c,'credential revision invalidates cache');
        const before=calls;
        await invoke(final,'get','/compare',{...q,nocache:'true'}, {},1,'r2');
        assert.ok(calls>before,'explicit bypass');
    } finally {if(previous===undefined)delete process.env.FINNHUB_API_KEY;else process.env.FINNHUB_API_KEY=previous;}
});

test('inactive provider with saved key may be removed only by its owner',async()=>{
 const f=fixture();
 await f.service.manage(1,'TIINGO','save','synthetic-key');
 f.defs[0].IsActive=0;
 const status=await f.service.status(1);
 assert.equal(status.providers[0].state,'INACTIVE');
 assert.equal(status.providers[0].required,false);
 assert.equal(status.requiredCount,2);
 await assert.rejects(f.service.manage(1,'TIINGO','test'),{code:'UNKNOWN_PROVIDER'});
 await assert.rejects(f.service.manage(2,'TIINGO','remove'),{code:'UNKNOWN_PROVIDER'});
 await f.service.manage(1,'TIINGO','remove');
 assert.equal((await f.service.status(1)).providers.some(p=>p.code==='TIINGO'),false);
});
test('actual compare/inventory handler: partial quota, plan and outage; no nested transaction; bounded provider work; incomplete responses not cached',async()=>{
 const chain=new Proxy(function(){return chain},{get:()=>chain});
 const symbols=Array.from({length:12},(_,i)=>({symbol:'S'+i,name:'Synthetic',listDate:'2000-01-01',etfSymbolID:i+1,etfCategoryID:1,category:'Test',totalBought:10,totalSold:2,totalCostBasis:1000}));
 const router=routerStub();let mode='PROVIDER_LIMIT', calls=0, active=0, max=0;
 const conn={query:async()=>[symbols]};
 const errors={PROVIDER_LIMIT:429,PROVIDER_PLAN:424,PROVIDER_UNAVAILABLE:502,TOKEN_REJECTED:422};
 const service={request:async()=>{
   calls++;active++;max=Math.max(max,active);
   await new Promise(r=>setImmediate(r));active--;
   throw new C.CredentialError(errors[mode],mode,'Synthetic safe error');
 }};
 loadModule('routes/etf.js',{'express':{Router:()=>router},'../services/etfCredentials':{...C,requireProviderReadiness:()=>{},getCredentialService:()=>service},
 'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>true})},'../logger':{error(){},warn(){}},'../dbConnection':{pool:conn},
 '../utils':{holidays:[],withTransaction:async()=>assert.fail('held connection')},'../middleware/auth':()=>{}});
 async function invoke(ep){const r=res();await router.registrations.find(x=>x.args[0]===ep).args.at(-1)({user:{userId:1},query:{rows:'all'},etfCredentials:{revision:'r'}},r);return r;}
 for(const ep of ['/compare','/activity/inventory']){
   for(const m of ['PROVIDER_LIMIT','PROVIDER_PLAN','PROVIDER_UNAVAILABLE']){
      mode=m;const before=calls;const r=await invoke(ep);
      assert.equal(r.statusCode,200);assert.equal(r.body.partial,true);assert.ok(r.body.warning);assert.ok(calls>before);
      if(m==='PROVIDER_LIMIT')assert.ok(calls-before<=6,'at most 3 outstanding per provider');
   }
   mode='TOKEN_REJECTED';const before=calls;const r=await invoke(ep);assert.equal(r.statusCode,422);assert.ok(calls-before<=3);
 }
 assert.ok(max<=3);
});
