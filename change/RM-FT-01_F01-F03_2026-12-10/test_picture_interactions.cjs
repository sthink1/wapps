'use strict';
// Deterministic event/timer doubles; not a browser or an iPhone emulator.
// Usage: node --test change/.../test_picture_interactions.cjs
const assert = require('node:assert/strict');
const { test } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.resolve(__dirname, '../..');
const shared = fs.readFileSync(path.join(root, 'httpdocs/js/FTPictures.js'), 'utf8');
const controller = fs.readFileSync(path.join(root, 'httpdocs/js/FTPerson.js'), 'utf8');
function fixture() {
    let time = 0, id = 0;
    const timers = new Map(), calls = [], attrs = new Map(), classes = new Set();
    const ctx = vm.createContext({ window: {}, setTimeout(fn, delay) { timers.set(++id,{fn,at:time+delay}); return id; }, clearTimeout(key) { timers.delete(key); } });
    vm.runInContext(shared, ctx);
    const api = ctx.window.FTPictures;
    const image = { alt:'Test photo', isConnected:true, classList:{add(n){classes.add(n);},remove(n){classes.delete(n);}}, setAttribute(n,v){attrs.set(n,v);},removeAttribute(n){attrs.delete(n);},getBoundingClientRect(){return {left:10,top:20,width:80,height:100};} };
    const bind = () => api.bindOptions(image,(...args)=>calls.push(args));
    bind();
    const event = (type, props={}) => {
        const ev = {pointerId:1,pointerType:'touch',isPrimary:true,button:0,clientX:100,clientY:150,prevented:false,stopped:false,preventDefault(){this.prevented=true;},stopPropagation(){this.stopped=true;},...props};
        image['on'+type]?.(ev); return ev;
    };
    const tick = ms => {time+=ms; for(const [k,v] of [...timers]) if(v.at<=time && timers.has(k)){timers.delete(k);v.fn();}};
    return {api,image,bind,event,tick,calls,attrs,classes,timers};
}
test('desktop right-click prevents native menu and opens one WA menu',()=>{const f=fixture();f.event('pointerdown',{pointerType:'mouse',button:2}); const e=f.event('contextmenu');assert(e.prevented&&e.stopped);assert.deepEqual(f.calls,[[f.image,100,150,false]]);});
test('desktop left click opens same menu and does not bubble to outside closer',()=>{const f=fixture();f.event('pointerdown',{pointerType:'mouse'});const e=f.event('click');assert(e.stopped);assert.equal(f.calls.length,1);});
test('short tap opens once on click, not on pointerdown or timer',()=>{const f=fixture();const e=f.event('pointerdown');assert(!e.prevented);f.tick(100);f.event('pointerup');f.tick(1000);assert.equal(f.calls.length,0);f.event('click');assert.equal(f.calls.length,1);});
test('touch hold opens at 550ms independently of native contextmenu',()=>{const f=fixture();f.event('pointerdown');f.tick(549);assert.equal(f.calls.length,0);f.tick(1);assert.equal(f.calls.length,1);assert.deepEqual(f.calls[0],[f.image,100,150,false]);});
test('long hold followed by native contextmenu and delayed click does not reopen',()=>{const f=fixture();f.event('pointerdown');f.tick(550);f.tick(5000);const e=f.event('contextmenu');assert(e.prevented);f.event('pointerup');const c=f.event('click');assert(c.prevented&&c.stopped);assert.equal(f.calls.length,1);});
test('native Android contextmenu before timer cancels timer and suppresses click',()=>{const f=fixture();f.event('pointerdown');f.tick(400);f.event('contextmenu');f.tick(500);f.event('pointerup');f.event('click');assert.equal(f.calls.length,1);});
test('new touch or mouse gesture clears suppression and opens again',()=>{const f=fixture();f.event('pointerdown');f.tick(550);f.event('pointerup');f.event('click');f.event('pointerdown');f.event('pointerup');f.event('click');f.event('pointerdown',{pointerType:'mouse',button:2});f.event('contextmenu');assert.equal(f.calls.length,3);});
test('finger jitter within 10px preserves hold',()=>{const f=fixture();f.event('pointerdown');f.event('pointermove',{clientX:106,clientY:156});f.tick(550);assert.equal(f.calls.length,1);});
test('scroll-like movement cancels hold and suppresses subsequent click',()=>{const f=fixture();f.event('pointerdown');const e=f.event('pointermove',{clientY:180});assert(!e.prevented);f.tick(800);f.event('pointerup');f.event('click');assert.equal(f.calls.length,0);});
test('pointer cancellation cancels hold without blocking pan/pinch',()=>{const f=fixture();f.event('pointerdown');const e=f.event('pointercancel');assert(!e.prevented);f.tick(800);f.event('click');assert.equal(f.calls.length,0);});
test('second non-primary pointer cancels pending hold',()=>{const f=fixture();f.event('pointerdown');f.event('pointerdown',{pointerId:2,isPrimary:false});f.tick(800);f.event('click');assert.equal(f.calls.length,0);});
test('leaving picture cancels pending hold',()=>{const f=fixture();f.event('pointerdown');f.event('pointerleave');f.tick(800);assert.equal(f.calls.length,0);});
test('pen hold opens same menu',()=>{const f=fixture();f.event('pointerdown',{pointerType:'pen'});f.tick(550);assert.equal(f.calls.length,1);});
test('keyboard Enter, Space and context-menu keys open at picture center; repeat ignored',()=>{const f=fixture();for(const key of ['Enter',' ','ContextMenu','F10']){const e=f.event('keydown',{key,shiftKey:key==='F10'});assert(e.prevented&&e.stopped);}f.event('keydown',{key:'Enter',repeat:true});assert.equal(f.calls.length,4);assert(f.calls.every(x=>x[1]===50&&x[2]===70&&x[3]===true));});
test('accessible focus, label and popup semantics applied only while bound',()=>{const f=fixture();assert.equal(f.attrs.get('tabindex'),'0');assert.equal(f.attrs.get('role'),'button');assert.equal(f.attrs.get('aria-haspopup'),'true');assert.match(f.attrs.get('aria-label'),/Test photo/);assert(f.classes.has('ft-picture-interactive'));f.api.unbindOptions(f.image);assert.equal(f.attrs.size,0);assert.equal(f.classes.size,0);assert.equal(f.image.onclick,null);});
test('unbind cancels pending hold; rebinding does not duplicate handlers',()=>{const f=fixture();f.event('pointerdown');f.bind();f.tick(800);assert.equal(f.calls.length,0);f.event('pointerdown');f.tick(550);assert.equal(f.calls.length,1);f.api.unbindOptions(f.image);assert.equal(f.timers.size,0);});
test('detached image cannot open a delayed menu',()=>{const f=fixture();f.event('pointerdown');f.image.isConnected=false;f.tick(800);assert.equal(f.calls.length,0);});
test('actual controller opens menu using captured image and clamps within narrow viewport',()=>{
    const start=controller.indexOf('function showImageContextMenu('), end=controller.indexOf('\nfunction hideImageContextMenu(',start); assert(start>=0&&end>start);
    const menu={style:{},offsetWidth:180,offsetHeight:80,classList:{add(n){assert.equal(n,'show');}}};const make={};let focus=0;
    const ctx=vm.createContext({window:{innerWidth:200,innerHeight:300},safeImageUrl:s=>s,$:id=>({'imageContextMenu':menu,'makeProfileMenuBtn':make,'zoomPictureMenuBtn':{focus(){focus++;}}}[id]),contextImageID:null,contextImageUrl:'',contextImageAlt:'',contextImageElement:null});
    vm.runInContext(controller.slice(start,end),ctx);const img={src:'https://example.invalid/test.jpg',alt:'Synthetic'};
    ctx.showImageContextMenu(img,190,290,42,false,true);assert.equal(menu.style.left,'20px');assert.equal(menu.style.top,'220px');assert.equal(ctx.contextImageID,42);assert.equal(ctx.contextImageUrl,img.src);assert.equal(make.disabled,false);assert.equal(focus,1);
    ctx.showImageContextMenu(img,-10,-20,43,true);assert.equal(menu.style.left,'0px');assert.equal(menu.style.top,'0px');assert.equal(ctx.contextImageID,null);assert.equal(make.disabled,true);
});
