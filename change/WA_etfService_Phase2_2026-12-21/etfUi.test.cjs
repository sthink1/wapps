'use strict';
const test=require('node:test'),assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm'),path=require('node:path');
const root=path.resolve(process.env.WA_TEST_CANDIDATE||'candidate');
const src=rel=>fs.readFileSync(path.join(root,rel),'utf8');
class El {
    constructor(tag='div'){this.tag=tag;this.children=[];this.dataset={};this.listeners={};this.value='';this.disabled=false;this.textContent='';this.open=false;this.classList={add:()=>{this.show=true},remove:()=>{this.show=false}};}
    append(...kids){this.children.push(...kids)}
    replaceChildren(...kids){this.children=kids}
    addEventListener(name,cb){this.listeners[name]=cb}
    querySelectorAll(query){const tags=query.split(',').map(x=>x.trim());return this.children.flatMap(x=>[...(tags.includes(x.tag)?[x]:[]),...x.querySelectorAll(query)])}
    querySelector(query){return this.querySelectorAll(query)[0]}
    showModal(){this.open=true}
    focus(){}
    fire(n){return this.listeners[n]?.({target:this})}
}
const tick=()=>new Promise(r=>setImmediate(r));
test('actual ETF Services browser script with DOM fixture, dynamic cards, all actions and no key returning to UI',async()=>{
    const ids=new Map(),events={},store=new Map([['token','wa-fixture']]);
    const el=id=>{if(!ids.has(id))ids.set(id,new El());return ids.get(id)};
    const records=new Map(),calls=[];
    const codes=['TIINGO','FINNHUB','MASSIVE'];
    const fetch=async(url,options)=>{
        calls.push([url,options]);
        if(url.endsWith('/status'))return {ok:true,json:async()=>({providers:codes.map(code=>({code,name:code,required:true,supported:true,state:records.has(code)?'VERIFIED':'MISSING'})),requiredCount:codes.length,verifiedCount:records.size,ready:records.size===codes.length})};
        const [code,action]=url.split('/').slice(-2),body=JSON.parse(options.body);
        assert.equal(options.headers.Authorization,'Bearer wa-fixture');
        if(action==='save')records.set(code,body.apiKey);
        else if(action==='remove')records.delete(code);
        return {ok:true,json:async()=>action==='compare'?{matches:records.get(code)===body.apiKey}:{verified:true,removed:true}};
    };
    const window={WA:{session:{restore:async()=>({authenticated:true}),getAccessToken:()=>store.get('token')}},addEventListener:(n,cb)=>events[n]=cb,location:{},confirm:()=>true};
    const context={window,document:{getElementById:el,createElement:t=>new El(t)},localStorage:{getItem:k=>store.get(k)},fetch};
    vm.runInNewContext(src('httpdocs/js/etfService.js'),context);
    await tick();
    const providers=el('providers');
    assert.equal(providers.children.length,3);
    for(let i=0;i<3;i++){
        const section=()=>providers.children[i];
        const btn=name=>section().querySelectorAll('button').find(b=>b.textContent===name);
        btn('Set Up Service').fire('click');
        assert.ok(el(codes[i].toLowerCase()+'Dialog').open);
        let input=section().querySelector('input');assert.equal(input.type,'password');
        input.value='fake-'+codes[i];input.fire('input');assert.equal(btn('Verify & Save').disabled,false);btn('Verify & Save').fire('click');await tick();
        assert.equal(section().querySelector('input').value,'');
        input=section().querySelector('input');input.value='fake-'+codes[i];input.fire('input');btn('Compare API Key').fire('click');await tick();
        assert.match(el('serviceMessage').textContent,/matches the key/);
        btn('Test Connection').fire('click');await tick();
        assert.match(el('serviceMessage').textContent,/successful/);
    }
    assert.match(el('readiness').textContent,/3 of 3/);
    let input=providers.children[0].querySelector('input');input.value='other';input.fire('input');
    providers.children[0].querySelectorAll('button').find(b=>b.textContent==='Compare API Key').fire('click');await tick();
    assert.match(el('serviceMessage').textContent,/does not match/);
    providers.children[0].querySelectorAll('button').find(b=>b.textContent==='Remove Key').fire('click');await tick();
    assert.match(el('readiness').textContent,/2 of 3/);
    assert.equal(store.size,1);
    events.pagehide();
    assert.equal(providers.children.length,0);
});
test('actual menu script: all three destinations guarded, fail closed, direct navigation when ready',async()=>{
    let ready=false,fail=false;
    const dialog=new El(),message=new El();
    const window={WA:{session:{restore:async()=>({authenticated:true}),getAccessToken:()=> 'wa-fixture'},api:{json:async()=>{if(fail)throw Error('fixture');return {ready}}}},location:{}};
    const context={window,document:{getElementById:id=>id==='etfRequiredDialog'?dialog:message},localStorage:{getItem:()=>null}};
    vm.runInNewContext(src('httpdocs/js/etfAccess.js'),context);
    const menu=src('httpdocs/etf.html').match(/<script>\s*([\s\S]*?)<\/script>/)[1];
    vm.runInNewContext(menu,context);
    for(const [fn,dest] of [['goCompare','etfCompare.html'],['goInventory','etfActivity.html?section=inventory'],['goETFTest','etfAPItest.html']]){
        ready=false;context[fn]();await tick();assert.ok(dialog.open);assert.match(message.textContent,/Requires outside data/);
        ready=true;context[fn]();await tick();assert.equal(window.location.href,dest);
    }
    fail=true;window.location.href='etf.html';context.goCompare();await tick();assert.equal(window.location.href,'etf.html');
    assert.match(message.textContent,/unavailable/);
});
test('actual Home ETF handler and Family Tree dispatch source: both readiness paths and stale session',async()=>{
    const source=src('httpdocs/home.html');
    const body=source.slice(source.indexOf('        async function openEtfInvesting()'),source.indexOf('        function closeFamilyTreeStartModal()'));
    let ready=false,fail=false,current=true,denied=false;
    const modal=new El();modal.append(new El('button'));
    const window={location:{},WAEtfAccess:{status:async()=>{if(fail)throw Error();return {ready}}}};
    const ctx={window,localStorage:{getItem:()=> 'fixture'},document:{getElementById:()=>modal},isCurrentHomeToken:()=>current,showAccessDeniedModal:()=>{denied=true}};
    vm.runInNewContext(body,ctx);
    await ctx.openEtfInvesting();assert.equal(modal.show,true);
    ready=true;await ctx.openEtfInvesting();assert.equal(window.location.href,'etf.html');
    current=false;window.location.href='home.html';await ctx.openEtfInvesting();assert.equal(window.location.href,'home.html');
    current=true;fail=true;await ctx.openEtfInvesting();assert.ok(denied);
    assert.match(source,/this.dataset.appKey === 'family_tree'\) \{\s*showFamilyTreeStartModal\(\);/);
    assert.match(source,/onclick="window.location.href='etfService.html'"/);
    assert.match(source,/onclick="window.location.href='etf.html'"/);
});
