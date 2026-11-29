'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { classifyChanges } = require('../scripts/rehearse.cjs');
const plan = require('../sql/plan.json');
let passed = 0;
function test(name, fn) { fn(); passed++; console.log(`PASS ${name}`); }
const digest = buffer => crypto.createHash('sha256').update(buffer).digest('hex');
test('66 source, 74 target, 75 distinct, 65 common', () => {
    const a=Object.keys(plan.sourceTables), b=Object.keys(plan.targetTables);
    assert.equal(a.length,66); assert.equal(b.length,74);
    assert.equal(new Set([...a,...b]).size,75);
    assert.equal(a.filter(n=>b.includes(n)).length,65);
});
test('63 explicit copy mappings; only two excluded shared tables',()=>{
    assert.equal(plan.targetCopy.length,63);
    for(const x of plan.targetCopy) {
        assert.deepEqual(x.columns,plan.sourceTables[x.table]);
        assert(x.columns.every(col=>plan.targetTables[x.table].includes(col)));
    }
    assert.deepEqual(Object.keys(plan.sourceTables).filter(n=>plan.targetTables[n]&&!plan.targetCopy.some(x=>x.table===n)).sort(),['FTPrivacyUnlockT','LoginVerificationT']);
});
test('17 unique synthetic IDs; 10 updates, two inserts, five preserve',()=>{
    const a=plan.subscriptions;
    assert.equal(new Set(a.map(x=>x.id)).size,17);
    assert.equal(a.filter(x=>x.operation==='Update').length,10);
    assert.equal(a.filter(x=>x.operation==='Insert').length,2);
    assert.equal(a.filter(x=>x.operation==='Preserve').length,5);
    assert(a.every(x=>x.alias===`wa_m02_${String(x.id).padStart(3,'0')}`));
    assert(!a.some(x=>[63,64].includes(x.id)));
});
test('approved charter/61 entitlement and dswim/55 trial',()=>{
    const x=plan.subscriptions.find(x=>x.id===61);
    assert.deepEqual([x.plan,x.access,x.start,x.end],[3,'ADMIN_GRANT','2026-11-02','2200-01-01']);
    assert.equal(plan.subscriptions.find(x=>x.id===55).access,'DEVELOPMENT_TRIAL');
});
test('unchanged recovery baseline classified cleanly',()=>{
    assert.deepEqual(classifyChanges({WeightsT:{count:4}},{WeightsT:{count:4}}),{changed:[],unsupported:[]});
});
test('representative weight and session changes allowed in bounded replay',()=>{
    const a={WeightsT:{count:4,sha256:'a'},WebSessionT:{count:0},UserSequenceT:{count:3,sha256:'a'}};
    const b={WeightsT:{count:4,sha256:'b'},WebSessionT:{count:1},UserSequenceT:{count:3,sha256:'b'}};
    assert.deepEqual(classifyChanges(a,b),{changed:['WeightsT','WebSessionT','UserSequenceT'],unsupported:[]});
});
test('subscription and privacy mutations block bounded recovery',()=>{
    const a={UserSubscriptionT:{sha256:'a'},FTPersonPrivacyT:{sha256:'a'}};
    const b={UserSubscriptionT:{sha256:'b'},FTPersonPrivacyT:{sha256:'b'}};
    assert.deepEqual(classifyChanges(a,b).unsupported,Object.keys(a));
});
test('same row count does not hide changed contents',()=>{
    assert.deepEqual(classifyChanges({UsersT:{count:17,sha256:'a'}},{UsersT:{count:17,sha256:'b'}}).unsupported,['UsersT']);
});
test('schema files contain no exported data statements',()=>{
    for(const name of ['source-schema.sql','target-schema.sql']) {
        const s=fs.readFileSync(path.join(__dirname,'../sql',name),'utf8');
        assert(!/^\s*(INSERT|REPLACE|UPDATE|DELETE|DROP|LOAD DATA|USE|CREATE DATABASE)\b/im.test(s));
    }
});
test('embedded verifier hash matches delivered file',()=>{
    const v=fs.readFileSync(path.join(__dirname,'../scripts/verify-firewall.ps1'));
    const l=fs.readFileSync(path.join(__dirname,'../scripts/launch.cjs'),'utf8');
    assert(l.includes(digest(v))); assert(v.toString().includes('-LocalPort 3308'));
});
console.log(`${passed}/${passed} independent static/unit checks PASS (no database or WA startup).`);
