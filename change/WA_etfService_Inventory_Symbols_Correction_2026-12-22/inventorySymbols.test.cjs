'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const {DatabaseSync}=require('node:sqlite');
const root=process.env.WA_INV_ROOT||'inv_candidate';
const oldRoot='inv_original';
const source=(base,rel)=>fs.readFileSync(path.join(base,rel),'utf8');
const rel='routes/etf.js';
const compare='httpdocs/etfCompare.html';
const auth=()=>{throw Error('auth fixture not directly invoked');};
const readiness=()=>{throw Error('unexpected credential gate');};
function fixture(base=root){
    const db=new DatabaseSync(':memory:');
    db.exec(`CREATE TABLE etfActivityT(UserID INTEGER, etfCategoryID INTEGER, etfSymbolID INTEGER, TransactionType TEXT, Shares NUMERIC, PurchaseCost NUMERIC);
    CREATE TABLE etfSymbolT(etfSymbolID INTEGER PRIMARY KEY, UserID INTEGER, symbol TEXT COLLATE NOCASE, name TEXT, listDate TEXT);
    CREATE TABLE etfCategoryT(etfCategoryID INTEGER PRIMARY KEY, UserID INTEGER, category TEXT);
    INSERT INTO etfCategoryT VALUES(1,1,'A'),(2,1,'B'),(3,2,'A');
    INSERT INTO etfSymbolT VALUES(1,1,'HELD','Held','2020-01-01'),(2,1,'SOLD','Sold','2020-01-01'),(3,1,'DUP','Dup','2020-01-01'),(4,1,'SHORT','Short','2020-01-01'),(5,2,'OTHER','Other','2020-01-01'),(6,1,'OTHERGROUP','Othergroup','2020-01-01'),(7,1,'FRACTION','Fraction','2020-01-01'),(8,1,'EXACT','Exact','2020-01-01');
    INSERT INTO etfActivityT VALUES
      (1,1,1,'BUY',8,10),(1,1,1,'SELL',3,NULL),
      (1,1,2,'BUY',4,12),(1,1,2,'SELL',4,NULL),
      (1,1,3,'BUY',2,10),(1,2,3,'BUY',2,10),
      (1,1,4,'SELL',2,NULL),(2,3,5,'BUY',1,20),
      (1,1,6,'BUY',1,10),(1,2,6,'SELL',2,NULL),
      (1,1,7,'BUY',0.75,10),(1,1,7,'SELL',0.5,NULL),
      (1,1,8,'BUY',0.5,10),(1,1,8,'SELL',0.5,NULL)`);
    const registrations=[],router={};
    for(const method of ['get','post','put','delete','use'])router[method]=(...args)=>registrations.push({method,args});
    const chain=new Proxy(()=>chain,{get:()=>chain});
    const metrics={queries:[],provider:0,errors:[],mode:'ok'};
    const conn={query:async(sql,args)=>{
        metrics.queries.push({sql,args});
        if(metrics.mode==='fail')throw Error('private fixture DB detail');
        return [db.prepare(sql).all(...args).map(row=>({...row}))];
    }};
    class CredentialError extends Error{}
    const stubs={
        express:{Router:()=>router},'express-validator':{body:chain,param:chain,query:chain,validationResult:()=>({isEmpty:()=>true})},
        '../middleware/auth':auth,
        '../services/etfCredentials':{getCredentialService:()=>({request:async()=>{metrics.provider++;return {data:{c:42}}}}),requireProviderReadiness:readiness,CredentialError,sendError:()=>assert.fail()},
        '../dbConnection':{},'../utils':{holidays:[],withTransaction:async f=>f(conn)},'../logger':{error:m=>metrics.errors.push(m),warn(){},info(){}}
    };
    const module={exports:{}};
    new Function('require','module','exports',source(base,rel))(name=>Object.hasOwn(stubs,name)?stubs[name]:require(name),module,module.exports);
    const registration=(endpoint)=>registrations.find(r=>r.method==='get'&&r.args[0]===endpoint);
    async function run(endpoint,userId,query={}){
        const response={statusCode:200,status(n){this.statusCode=n;return this;},json(body){this.body=body;return this;}};
        await registration(endpoint).args.at(-1)({user:{userId},query,body:{userId:2},etfCredentials:{}},response);
        return response;
    }
    return {db,registrations,registration,run,metrics};
}
const symbols='/activity/inventory-symbols',inventory='/activity/inventory';
test('IS-01/02/03: actual route SQL, positive/zero/negative/fractional holdings, duplicates and empty user',async()=>{
    const f=fixture();
    try{
        let r=await f.run(symbols,1);
        assert.equal(r.statusCode,200);
        assert.deepEqual(r.body,{message:'Success',data:['DUP','FRACTION','HELD','OTHERGROUP'].map(symbol=>({symbol}))});
        r=await f.run(symbols,99);assert.deepEqual(r.body,{message:'Success',data:[]});
        assert.equal(f.metrics.provider,0);
        assert.equal(f.metrics.queries.length,2);
        for(const q of f.metrics.queries){assert.match(q.sql,/^SELECT DISTINCT/);assert.equal(q.args.length,1);}
    }finally{f.db.close()}
});
test('IS-04: authenticated user scope, foreign query/body IDs ignored and mismatched join ownership excluded',async()=>{
    const f=fixture();
    try{
        f.db.exec("INSERT INTO etfActivityT VALUES(1,1,5,'BUY',1,10),(1,3,2,'BUY',10,10)");
        assert.deepEqual((await f.run(symbols,1,{userId:2})).body.data.map(x=>x.symbol),['DUP','FRACTION','HELD','OTHERGROUP']);
        assert.deepEqual((await f.run(symbols,2,{userId:1})).body.data,[{symbol:'OTHER'}]);
        assert.deepEqual(f.metrics.queries.map(q=>q.args),[[1],[2]]);
        assert.equal(f.metrics.provider,0);
    }finally{f.db.close()}
});
test('IS-05/06/07: registrations preserve auth, no provider readiness on new endpoint; safe DB failure',async()=>{
    const f=fixture(),old=fixture(oldRoot);
    try{
        assert.deepEqual(f.registration(symbols).args.slice(0,-1),[symbols,auth]);
        assert.deepEqual(f.registration(inventory).args.slice(0,-1),[inventory,auth,readiness]);
        const signature=x=>x.registrations.map(r=>[r.method,r.args[0],r.args.length,r.args.includes(auth),r.args.includes(readiness)]);
        assert.deepEqual(signature(f).filter(r=>r[1]!==symbols),signature(old));
        const response=await f.run(symbols,1);assert.equal(response.statusCode,200);
        f.metrics.mode='fail';
        const failed=await f.run(symbols,1);
        assert.equal(failed.statusCode,500);
        assert.deepEqual(failed.body,{message:'Server error (be)'});
        assert.equal(f.metrics.errors.length,1);assert.ok(!f.metrics.errors[0].includes('private'));
        assert.equal(f.metrics.provider,0);
    }finally{f.db.close();old.db.close()}
});
test('IS-08/09: actual changed browser loader and rendering of both tables with cached and fresh data',async()=>{
    const html=source(root,compare);
    const scripts=[...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)].map(m=>m[1]);
    for(const s of scripts)new vm.Script(s);
    const s=scripts.find(s=>s.includes('async function loadInventorySymbols')).replace(/\r\n/g,'\n');
    const take=(a,b)=>s.slice(s.indexOf(a),s.indexOf(b,s.indexOf(a)));
    const elements=new Map(),calls=[],rendered={};
    function cell(){return {textContent:'',classList:{items:[],add(n){this.items.push(n)}},appendChild(){}};}
    const document={
        getElementById:id=>{
            if(!elements.has(id))elements.set(id,{value:{category:'A',rows:'5',sortBy:'YTD',order:'desc'}[id]||'',textContent:'2026-12-22'});
            return elements.get(id);
        },
        querySelectorAll:()=>[],
        querySelector:id=>({set innerHTML(v){rendered[id]=[];},insertRow(){const row=[];rendered[id].push(row);return {insertCell(){const c=cell();row.push(c);return c;}}}}),
        createElement:()=>({dataset:{}})
    };
    let fail=false,log=[];
    const data=[{symbol:'HELD',name:'held',price:'42',returns:{YTD:'5', '1Y':'1'}},{symbol:'SOLD',name:'sold',price:'1',returns:{YTD:'1', '1Y':'5'}}];
    const ctx=vm.createContext({document,console:{log:m=>log.push(m),warn(){},error(){}},alert:()=>assert.fail(),URLSearchParams,Date,
        fetchWithAuth:async url=>{calls.push(url);if(url.includes('/etf/compare?'))return {current:data,past:data};assert.equal(url,'/etf'+symbols);if(fail)throw Error('fixture');return {data:[{symbol:' held '}]};}});
    vm.runInContext('let inventorySymbols=new Set();\n'+take('async function loadInventorySymbols()', '// ─────────────────────────────────────────────')+
        take('const CACHE_TTL_MS =','// ─────────────────────────────────────────────\n// Load tables')+
        take('async function loadTables()', '// ─────────────────────────────────────────────\n// Render table')+
        take('function renderTable(', '// ─────────────────────────────────────────────\n// Invest modal')+
        take('let lastFullCurrent =','// Attach listeners'),ctx);
    await vm.runInContext('loadTables()',ctx);
    for(const id of ['#currentTable tbody','#pastTable tbody']){
        assert.ok(rendered[id][0][0].classList.items.includes('inventory-symbol'));
        assert.ok(!rendered[id][1][0].classList.items.includes('inventory-symbol'));
    }
    await vm.runInContext('loadTables()',ctx);
    assert.equal(calls.filter(u=>u.includes('/etf/compare?')).length,1);
    assert.equal(calls.filter(u=>u==='/etf'+symbols).length,2);
    assert.ok(log.some(x=>x.includes('Using cached data')));
    const totalRequests=calls.length;
    document.getElementById('sortBy').value='1Y';
    vm.runInContext('onSortByChange()',ctx);
    assert.equal(rendered['#currentTable tbody'][0][0].textContent,'SOLD');
    document.getElementById('order').value='asc';
    vm.runInContext('refreshTablesFromCache()',ctx);
    assert.equal(rendered['#currentTable tbody'][0][0].textContent,'HELD');
    assert.ok(rendered['#currentTable tbody'][0][0].classList.items.includes('inventory-symbol'));
    assert.equal(calls.length,totalRequests);
    fail=true;await vm.runInContext('loadTables()',ctx);
    assert.equal(calls.filter(u=>u.includes('/etf/compare?')).length,1);
    assert.ok(!rendered['#currentTable tbody'][0][0].classList.items.includes('inventory-symbol'));
});
test('IS-10: original vs final full inventory route exact bytes and outputs; inventory-symbol list is original positive holdings set',async()=>{
    const old=fixture(oldRoot),f=fixture();
    try{
        const a=await old.run(inventory,1),b=await f.run(inventory,1);
        assert.equal(a.statusCode,200);assert.equal(b.statusCode,a.statusCode);assert.deepEqual(b.body,a.body);
        assert.ok(old.metrics.provider>0);assert.equal(f.metrics.provider,old.metrics.provider);
        const before=f.metrics.provider;
        const r=await f.run(symbols,1);
        assert.deepEqual(r.body.data.map(x=>x.symbol),[...new Set(a.body.data.map(x=>x.symbol))].sort());
        assert.equal(f.metrics.provider,before);
    }finally{old.db.close();f.db.close()}
});
test('structural: exact sole URL replacement and route insertion; unchanged HTML/CSS/scripts, full existing routes and formulas',()=>{
    const a=source(oldRoot,compare),b=source(root,compare);
    assert.equal(b.replace("fetchWithAuth('/etf/activity/inventory-symbols')","fetchWithAuth('/etf/activity/inventory')"),a);
    const original=source(oldRoot,rel),final=source(root,rel);
    const start=final.indexOf('// GET /etf/activity/inventory-symbols');
    const end=final.indexOf('// GET /etf/activity/inventory\r\n',start);
    assert.ok(start>=0&&end>start);
    assert.equal(final.slice(0,start)+final.slice(end),original);
    const server=source('candidate','server.js');
    assert.ok(server.includes("app.use('/etf', authenticateToken, requireAppAccess('etf_investing')"));
    assert.ok(server.includes("'/etf'\r\n], (req, res, next) => {\r\n  res.set('Cache-Control', 'no-store');"));
});
