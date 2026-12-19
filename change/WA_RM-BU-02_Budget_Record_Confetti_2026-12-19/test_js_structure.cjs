// Run node --expose-internals test_js_structure.cjs ORIGINAL_DIR PACKAGE_DIR
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict'),acorn=require('internal/deps/acorn/acorn/dist/acorn');
const [orig,pkg]=process.argv.slice(2);const manifest=JSON.parse(fs.readFileSync(path.join(pkg,'change/source_manifest.json')));
const parse=s=>acorn.parse(s,{ecmaVersion:'latest'});
const strip=x=>JSON.parse(JSON.stringify(x,(k,v)=>['start','end','loc','raw'].includes(k)?undefined:v));
const eq=(a,b)=>assert.deepEqual(strip(a),strip(b));
function walk(node,visit){if(!node||typeof node!=='object')return;if(Array.isArray(node)){for(const x of node)walk(x,visit);return;}visit(node);for(const v of Object.values(node))walk(v,visit)}
const newStatements=parse(`let celebration;
if (celebrateCreation && typeof triggerConfetti === 'function' && typeof confetti === 'function') {
 try { triggerConfetti(); celebration = new Promise(resolve => setTimeout(resolve, 1500)); }
 catch (error) { console.warn('Unable to display creation confetti:', error); }
}`).body;
// await is permitted inside an async function.
const waitNode=parse('async function f(){if (celebration) await celebration;}').body[0].body.body[0];
const expectedParam=parse('function f(celebrateCreation = false){}').body[0].params[0];
for(const m of manifest){
 const name=path.basename(m.file);const source=f=>fs.readFileSync(f,'utf8').match(/<script>([\s\S]*?)<\/script>/)[1];
 const a=source(path.join(orig,name)),b=source(path.join(pkg,m.file));const x=parse(a),y=parse(b);
 const f=y.body.find(n=>n.type==='FunctionDeclaration'&&n.id.name==='finishRecordChange');assert(f);eq(f.params.pop(),expectedParam);
 eq(f.body.body.splice(0,2),newStatements);
 let waits=0;walk(f.body,n=>{if(n.type==='BlockStatement'){for(let i=n.body.length-1;i>=0;i--){const t=n.body[i];if(t.type==='IfStatement'&&t.test.name==='celebration'){eq(t,waitNode);assert.equal(n.body[i+1].expression.callee.name,'showMessage');n.body.splice(i,1);waits++}}}});
 assert.equal(waits,2);
 let calls=0;walk(y,n=>{if(n.type==='CallExpression'&&n.callee.name==='finishRecordChange'&&n.arguments.length===2){eq(n.arguments.pop(),parse("method === 'POST'").body[0].expression);assert.equal(n.arguments[0].type,'ConditionalExpression');calls++}});
 assert.equal(calls,1);eq(x,y);
 const comments=s=>{const c=[];acorn.parse(s,{ecmaVersion:'latest',onComment:(_,t)=>c.push(t)});return c};
 const after=comments(b);const idx=after.indexOf(' Celebrate only a confirmed creation; animation failure must not interrupt the saved result.');assert(idx>=0);after.splice(idx,1);assert.deepEqual(comments(a),after);
 console.log('PASS '+name+' complete inline JavaScript AST/comments after removing exactly approved nodes; '+x.body.filter(n=>n.type==='FunctionDeclaration').length+' top-level functions; all other handlers, variables, validation, endpoints and branches identical');
}
