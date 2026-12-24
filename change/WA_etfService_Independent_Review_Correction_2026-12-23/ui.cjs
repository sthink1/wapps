'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const path=require('node:path');
const target=process.env.WA_UI_ROOT||'ui_candidate';
const src=root=>fs.readFileSync(path.join(root,'httpdocs/js/etfService.js'),'utf8');
const tick=()=>new Promise(resolve=>setImmediate(resolve));
const codes=['TIINGO','FINNHUB','MASSIVE'];
function fixture(root=target){
    let active='synthetic-session', confirm=true, fail=null, statusFail=false, hold=null, inactive=null;
    const records=new Map(), calls=[], events={}, ids=new Map(), storage=new Map();
    class El {
        constructor(tag){this.tag=tag;this.children=[];this.dataset={};this.listeners={};this.disabled=false;this.value='';this.textContent='';this.open=false;this.isConnected=true;}
        append(...items){this.children.push(...items);}
        replaceChildren(...items){for(const child of this.children)child.disconnect();this.children=items;}
        disconnect(){this.isConnected=false;this.children.forEach(c=>c.disconnect());}
        addEventListener(n,f){this.listeners[n]=f;}
        setAttribute(n,v){this[n]=v;}
        querySelectorAll(query){const tags=query.split(',').map(x=>x.trim());return this.children.flatMap(x=>[...(tags.includes(x.tag)?[x]:[]),...x.querySelectorAll(query)]);}
        showModal(){assert.equal(this.open,false,'dialog already open');this.open=true;}
        close(){this.open=false;this.onclose?.();this.listeners.close?.();}
        focus(){this.focused=true;}
        fire(n){if(!this.disabled)this.listeners[n]?.({target:this});}
    }
    const el=id=>{if(!ids.has(id))ids.set(id,new El('div'));return ids.get(id);};
    const get=id=>id.startsWith('key-')?el('providers').querySelectorAll('input').find(x=>x.id===id)||null:el(id);
    const fetch=async(url,options)=>{
        calls.push({url,options});
        if(url.endsWith('/status')){
            if(statusFail)throw Error('status fixture');
            return {ok:true,json:async()=>({providers:codes.filter(code=>code!==inactive||records.has(code)).map(code=>({code,name:code,active:code!==inactive,required:code!==inactive,supported:true,state:code===inactive?'INACTIVE':records.has(code)?'VERIFIED':'MISSING'})),requiredCount:3,verifiedCount:records.size})};
        }
        if(hold)await hold;
        if(fail==='network')throw Error('fixture');
        if(fail==='bad-json')return {ok:false,json:async()=>{throw Error('fixture');}};
        if(fail)return {ok:false,json:async()=>({message:fail})};
        const [code,action]=url.split('/').slice(-2), body=JSON.parse(options.body);
        assert.equal(options.headers.Authorization,'Bearer synthetic-session');
        assert.equal(options.cache,'no-store');
        assert.equal(options.credentials,'same-origin');
        if(action==='save')records.set(code,body.apiKey);
        if(action==='remove')records.delete(code);
        return {ok:true,json:async()=>action==='compare'?{matches:body.apiKey===records.get(code)}:{}};
    };
    const window={WA:{session:{restore:async()=>({authenticated:!!active}),getAccessToken:()=>active}},location:{},confirm:()=>confirm,addEventListener:(n,cb)=>events[n]=cb};
    vm.runInNewContext(src(root),{window,document:{getElementById:get,createElement:t=>new El(t)},localStorage:{getItem:k=>storage.get(k)},fetch});
    const section=i=>el('providers').children[i];
    const btn=(i,name)=>section(i).querySelectorAll('button').find(b=>b.textContent===name);
    const input=i=>section(i).querySelectorAll('input')[0];
    const enter=(i,key)=>{input(i).value=key;input(i).fire('input');};
    const act=async(i,name,key)=>{if(key!==undefined)enter(i,key);btn(i,name).fire('click');await tick();};
    const result=(expected,code)=>{assert.equal(el('serviceResultDialog').open,true);assert.equal(el('serviceResultTitle').textContent,code);assert.match(el('serviceMessage').textContent,expected);el('serviceResultDialog').close();assert.equal(el('serviceMessage').textContent,'');};
    return {el,section,btn,input,enter,act,result,records,calls,events,storage,window,setInactive:v=>inactive=v,setFail:v=>fail=v,setStatusFail:v=>statusFail=v,setConfirm:v=>confirm=v,setHold:v=>hold=v,setActive:v=>active=v};
}
test('three instruction buttons, correct placement, compact class, dialogs and focus; no provider footer',async()=>{
    const f=fixture();await tick();
    for(const [i,code] of codes.entries()){
        const setup=f.btn(i,'Setup Account Instructions');
        assert.equal(f.section(i).children[1].children[0],setup);
        assert.equal(setup.className,'setup-instructions');
        assert.equal(setup['aria-haspopup'],'dialog');
        assert.equal(f.btn(i,'Set Up Service'),undefined);
        setup.fire('click');const dialog=f.el(code.toLowerCase()+'Dialog');
        assert.equal(dialog.open,true);dialog.close();assert.equal(setup.focused,true);
        assert.equal(f.input(i).type,'password');assert.equal(f.btn(i,'Verify & Save').disabled,true);
        assert.ok(!f.section(i).querySelectorAll('p').some(p=>p.textContent.startsWith('Data provider:')));
    }
    assert.equal(f.calls.length,1);
});
test('all three saved-key workflows, centered result dialog invocation, no persistent fixture keys',async()=>{
    const f=fixture();await tick();
    for(const [i,code] of codes.entries()){
        const key='synthetic-'+code;
        await f.act(i,'Verify & Save',key);f.result(/securely saved/,code);
        assert.equal(f.input(i).value,'');assert.equal(f.input(i).focused,true);
        for(const name of ['Verify & Replace','Compare API Key','Test Connection','Remove Key','Setup Account Instructions'])assert.ok(f.btn(i,name),name);
        await f.act(i,'Compare API Key',key);f.result(/matches the key/,code);
        await f.act(i,'Compare API Key','different');f.result(/does not match/,code);
        await f.act(i,'Test Connection');f.result(/connection successful/,code);
        await f.act(i,'Verify & Replace',key+'-new');f.result(/securely saved/,code);
        assert.equal(f.records.get(code),key+'-new');
    }
    assert.match(f.el('readiness').textContent,/3 of 3/);
    f.setConfirm(false);const n=f.calls.length;await f.act(2,'Remove Key');assert.equal(f.calls.length,n);
    f.setConfirm(true);await f.act(2,'Remove Key');f.result(/removed/,'MASSIVE');
    assert.match(f.el('readiness').textContent,/2 of 3/);assert.equal(f.storage.size,0);
});
test('provider rejection, quota, network, malformed response, status refresh failure',async()=>{
    const f=fixture();await tick();
    await f.act(0,'Verify & Save','synthetic-valid');f.result(/saved/,'TIINGO');
    for(const [failure,expected] of [['Token rejected.',/Token rejected/],['Provider request limit reached.',/limit reached/],['network',/outcome unavailable/],['bad-json',/outcome unavailable/]]){
        f.setFail(failure);await f.act(0,'Verify & Replace','synthetic-invalid');f.result(expected,'TIINGO');
        assert.equal(f.records.get('TIINGO'),'synthetic-valid');
        assert.equal(f.input(0).value,'');
    }
    f.setFail(null);f.setStatusFail(true);
    await f.act(0,'Test Connection');f.result(/successful.*status unavailable.*Reload/,'TIINGO');
    assert.equal(f.el('etfMenu').focused,true);
});
test('invalid inputs and duplicate requests blocked; reset closes dialogs and suppresses stale results',async()=>{
    const f=fixture();await tick();
    f.enter(0,'white space');assert.equal(f.btn(0,'Verify & Save').disabled,true);
    f.enter(0,'x'.repeat(513));assert.equal(f.btn(0,'Verify & Save').disabled,true);
    f.btn(1,'Setup Account Instructions').fire('click');f.events.pagehide();assert.equal(f.el('finnhubDialog').open,false);
    f.events.pageshow({persisted:true});await tick();
    let release;f.setHold(new Promise(r=>release=r));
    const save=f.btn(0,'Verify & Save');f.enter(0,'synthetic-valid');save.fire('click');save.fire('click');
    assert.equal(f.calls.filter(c=>c.options.method==='POST').length,1);
    assert.ok(f.section(0).querySelectorAll('button').every(b=>b.disabled));
    f.setActive(null);f.events.storage({key:'token'});await tick();release();await tick();
    assert.equal(f.el('serviceResultDialog').open,false);assert.equal(f.el('serviceMessage').textContent,'');assert.equal(f.el('providers').children.length,0);
});
test('result dismissed on pagehide; menu navigation retained',async()=>{
    const f=fixture();await tick();await f.act(1,'Verify & Save','synthetic-valid');
    assert.equal(f.el('serviceResultDialog').open,true);f.events.pagehide();
    assert.equal(f.el('serviceResultDialog').open,false);assert.equal(f.el('serviceMessage').textContent,'');
    f.events.pageshow({persisted:true});await tick();f.el('etfMenu').fire('click');assert.equal(f.window.location.href,'etf.html');
});
test('original and final exact request equivalence across all five credential actions',async()=>{
    async function run(root){
        const f=fixture(root);await tick();
        for(const [name,key] of [['Verify & Save','synthetic-one'],['Compare API Key','synthetic-one'],['Test Connection'],['Verify & Replace','synthetic-two'],['Remove Key']]){
            await f.act(0,name,key);
            if(f.el('serviceResultDialog').open)f.el('serviceResultDialog').close();
        }
        return JSON.stringify(f.calls);
    }
    assert.equal(await run(target),await run('ui_original'));
});

test('inactive provider UI has remove only, no token field; confirmed removal disappears',async()=>{
 const f=fixture();await tick();await f.act(0,'Verify & Save','synthetic');f.result(/saved/,'TIINGO');
 f.setInactive('TIINGO');f.events.pagehide();f.events.pageshow({persisted:true});await tick();
 assert.equal(f.input(0),undefined);assert.equal(f.btn(0,'Verify & Replace'),undefined);assert.equal(f.btn(0,'Setup Account Instructions'),undefined);
 await f.act(0,'Remove Key');f.result(/removed/,'TIINGO');assert.equal(f.records.has('TIINGO'),false);assert.equal(f.section(0).children[0].children[0].textContent,'FINNHUB');
});
