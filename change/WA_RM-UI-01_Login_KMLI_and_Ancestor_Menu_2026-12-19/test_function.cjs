// node test_function.cjs ORIGINAL_DIRECTORY DELIVERED_HTTPDOCS
// Execute actual inline JS in fresh VM, not a production server.
const fs=require('node:fs'), path=require('node:path'), vm=require('node:vm'), assert=require('node:assert/strict');
const [orig,final]=process.argv.slice(2);
const read=(dir,name)=>fs.readFileSync(path.join(dir,name),'utf8');
const source=dir=>[...read(dir,'login.html').matchAll(/<script>([\s\S]*?)<\/script>/g)].map(x=>x[1]).join('\n');
const tick=()=>new Promise(resolve=>setImmediate(resolve));
async function run(dir, remember, redirectTo, useBack=false) {
  const html=read(dir,'login.html'), els={}, network=[], trace=[];
  const checkbox=html.match(/<input\b[^>]*id="keepMeLoggedIn"[^>]*>/)[0];
  assert(!/\bchecked\b/.test(checkbox));
  function el(id) {
    return els[id]??=( {value:'',type:id==='password'?'password':'',checked:false,textContent:'',style:{display:id==='verificationForm'?'none':'block'},handlers:{},addEventListener(name,fn){this.handlers[name]=fn},focus(){trace.push('focus:'+id)},reset(){if(id==='loginForm'){el('username').value='';el('password').value='';el('keepMeLoggedIn').checked=false;}else el('verificationCode').value='';}} );
  }
  const location={hostname:'localhost',port:'8080',origin:'http://localhost:8080',href:''};
  const env={document:{getElementById:el,querySelector:el},navigator:{},window:{location},WA:{session:{setAccessToken:t=>trace.push(['token',t])}},triggerConfetti:()=>trace.push('confetti'),alert:s=>trace.push(['alert',s]),setTimeout:(fn,ms)=>{trace.push(['delay',ms]);fn()},console,fetch:async(url,opt)=>{
    network.push({url,method:opt.method,headers:opt.headers,body:JSON.parse(opt.body)});
    const payload=url.endsWith('/login')?{tempToken:'synthetic-temp',userId:123}:{message:'Login successful',token:'synthetic-access',redirectTo};
    return {ok:true,json:async()=>payload};
  }};
  vm.runInNewContext(source(dir),env,{filename:dir+'/login.html'});
  const click=(id,name='click')=>el(id).handlers[name]({preventDefault(){}});
  click('loginForm','submit'); await tick();
  assert.equal(network.length,0); assert.match(el('errorMessage').textContent,/fill in both/);
  click('.display-password'); assert.equal(el('password').type,'text'); click('.display-password'); assert.equal(el('password').type,'password');
  function fill(checked){el('username').value='synthetic-user';el('password').value='synthetic-password';el('keepMeLoggedIn').checked=checked;}
  fill(useBack?true:remember);
  click('loginForm','submit'); await tick();
  assert.equal(el('credentialsForm').style.display,'none');assert.equal(el('verificationForm').style.display,'block');
  if(useBack){
    click('backButton'); assert.equal(el('credentialsForm').style.display,'block');assert.equal(el('verificationForm').style.display,'none');assert.equal(el('keepMeLoggedIn').checked,false);
    assert.equal(el('username').value,'');assert.equal(el('password').value,'');assert.equal(el('verificationCode').value,'');
    fill(remember);click('loginForm','submit');await tick();
  }
  const before=network.length;click('verificationCodeForm','submit');await tick();assert.equal(network.length,before);assert.match(el('verificationError').textContent,/enter the verification code/);
  el('verificationCode').value='123456';click('verificationCodeForm','submit');await tick();
  assert.deepEqual(network.at(-1).body,{tempToken:'synthetic-temp',verificationCode:'123456',keepMeLoggedIn:remember});
  assert.equal(network.at(-1).url,'http://localhost:8080/users/verify-code');
  assert.equal(network.at(-1).method,'POST');
  assert.deepEqual(network[0].body,{username:'synthetic-user',password:'synthetic-password'});
  assert.equal(network[0].url,'http://localhost:8080/users/login');
  assert.equal(location.href,redirectTo||'home.html');
  assert(trace.some(x=>JSON.stringify(x)==='["token","synthetic-access"]'));
  assert(trace.some(x=>JSON.stringify(x)==='["delay",1500]'));
  return JSON.parse(JSON.stringify({network,trace,location}));
}
(async()=>{
  assert.equal(source(orig),source(final));
  for(const [remember,redirectTo,useBack] of [[false,undefined,false],[true,'Weights.html',false],[false,undefined,true]]){
    const a=await run(orig,remember,redirectTo,useBack),b=await run(final,remember,redirectTo,useBack);
    assert.deepEqual(a,b);
    console.log('PASS login original/final behavior parity: remember='+remember+', Back/reset='+useBack+', destination='+b.location.href+'; validation, password toggle, login/verify requests, token and redirect');
  }
  const menu=dir=>read(dir,'FTAncestor.html').match(/<button type="button" onclick="([^"]+)">([^<]+)<\/button>/);
  const a=menu(orig),b=menu(final);
  assert.equal(a[2],'FAMILY TREE');assert.equal(b[2],'MENU');assert.equal(a[1],b[1]);
  for (const m of [a,b]){const window={location:{href:''}};vm.runInNewContext(m[1],{window});assert.equal(window.location.href,'FamilyTree2.html')}
  console.log('PASS original/final ancestor menu actual onclick executes same FamilyTree2.html navigation');
})().catch(e=>{console.error(e);process.exitCode=1});
