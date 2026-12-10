const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'); const path=require('node:path'); const vm=require('node:vm');
const src=fs.readFileSync(path.join(__dirname,'../../httpdocs/js/FTPerson.js'),'utf8');
function setup(){
 const els=new Map(); const get=id=>{if(!els.has(id)){const set=new Set();els.set(id,{innerHTML:'',textContent:'',classList:{add:x=>set.add(x),remove:x=>set.delete(x),contains:x=>set.has(x)}})}return els.get(id)};
 let requests=0;const c=vm.createContext({URL,URLSearchParams,window:{location:{hostname:'localhost',port:'8080',origin:'http://localhost:8080',search:'?PersonID=235&familyTreeCode=TEST'},addEventListener(){}},document:{getElementById:get,addEventListener(){},querySelectorAll(){return []}},sessionStorage:{getItem(){return ''}},fetch(){requests++;throw Error('Unexpected request')}});
 vm.runInContext(src,c);
 // Execute exact installed handler assignment, rather than recreating handler.
 const handler=src.match(/\$\('deletePictureBtn'\)\.onclick\s*=\s*\(\)\s*=>\s*openDeletePictureModal\(\);/);assert.ok(handler);vm.runInContext(handler[0],c);
 const cancel=src.match(/\$\('cancelDeletePicturesBtn'\)\.onclick\s*=\s*\(\)\s*=>\s*\$\('deletePictureModal'\)\.classList\.remove\('show'\);/);assert.ok(cancel);vm.runInContext(cancel[0],c);
 return {get,click:()=>get('deletePictureBtn').onclick(),cancel:()=>get('cancelDeletePicturesBtn').onclick(),set:(profile,life)=>vm.runInContext(`currentProfile=${JSON.stringify(profile)};currentLifeImages=${JSON.stringify(life)}`,c),count:()=>requests};
}
const img=(id,slot=0,caption='Sample')=>({ImageID:id,SortOrder:slot,url:'https://example.invalid/image.jpg',Caption:caption});
test('empty list: actual button reports no pictures and opens no modal',()=>{const x=setup();x.click();assert.equal(x.get('pictureStatus').textContent,'There are no pictures to delete.');assert.equal(x.get('deletePictureModal').classList.contains('show'),false);assert.equal(x.count(),0)});
for(const [name,profile,life] of [['profile only',img(10),[]],['life only',null,[img(11,2)]],['partial',img(10),[img(11,1),img(12,3)]],['full',img(10),[1,2,3,4].map(i=>img(10+i,i))]])test(name+': actual button populates and opens modal',()=>{const x=setup();x.set(profile,life);x.get('deletePictureStatus').textContent='stale';x.click();const html=x.get('deletePictureChoices').innerHTML;assert.equal((html.match(/class="delete-picture-choice"/g)||[]).length,Number(!!profile)+life.length);for(const i of [profile,...life].filter(Boolean))assert.ok(html.includes(`value="${i.ImageID}"`));assert.equal(x.get('deletePictureStatus').textContent,'');assert.ok(x.get('deletePictureModal').classList.contains('show'));x.cancel();assert.ok(!x.get('deletePictureModal').classList.contains('show'));assert.equal(x.count(),0)});
test('unsafe URL and caption handled by existing sanitizers',()=>{const x=setup();x.set({...img(10,0,'<script>alert(1)</script>'),url:'javascript:alert(1)'},[]);x.click();const html=x.get('deletePictureChoices').innerHTML;assert.ok(!html.includes('javascript:'));assert.ok(!html.includes('<script>'));assert.ok(html.includes('&lt;script&gt;'));assert.equal(x.count(),0)});
