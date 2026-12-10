const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm');
const src=fs.readFileSync(path.join(__dirname,'../../httpdocs/js/FTPerson.js'),'utf8');
function setup(profile,life){
 const els=new Map();let clears=0,requests=0;const alerts=[];
 const get=id=>{if(!els.has(id)){const s=new Set();els.set(id,{textContent:'',classList:{add:x=>s.add(x),contains:x=>s.has(x)}})}return els.get(id)};
 const c=vm.createContext({URL,URLSearchParams,window:{location:{hostname:'localhost',port:'8080',origin:'http://localhost:8080',search:'?PersonID=235&familyTreeCode=TEST'},addEventListener(){},alert(message){alerts.push(message)},FTPictures:{clearEntry(){clears++}}},document:{getElementById:get,addEventListener(){}},sessionStorage:{getItem(){return ''}},fetch(){requests++;throw Error('Unexpected request')}});
 vm.runInContext(src,c);
 const handler=src.match(/\$\('addPictureBtn'\)\.onclick = \(\) => \{[\s\S]*?\n    \};/);assert.ok(handler);vm.runInContext(handler[0],c);
 vm.runInContext(`currentProfile=${JSON.stringify(profile?{ImageID:1}:null)};currentLifeImages=${JSON.stringify(Array.from({length:life},(_,i)=>({ImageID:i+2})))}`,c);
 get('addPictureStatus').textContent='old form status';
 get('addPictureBtn').onclick();
 return {get,clears,requests,alerts};
}
for(const profile of [false,true])for(let life=0;life<=4;life++)test(`profile=${profile}, life=${life}: actual ADD PICTURE handler`,()=>{
 const x=setup(profile,life),full=Number(profile)+life>=5;
 assert.equal(x.get('addPictureModal').classList.contains('show'),!full);
 assert.equal(x.clears,full?0:1);assert.equal(x.requests,0);
 assert.equal(x.get('addPictureStatus').textContent,full?'old form status':'');
 assert.equal(x.get('pictureStatus').textContent,'');
 assert.deepEqual(x.alerts,full?['A person may have no more than five pictures.']:[]);
});
