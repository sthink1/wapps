'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const candidate=path.resolve(process.env.WA_FC_ROOT||'final_fc_app');
const baseline=path.resolve(process.env.WA_FC_ORIGINAL||'final_fc_original');

class Element {
    constructor(tag='div',text='') {
        this.tagName=tag.toUpperCase();this.textContent=text;this.value='';
        this.children=[];this.dataset={};this.style={display:'none'};
        this.className='';this.type='';this.checked=false;this.disabled=false;
        this.events={};this.classes=new Set();
        this.classList={add:x=>this.classes.add(x),remove:x=>this.classes.delete(x),
            toggle:(x,yes)=>yes?this.classes.add(x):this.classes.delete(x),contains:x=>this.classes.has(x)};
    }
    get textContent(){return this._text;}
    set textContent(v){this._text=String(v??'');}
    get options(){return this.children;}
    get selectedIndex(){return this.children.findIndex(x=>x.value===this.value);}
    set selectedIndex(i){this.value=this.children[i]?.value||'';}
    appendChild(e){this.children.push(e);return e;}
    insertRow(){return this.appendChild(new Element('tr'));}
    insertCell(){return this.appendChild(new Element('td'));}
    replaceChildren(...es){this.children=es;}
    get innerHTML(){return this.children.map(e=>e.textContent+e.innerHTML).join('');}
    set innerHTML(v){assert.equal(v,'');this.replaceChildren();}
    querySelectorAll(tag){
        const found=[];
        function visit(node){for(const c of node.children){if(tag==='td'&&c.tagName==='TD')found.push(c);visit(c);}}
        visit(this);return found;
    }
    cloneNode(){return {querySelectorAll:()=>[],innerHTML:'synthetic allocation HTML'};}
    addEventListener(name,fn){this.events[name]=fn;}
}
const row=(i,past=false)=>({symbol:'SYM'+i,name:'Synthetic '+i,listDate:'2020-01-01',price:past?15+i:20+i,returns:Object.fromEntries(['1W','1M','YTD','1Y','3Y','5Y'].map(p=>[p,String(i+1)]))});
const defer=()=>{let resolve;const promise=new Promise(r=>resolve=r);return {promise,resolve};};
function fixture(base=candidate) {
    const html=fs.readFileSync(path.join(base,'httpdocs/etfCompare.html'),'utf8');
    const script=html.match(/<script>\s*([\s\S]*?)<\/script>/)[1];
    const elements=new Map(), bodies=new Map(), events={},docEvents={},calls=[],alerts=[],prints=[],clipboard=[];
    const el=id=>{if(!elements.has(id))elements.set(id,new Element());return elements.get(id);};
    for(const id of ['currentTable','pastTable','allocTable'])bodies.set(id,new Element('tbody'));
    for(const id of ['category','rows','sortBy','order','investBtn','investAmount','totalCost','remainder','summaryContent','investModal','summaryModal','currentDateDisplay','pastDateDisplay'])el(id);
    const first=new Element('option','Choose a Category');el('category').appendChild(first);
    el('rows').value='5';el('sortBy').value='1Y';el('order').value='desc';el('investBtn').disabled=true;
    const headers=['1W','1M','YTD','1Y','3Y','5Y'].map(t=>new Element('th',t));
    const checked=()=>bodies.get('currentTable').children.flatMap(r=>r.children.flatMap(c=>c.children.filter(e=>e.tagName==='INPUT'&&e.checked)));
    const document={getElementById:el,createElement:tag=>new Element(tag),
        querySelector:s=>s==='.modal-content'?new Element():bodies.get(s.match(/^#(\w+) tbody$/)?.[1]),
        querySelectorAll:s=>s==='th.perf'?headers:s.includes('input[type="checkbox"]:checked')?checked():
            s.match(/^#(\w+) tbody tr$/)?bodies.get(s.match(/^#(\w+) tbody tr$/)[1]).children:[],
        addEventListener:(n,f)=>{docEvents[n]=f;},hidden:false};
    const local=new Map([['token','fixture-A']]);
    let responseMode='complete',hold,holdPath,holdJson=false,inventoryMode='normal',reloads=0;
    const window={addEventListener:(n,f)=>{events[n]=f;},location:{reload:()=>reloads++},
        print:()=>prints.push('report'),open:()=>{let content='';return {document:{write:x=>{content+=x;},close(){}},focus(){},print(){prints.push(content);}};}};
    const sandbox={document,window,navigator:{clipboard:{async writeText(s){clipboard.push(s);}}},
        localStorage:{getItem:k=>local.get(k)||null},fetch:async(url,options)=>{
            calls.push({url,auth:options.headers.Authorization});
            const path=new URL(url,'https://fixture.invalid').pathname;
            let status=200,data;
            if(path==='/etf/category')data={data:[{category:'Private A'},{category:'Private B'}]};
            else if(path==='/etf/activity/inventory-symbols'){
                if(inventoryMode==='error'){status=429;data={code:'PROVIDER_LIMIT'};}else data={data:[{symbol:'SYM0'},{symbol:'SYM4'}]};
            }else if(path==='/etf/compare'){
                if(responseMode==='unauthorized'){status=401;data={};}
                else if(responseMode==='limit'){status=429;data={code:'PROVIDER_LIMIT'};}
                else{
                    const n=new URL(url,'https://fixture.invalid').searchParams.get('rows');
                    const count=n==='all'?8:Math.min(+n,8);
                    data={current:Array.from({length:count},(_,i)=>row(i)),past:Array.from({length:count},(_,i)=>row(count-i-1,true)),partial:responseMode==='partial'};
                }
            } else throw Error('Unapproved path '+url);
            const gate=holdPath===path?hold:null;
            if(gate&&!holdJson)await gate.promise;
            return {status,ok:status===200,async json(){if(gate&&holdJson)await gate.promise;return data;}};
        },console:{log(){},error(){},warn(){}},URLSearchParams,alert:m=>alerts.push(m),
        isMarketClosed:()=>false};
    vm.createContext(sandbox);vm.runInContext(script,sandbox);
    const run=expr=>vm.runInContext(expr,sandbox);
    const initialize=async()=>{await run('populateCategories()');el('currentDateDisplay').textContent='2026-12-23';el('pastDateDisplay').textContent='2025-12-23';el('category').value='Private A';};
    const load=()=>run('loadTables()');
    const state=()=>JSON.parse(run('JSON.stringify({cache:Object.keys(categoryCache).length,coverage:loadedCoverage,current:lastFullCurrent.length,past:lastFullPast.length,inventory:inventorySymbols.size,selected:(window.selectedInvest||[]).length})'));
    return {html,run,initialize,load,state,el,bodies,headers,calls,alerts,prints,clipboard,events,docEvents,window,local,document,
        setMode:m=>responseMode=m,setInventory:m=>inventoryMode=m,hold(path,json=false){hold=defer();holdPath=path;holdJson=json;return hold;},
        count:()=>calls.filter(c=>c.url.startsWith('/etf/compare?')).length,get reloads(){return reloads;}};
}
function assertCleared(f) {
    assert.deepEqual(f.state(),{cache:0,coverage:0,current:0,past:0,inventory:0,selected:0});
    for(const id of ['currentTable','pastTable','allocTable'])assert.equal(f.bodies.get(id).children.length,0,id);
    assert.equal(f.el('category').options.length,1);
    assert.equal(f.el('category').value,'');
    assert.equal(f.el('investBtn').disabled,true);
    assert.equal(f.el('investAmount').value,'');
    assert.equal(f.el('summaryContent').textContent,'');
    assert.equal(f.el('totalCost').textContent,'0.00');
    assert.equal(f.el('remainder').textContent,'0.00');
    assert.equal(f.el('investModal').style.display,'none');
    assert.equal(f.el('summaryModal').style.display,'none');
    assert.ok(f.headers.every(h=>!h.classList.contains('sorted-column')));
}
async function populated(f){
    await f.initialize();await f.load();
    assert.equal(f.bodies.get('currentTable').children.length,5);
    const checked=f.bodies.get('currentTable').children[0].children[2].children[0];checked.checked=true;
    f.run('openInvestModal()');f.el('investAmount').value='100';f.run('calculateAllocation()');f.run('openSummaryModal()');
    assert.equal(f.bodies.get('allocTable').children.length,1);
    assert.match(f.el('summaryContent').textContent,/Private A/);
}
test('FR-02 original reproduces stale rendered rows after same-tab token change',async()=>{
    const f=fixture(baseline);await populated(f);const n=f.calls.length;
    f.local.set('token','fixture-B');await f.load();assert.equal(f.calls.length,n);
    assert.equal(f.bodies.get('currentTable').children.length,5);assert.equal(f.state().cache,0);
});
for(const action of ['loadTables()','refreshTablesFromCache()','openInvestModal()','calculateAllocation()','openSummaryModal()','copySummaryToClipboard()','printReport()','printModal()','printSummary()']) {
    test('FC-02-A same-tab mismatch detected by '+action,async()=>{
        const f=fixture();await populated(f);const n=f.calls.length;
        f.local.set('token','fixture-B');await f.run(action);assertCleared(f);
        assert.equal(f.calls.length,n);assert.equal(f.prints.length,0);assert.equal(f.clipboard.length,0);
        f.local.set('token','fixture-A');await f.load();assertCleared(f);assert.equal(f.calls.length,n,'old token cannot revive invalidated document');
    });
}
for(const event of ['focus','visibilitychange','beforeprint','pagehide'])test('FC-02-A lifecycle '+event,async()=>{
    const f=fixture();await populated(f);
    if(event!=='pagehide')f.local.set('wa_explicit_logout','1');
    (f.events[event]||f.docEvents[event])();assertCleared(f);
    if(event==='pagehide'){f.events.pageshow({persisted:true});assert.equal(f.reloads,1);}
});
test('FC-02-B cross-tab token/logout/clear storage events invalidate and reload; unrelated event preserves',async()=>{
    for(const key of ['token','wa_explicit_logout',null]) {
        const f=fixture();await populated(f);f.events.storage({key:'unrelated'});assert.equal(f.reloads,0);assert.equal(f.state().cache,1);
        f.events.storage({key});assertCleared(f);assert.equal(f.reloads,1);
    }
});
for(const [label,endpoint,json] of [['comparison','/etf/compare',false],['comparison JSON','/etf/compare',true],['inventory','/etf/activity/inventory-symbols',false],['inventory JSON','/etf/activity/inventory-symbols',true],['categories','/etf/category',true]])test('FC-02-C delayed '+label+' cannot repopulate after session change',async()=>{
    const f=fixture();await f.initialize();
    const hold=f.hold(endpoint,json);
    const attempt=endpoint==='/etf/category'?f.run('populateCategories()'):f.load();
    // Yield enough microtasks for the synthetic request to reach its gate.
    await new Promise(r=>setImmediate(r));
    f.local.set('token','fixture-B');
    hold.resolve();await attempt;
    assertCleared(f);
});
test('FC-02-C delayed cached inventory reply and stale error cannot restore old data',async()=>{
    for(const mode of ['normal','error']) {
        const f=fixture();await populated(f);f.setInventory(mode);
        const hold=f.hold('/etf/activity/inventory-symbols',true);const attempt=f.load();
        await new Promise(r=>setImmediate(r));f.local.set('token','fixture-B');f.events.focus();
        hold.resolve();await attempt;assertCleared(f);
    }
});
test('FC-02-C old category request does not overwrite later category data',async()=>{
    const f=fixture();await f.initialize();
    const hold=f.hold('/etf/compare');const old=f.load();await new Promise(r=>setImmediate(r));
    f.hold('/unmatched');f.el('category').value='Private B';await f.load();
    const before=f.run('loadedCategory');hold.resolve();await old;
    assert.equal(before,'Private B');assert.equal(f.run('loadedCategory'),'Private B');
});
test('FC-02-A server 401 invalidates without retaining prior rows or duplicate network use',async()=>{
    const f=fixture();await populated(f);f.setMode('unauthorized');f.el('category').value='Private B';
    await f.load();assertCleared(f);assert.match(f.alerts.at(-1),/Reopen ETF Compare/);
    const n=f.calls.length;await f.load();assert.equal(f.calls.length,n);
});
test('FC-02-D valid session requests, output, cache coverage, sort, Invest, Prompt, clipboard and print equivalence',async()=>{
    const a=fixture(), b=fixture(baseline);
    for(const f of [a,b]){
        await populated(f);
        f.el('rows').value='25';await f.load();assert.equal(f.state().current,8);
        f.el('rows').value='5';f.run('refreshTablesFromCache()');
        f.el('rows').value='25';f.run('refreshTablesFromCache()');assert.equal(f.count(),2);
        f.el('sortBy').value='YTD';f.el('order').value='asc';f.run('refreshTablesFromCache()');
        await f.load();assert.equal(f.count(),2);
        f.run('openSummaryModal()');f.run('copySummaryToClipboard()');await new Promise(r=>setImmediate(r));f.run('printSummary()');
        f.bodies.get('currentTable').children[0].children[2].children[0].checked=true;
        f.run('openInvestModal()');f.el('investAmount').value='100';f.run('calculateAllocation()');f.run('printModal()');
        if(f===a)f.run('printReport()');else f.window.print();
    }
    function output(f){return {calls:f.calls,rows:[...f.bodies].map(([id,t])=>[id,t.children.map(r=>r.children.map(c=>[c.textContent,...c.classes]))]),state:f.state(),summary:f.el('summaryContent').textContent,cost:f.el('totalCost').textContent,remainder:f.el('remainder').textContent,clipboard:f.clipboard,alerts:f.alerts,prints:f.prints};}
    assert.deepEqual(output(a),output(b));assert.equal(a.prints.length,3);
});
test('FC-02-D partial result refetch, safe quota message and inventory-only request preserved',async()=>{
    const f=fixture();await f.initialize();f.setMode('partial');await f.load();await f.load();
    assert.equal(f.count(),2);assert.equal(f.state().cache,0);
    assert.ok(f.alerts.every(x=>x.includes('incomplete')));
    f.setMode('limit');await f.load();assert.match(f.alerts.at(-1),/Provider request limit/);
    assert.ok(f.calls.every(c=>/\/etf\/(category|compare\?|activity\/inventory-symbols)/.test(c.url)));
    assert.ok(f.calls.every(c=>c.auth==='Bearer fixture-A'));
});
