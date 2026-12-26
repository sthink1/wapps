'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const candidate = path.resolve(process.env.WA_FC_ROOT || 'final_fc_app');
const baseline = path.resolve(process.env.WA_FC_ORIGINAL || 'final_fc_original');
const dep = path.resolve(process.env.WA_FC_DEPENDENCIES || baseline);
const error = code => Object.assign(new Error(code), {code});
const log = {error(){}, info(){}, warn(){}};
const src = (base, name) => fs.readFileSync(path.join(base, name), 'utf8');
function load(base, name, stubs, globals = {}) {
    const m = { exports: {} };
    vm.runInNewContext('(function(require,module,exports){' + src(base, name) + '\n})',
        {setInterval: () => ({unref(){}}), ...globals})(n => {
        if (Object.hasOwn(stubs, n)) return stubs[n];
        if (n === 'node:crypto') return require(n);
        throw new Error('Unexpected module: ' + n);
    }, m, m.exports);
    return m.exports;
}

// Explicit MODEL of symbol row locks, per-user sequence lock and snapshot
// conflict. No real mysql server, production data, providers or secrets.
function fixture({capacity = 5, base = candidate, fault, valid = true} = {}) {
    let active = 0, maxActive = 0, attempts = 0, conflicts = 0, rollbacks = 0, commits = 0;
    let destroyed = 0, waiters = [], counter = 4, version = 0;
    const records = Array.from({length:4}, (_,i) => ({
        id:i+1, user:1, cat:1, symbol:i+1, kind:'BUY', shares:100, cost:10
    }));
    const locks = new Map(), statements = [], registrations = [], retries = [];
    function releaseLocks(held) { for (const unlock of held.reverse()) unlock(); }
    async function lock(key, held) {
        const prior = locks.get(key) || Promise.resolve();
        let unlock;
        const next = new Promise(r => {unlock=r;});
        locks.set(key,next);
        await prior;
        held.push(() => {unlock(); if(locks.get(key)===next) locks.delete(key);});
    }
    const pool = {on(){}, async getConnection() {
        if (active >= capacity) await new Promise(r=>waiters.push(r));
        else active++;
        maxActive = Math.max(maxActive,active);
        let started=false, ended=false, snapshot=null, allocated, staged=null, id=0, held=[];
        function cleanup(){started=false;releaseLocks(held);held=[];}
        function done(){assert.ok(!ended);ended=true; const next=waiters.shift(); if(next) next();else active--;}
        return {
            async beginTransaction() {started=true;id=++attempts;if(fault?.begin)throw error(fault.begin);},
            async query(sql,args) {
                if(sql.includes('@@session.time_zone')) return [[{SessionTimeZone:'+00:00'}]];
                assert.ok(started); statements.push([sql,args]);
                if(sql.includes('SELECT 1 FROM etfSymbolT')) {
                    assert.match(sql,/FOR UPDATE/);
                    const [symbol,cat,user]=args;
                    if (cat!==1||user!==1||symbol<1||symbol>4) return [[]];
                    await lock('sym:'+symbol,held);return [[{}]];
                }
                if(sql.includes('totalBought')||sql.includes('totalSold')) {
                    if(snapshot===null) snapshot=version;
                    const [symbol,user]=args;
                    const buy=sql.includes('totalBought'), key=buy?'totalBought':'totalSold';
                    return [[{[key]:records.filter(r=>r.symbol===symbol&&r.user===user&&r.kind===(buy?'BUY':'SELL')).reduce((a,r)=>a+r.shares,0)}]];
                }
                if(sql.includes('INSERT INTO etfActivityT')) {
                    const [num,user,cat,symbol,date,shares,cost]=args;
                    assert.equal(num,allocated);
                    staged={id:num,user,cat,symbol,date,shares,cost,kind:sql.includes("'SELL'")?'SELL':'BUY'};
                    const code=fault?.insert?.(id,staged.kind);
                    if(code)throw error(code);
                    return [{affectedRows:1}];
                }
                throw Error('Unexpected query '+sql);
            },
            async execute(sql,args) {
                assert.ok(started); statements.push([sql,args]);
                if(sql.includes('INSERT INTO UserSequenceT')) {
                    assert.deepEqual(Array.from(args),[1,'etfActivityT']);
                    await lock('sequence',held);
                    if(snapshot!==null&&snapshot!==version){conflicts++;throw error('ER_CHECKREAD');}
                    allocated=counter+1;return [{affectedRows:1}];
                }
                if(sql.includes('SELECT NextID FROM UserSequenceT'))return [[{NextID:allocated}]];
                throw Error('Unexpected execute '+sql);
            },
            async commit() {
                if(fault?.commit)throw error(fault.commit);
                if(staged){assert.ok(!records.some(r=>r.id===staged.id)); records.push(staged);counter=allocated;version++;}
                commits++;cleanup();
            },
            async rollback() {rollbacks++;cleanup();if(fault?.rollback)throw error(fault.rollback);},
            release(){assert.ok(!started);done();},
            destroy(){cleanup();destroyed++;done();}
        };
    }};
    const env={DB_HOST:'fixture.invalid',DB_USER:'fixture',DB_PASSWORD:'not-a-real-secret',DB_NAME:'fixture',DB_PORT:'3306',DB_CONNECTION_LIMIT:String(capacity)};
    const db=load(dep,'dbConnection.js',{'dotenv':{config(){}},'mysql2/promise':{createPool:()=>pool},'./logger':log},{process:{env,exit(){assert.fail('Unexpected process.exit');}}});
    const utils=load(dep,'utils.js',{'./dbConnection':db,'./logger':{...log,info:m=>retries.push(m)}},{setTimeout:f=>queueMicrotask(f)});
    const router={}, chain=new Proxy(function(){return chain;},{get:()=>chain});
    for (const method of ['get','post','put','delete','use','patch']) router[method]=(...args)=>registrations.push({method,args});
    load(base,'routes/etf.js',{
        express:{Router:()=>router},'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>valid})},
        '../dbConnection':db,'../utils':utils,'../logger':log,'../middleware/auth':()=>{},
        '../services/etfCredentials':{getCredentialService(){assert.fail('Provider call');},requireProviderReadiness(){},CredentialError:class extends Error{},sendError(){assert.fail('Provider error');}}
    });
    function invoke(kind,symbol,shares=1,user=1) {
        const handler=registrations.find(x=>x.method==='post'&&x.args[0]==='/activity/'+kind).args.at(-1);
        const r={statusCode:200,status(code){this.statusCode=code;return this;},json(body){this.body=JSON.parse(JSON.stringify(body));return this;}};
        return handler({user:{userId:user},body:{etfCategoryID:1,etfSymbolID:symbol,TransactionDate:'2026-12-25',Shares:shares,SalePrice:12,PurchaseCost:9}},r).then(()=>r);
    }
    return {ready:db.ready,invoke,records,registrations,statements,retries,stats:()=>({active,maxActive,attempts,conflicts,rollbacks,commits,destroyed,counter})};
}
function check(f,count) {
    assert.equal(f.records.length,4+count);
    assert.equal(new Set(f.records.map(r=>r.id)).size,f.records.length);
    assert.equal(f.stats().counter,4+count);
    assert.equal(f.stats().active,0);
    for(let symbol=1;symbol<=4;symbol++) assert.ok(f.records.filter(r=>r.symbol===symbol).reduce((a,r)=>a+(r.kind==='BUY'?r.shares:-r.shares),0)>=0);
}
for(const capacity of [1,5]) {
    test('FC-01-A modeled pool '+capacity+': four simultaneous different-symbol sales x5',async()=>{
        const f=fixture({capacity});await f.ready;
        for(let i=0;i<5;i++) {
            const result=await Promise.all([1,2,3,4].map(s=>f.invoke('sell',s)));
            assert.deepEqual(result.map(r=>r.statusCode),[200,200,200,200]);
        }
        check(f,20);
        assert.ok(f.stats().maxActive<=capacity);
        if(capacity===5)assert.ok(f.stats().conflicts>0);
        console.log('MODEL A',capacity,JSON.stringify(f.stats()));
    });
    test('FC-01-B modeled pool '+capacity+': sale pairs x20',async()=>{
        const f=fixture({capacity});await f.ready;
        for(let i=0;i<20;i++) {
            const result=await Promise.all([f.invoke('sell',1),f.invoke('sell',2)]);
            assert.deepEqual(result.map(r=>r.statusCode),[200,200]);
        }
        check(f,40);
        if(capacity===5)assert.ok(f.stats().conflicts>0);
        console.log('MODEL B',capacity,JSON.stringify(f.stats()));
    });
    test('FC-01-C modeled pool '+capacity+': concurrent buy and sale x5',async()=>{
        const f=fixture({capacity});await f.ready;
        for(let i=0;i<5;i++) {
            const result=await Promise.all([f.invoke('buy',2),f.invoke('sell',1)]);
            assert.deepEqual(result.map(r=>r.statusCode),[200,200]);
        }
        check(f,10);
    });
}
test('FC-01-D same-symbol oversale: only valid sales commit; invalid sale does not retry',async()=>{
    const f=fixture();await f.ready;
    const result=await Promise.all(Array.from({length:4},()=>f.invoke('sell',1,30)));
    assert.deepEqual(result.map(r=>r.statusCode).sort(),[200,200,200,400]);
    assert.match(result.find(r=>r.statusCode===400).body.message,/Current inventory: 10\.000000/);
    check(f,3);assert.equal(f.stats().attempts,4);
});
test('FC-01 original reproduces modeled conflict and final succeeds',async()=>{
    const f=fixture({base:baseline});await f.ready;
    const result=await Promise.all([1,2,3,4].map(s=>f.invoke('sell',s)));
    assert.equal(result.filter(r=>r.statusCode===500).length,3);check(f,1);
});
test('FC-01-E staged insert fails once, replay rechecks symbol and both holdings queries; only one sale and sequence committed',async()=>{
    const f=fixture({fault:{insert:id=>id===1?'ER_CHECKREAD':null}});await f.ready;
    assert.equal((await f.invoke('sell',1)).statusCode,200);check(f,1);
    assert.equal(f.stats().attempts,2);assert.equal(f.stats().rollbacks,1);
    for(const term of ['FOR UPDATE','totalBought','totalSold','INSERT INTO UserSequenceT','INSERT INTO etfActivityT'])
        assert.equal(f.statements.filter(([sql])=>sql.includes(term)).length,2,term);
});
for(const [name,fault,attempts,destroyed] of [
    ['exhaustion',{insert:()=> 'ER_CHECKREAD'},4,0],
    ['uncertain commit',{commit:'ER_CHECKREAD'},1,0],
    ['rollback failed',{insert:()=> 'ER_CHECKREAD',rollback:'CONNECTION_LOST'},1,1],
    ['unrelated duplicate',{insert:()=> 'ER_DUP_ENTRY'},1,0],
    ['begin failed',{begin:'ER_CHECKREAD'},1,0]
]) test('FC-01-E '+name,async()=>{
    const f=fixture({fault});await f.ready;const r=await f.invoke('sell',1);
    assert.equal(r.statusCode,name==='unrelated duplicate'?400:500);check(f,0);
    assert.equal(f.stats().attempts,attempts);assert.equal(f.stats().destroyed,destroyed);
});
test('normal purchase and sale requests and response bodies exactly equivalent to baseline',async()=>{
    const a=fixture(),b=fixture({base:baseline});await Promise.all([a.ready,b.ready]);
    for(const kind of ['buy','sell']){
        const ra=await a.invoke(kind,1), rb=await b.invoke(kind,1);
        assert.deepEqual([ra.statusCode,ra.body],[rb.statusCode,rb.body]);
    }
    assert.deepEqual(JSON.parse(JSON.stringify(a.statements)),JSON.parse(JSON.stringify(b.statements)));assert.deepEqual(a.records,b.records);
    assert.deepEqual(a.registrations.map(x=>[x.method,x.args[0],x.args.length]),b.registrations.map(x=>[x.method,x.args[0],x.args.length]));
    check(a,2);
});
test('foreign owner, invalid validation and insufficient holdings still return original 400 without allocation',async()=>{
    for(const base of [baseline,candidate]) {
        const f=fixture({base});await f.ready;
        assert.equal((await f.invoke('sell',1,1,2)).statusCode,400);
        assert.equal((await f.invoke('sell',1,101)).statusCode,400);check(f,0);
        const g=fixture({base,valid:false});await g.ready;
        assert.equal((await g.invoke('sell',1)).statusCode,400);assert.equal(g.stats().attempts,0);check(g,0);
    }
});
