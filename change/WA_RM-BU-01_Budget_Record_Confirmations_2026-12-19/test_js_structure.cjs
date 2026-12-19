// node --expose-internals test_js_structure.cjs ORIGINAL_DIR SEMANTIC_DIR FINAL_DIR
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const acorn=require('internal/deps/acorn/acorn/dist/acorn');
const [orig,mid,final]=process.argv.slice(2),manifest=require('./source_manifest.json');
const norm=n=>JSON.stringify(n,(k,v)=>['start','end','loc','range'].includes(k)?undefined:v);
function parse(d,n){const s=fs.readFileSync(path.join(d,n),'utf8').replace(/\r\n/g,'\n').match(/<script>([\s\S]*?)<\/script>/)[1];const comments=[];return {ast:acorn.parse(s,{ecmaVersion:'latest',onComment:comments}),comments:comments.map(c=>[c.type,c.value]),s}}
function fn(ast,n){return ast.body.find(x=>x.type==='FunctionDeclaration'&&x.id.name===n)}
function event(ast,id,event){return ast.body.find(x=>x.type==='ExpressionStatement'&&x.expression.type==='CallExpression'&&x.expression.callee.type==='MemberExpression'&&x.expression.callee.property.name==='addEventListener'&&x.expression.arguments[0]?.value===event&&norm(x.expression.callee.object).includes('"'+id+'"'))}
const eq=(a,b)=>assert.equal(norm(a),norm(b));
for(const {name,description_reload:desc} of manifest){
 const a=parse(orig,name),b=parse(mid,name),c=parse(final,name);
 eq(b.ast,c.ast);eq(b.comments,c.comments);
 const changed=['showMessage','loadRecords','finishRecordChange',...(desc?['loadDescriptions','resetForm']:[])];
 const isChanged=x=>x.type==='FunctionDeclaration'&&changed.includes(x.id.name);
 const events=[['entryForm','submit'],['deleteBtn','click']].map(([id,e])=>[event(a.ast,id,e),event(b.ast,id,e)]);
 assert(events.every(x=>x.every(Boolean)));
 eq(a.ast.body.filter(x=>!isChanged(x)&&!events.some(z=>z[0]===x)),b.ast.body.filter(x=>!isChanged(x)&&!events.some(z=>z[1]===x)));
 for(const n of ['loadRecords',...(desc?['loadDescriptions']:[])]){
   const f=fn(a.ast,n),g=fn(b.ast,n);
   eq(f.params,g.params.slice(0,-1));assert.equal(g.params.at(-1).left.name,'reportError');
   const x=structuredClone(f.body.body[0]),y=structuredClone(g.body.body[0]);
   // Reverse inserted return values and error-report gate only.
   assert.equal(y.block.body.pop().argument.value,true);
   if(n==='loadRecords'){const ret=y.block.body.find(x=>x.type==='IfStatement').consequent.body.find(x=>x.type==='ReturnStatement');assert.equal(ret.argument.value,true);ret.argument=null}
   const gate=y.handler.body.body[0];assert.equal(gate.test.name,'reportError');assert.equal(y.handler.body.body[1].argument.value,false);
   y.handler.body.body=[gate.consequent];eq(x,y);
 }
 if(desc){
   const f=fn(a.ast,'resetForm'),g=fn(b.ast,'resetForm');
   eq(f.body.body.slice(0,-2),g.body.body.slice(0,-2));
   assert(norm(g.body.body.at(-2)).includes('"clearMessage"'));
   assert.equal(g.body.body.at(-1).argument.callee.name,'loadDescriptions');
   assert.equal(g.body.body.at(-1).argument.arguments[0].value,'');
 }
 for(const [x,y] of events){
   const f=x.expression.arguments[1],g=y.expression.arguments[1];
   const tx=f.body.body.find(z=>z.type==='TryStatement'),ty=g.body.body.find(z=>z.type==='TryStatement');
   eq(f.body.body.filter(z=>z!==tx),g.body.body.filter(z=>z!==ty));eq(tx.handler,ty.handler);
   const p=tx.block.body.findIndex(z=>z.type==='VariableDeclaration'&&z.declarations.some(d=>d.init?.type==='AwaitExpression'));
   assert(p>=0);const req=tx.block.body[p],last=req.declarations.at(-1);
   const leading=[...tx.block.body.slice(0,p),...(req.declarations.length>1?[{...req,declarations:req.declarations.slice(0,-1)}]:[])];
   eq(leading,ty.block.body.slice(0,-2));
   eq(last.init,ty.block.body.at(-2).expression);
   assert.equal(ty.block.body.at(-1).expression.argument.callee.name,'finishRecordChange');
 }
 const helper=fn(b.ast,'finishRecordChange'),show=fn(b.ast,'showMessage');
 assert(helper&&show&&b.s.slice(helper.start,helper.end).includes('Unable to refresh'));
 assert(b.s.slice(show.start,show.end).includes('scrollIntoView'));
 // Original comments preserved; one approved new explanatory comment.
 assert.deepEqual(b.comments.filter(x=>!x[1].includes('A completed mutation must not be reported as failed')),a.comments);
 console.log('PASS '+name+' complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity');
}
