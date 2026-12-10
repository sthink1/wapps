const BASE_URL=window.location.hostname==='localhost'&&window.location.port!=='8080'?'http://localhost:8080':window.location.origin;

function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>"']/g, ch => ({
        '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
    })[ch]);
}

function safeImageUrl(value) {
    if (!value) return '';
    try {
        const url = new URL(String(value), window.location.origin);
        return ['http:', 'https:', 'blob:'].includes(url.protocol) ? url.href : '';
    } catch {
        return '';
    }
}
const $=id=>document.getElementById(id),token=()=>localStorage.getItem('token'),ah=(j=true)=>{const h={Authorization:`Bearer ${token()}`};if(j)h['Content-Type']='application/json';return h};
let personID=null,code=sessionStorage.getItem('familyTreeCode')||'',activeRel='',saved=false,mainDifferent=new Set(),relatedDifferent=new Set(),currentPartners=[];
const nv=v=>String(v||'').trim()||null;const nameOf=p=>[p.LastName?p.LastName+',':'',p.FirstName,p.MiddleName,p.SuffixName].filter(Boolean).join(' ');const shortNames=a=>(a||[]).map(nameOf).filter(Boolean).join('; ')||'None';
function pData(prefix=''){return{FirstName:nv($(prefix+'FirstName').value),MiddleName:nv($(prefix+'MiddleName').value),LastName:nv($(prefix+'LastName').value),SuffixName:nv($(prefix+'SuffixName').value),NickName:nv($(prefix+'NickName').value),MaidenName:nv($(prefix+'MaidenName').value),Gender:nv($(prefix+'Gender').value),BirthDate:nv($(prefix+'BirthDate').value),BirthPlace:nv($(prefix+'BirthPlace').value),CurrentCity:nv($(prefix+'CurrentCity').value),CurrentState:nv($(prefix+'CurrentState').value)}}
function mainData(){const p=pData('');return{...p,Died:$('Died').checked?1:0,DeathDate:$('Died').checked?nv($('DeathDate').value):null,familyTreeCode:code||null}}
function duplicateQuery(p){const qs=new URLSearchParams();['FirstName','MiddleName','LastName','BirthDate','BirthPlace','MaidenName','Gender','DeathDate'].forEach(k=>{if(p[k])qs.set(k,p[k])});if(p.Died)qs.set('Died','1');return qs}
function oneTreeRedirect(existingID,related){const q=new URLSearchParams({sourceFamilyTreeCode:code,targetPersonID:String(existingID),returnTo:related?'related':'person'});if(related&&personID){q.set('focalPersonID',String(personID));q.set('relationshipKind',activeRel)}location.href=`FTOneTreeMerge.html?${q.toString()}`}
function renderDuplicates(rows,body,wrap,status,differentSet,related=false){wrap.classList.toggle('hidden',!rows.length);body.innerHTML=rows.map(x=>{const profileUrl=safeImageUrl(x.ProfileImageUrl);return `<tr data-dup-id="${escapeHtml(x.PersonID)}"><td><img class="dup-photo" src="${escapeHtml(profileUrl||'images/person-placeholder.svg')}" alt=""></td><td><button type="button" class="view-existing" data-id="${escapeHtml(x.PersonID)}">${escapeHtml(x.PersonID)}</button></td><td>${escapeHtml(nameOf(x))}</td><td>${escapeHtml(x.BirthDate||'')}</td><td>${escapeHtml(x.BirthPlace||'')}</td><td>${escapeHtml(shortNames(x.parents))}</td><td>${escapeHtml(shortNames(x.partners))}</td><td>${escapeHtml(shortNames(x.children))}</td><td>${escapeHtml(x.FamilyTreeCode||x.OldestFamilyTreeCode||'')}</td><td>${escapeHtml((x.MatchReasons||[]).join(', '))}</td><td><button type="button" class="use-existing" data-id="${escapeHtml(x.PersonID)}">USE THIS PERSON</button> <button type="button" class="different-person" data-id="${escapeHtml(x.PersonID)}">${differentSet.has(Number(x.PersonID))?'MARKED DIFFERENT':'THIS IS A DIFFERENT PERSON'}</button></td></tr>`}).join('');status.textContent=rows.length?`${rows.length} possible duplicate(s) found. Review each possible match before creating a new Person.`:'No possible duplicates found.';body.querySelectorAll('.view-existing').forEach(b=>b.onclick=()=>window.open(`FTPersonDuplicate.html?PersonID=${encodeURIComponent(b.dataset.id)}`,'_blank'));body.querySelectorAll('.use-existing').forEach(b=>b.onclick=()=>useExisting(Number(b.dataset.id),related).catch(e=>status.textContent=e.message));body.querySelectorAll('.different-person').forEach(b=>b.onclick=()=>{const id=Number(b.dataset.id);differentSet.add(id);b.textContent='MARKED DIFFERENT';b.disabled=true;status.textContent='Marked as a different person. Press SAVE again after reviewing all possible duplicates.'})}
async function duplicates(p,body,wrap,status,differentSet,related=false){if(!p.FirstName&&!p.LastName&&!p.BirthDate){status.textContent='Enter a name or birth date first.';return[]}const r=await fetch(`${BASE_URL}/familytree/persons/duplicates?${duplicateQuery(p)}`,{headers:ah(false)}),d=await r.json();if(!r.ok)throw new Error(d.message||'Duplicate search failed');const rows=d.matches||[];renderDuplicates(rows,body,wrap,status,differentSet,related);return rows}
async function useExisting(existingID,related){const body={personID:existingID,familyTreeCode:code||null};if(related){body.focalPersonID=personID;body.relationshipKind=activeRel}const r=await fetch(`${BASE_URL}/familytree/use-existing-person`,{method:'POST',headers:ah(),body:JSON.stringify(body)}),d=await r.json();if(r.status===409&&d.code==='ONE_TREE_REVIEW_REQUIRED')return oneTreeRedirect(existingID,related);if(!r.ok)throw new Error(d.message||'Unable to use existing person');code=d.FamilyTreeCode;sessionStorage.setItem('familyTreeCode',code);$('familyTreeCodeDisplay').textContent=code;if(related){$('relatedModal').classList.remove('show');await loadRel();$('statusMessage').textContent=`Existing person added. Current FamilyTreeCode updated to ${code}.`;await askPartnerParent(d.PersonID||existingID);await loadRel()}else{location.href=`FTPerson.html?PersonID=${existingID}&familyTreeCode=${encodeURIComponent(code)}`}}
async function loadRel(){const r=await fetch(`${BASE_URL}/familytree/persons/${personID}/relationships?familyTreeCode=${encodeURIComponent(code)}`,{headers:ah(false)}),d=await r.json();if(!r.ok)throw new Error(d.message||'Unable to load relationships');currentPartners=d.partners||[];$('motherList').textContent=(d.mother||[]).map(nameOf).join('; ')||'None entered';$('fatherList').textContent=(d.father||[]).map(nameOf).join('; ')||'None entered';$('siblingList').textContent=(d.siblings||[]).map(nameOf).join('; ')||'None entered';$('partnerList').textContent=currentPartners.map(nameOf).join('; ')||'None entered';$('childList').textContent=(d.children||[]).map(nameOf).join('; ')||'None entered'}
function clearRelated(){['FirstName','MiddleName','LastName','SuffixName','NickName','MaidenName','BirthDate','BirthPlace','CurrentCity','CurrentState','DeathDate'].forEach(k=>$('r'+k).value='');$('rGender').value='';$('rDied').checked=false;$('rDeathDate').disabled=true;$('rDupWrap').classList.add('hidden');$('rDupBody').innerHTML='';$('rStatus').textContent='';relatedDifferent=new Set()}
function relatedData(){const p=pData('r');return{...p,Died:$('rDied').checked?1:0,DeathDate:$('rDied').checked?nv($('rDeathDate').value):null}}
async function askPartnerParent(childID){if(activeRel!=='child'||!currentPartners.length||!childID)return;let partner=null;if(currentPartners.length===1){if(confirm(`Is ${nameOf(currentPartners[0])} also a biological parent of this child?`))partner=currentPartners[0]}else{const choices=currentPartners.map((p,i)=>`${i+1}. ${nameOf(p)}`).join('\n');const answer=prompt(`Which existing Partner, if any, is also a biological parent of this child?\nEnter the number, or 0 for none:\n${choices}`,'0');const n=Number(answer);if(n>=1&&n<=currentPartners.length)partner=currentPartners[n-1]}if(!partner)return;const r=await fetch(`${BASE_URL}/familytree/children/${childID}/partner-parent`,{method:'POST',headers:ah(),body:JSON.stringify({familyTreeCode:code,focalPersonID:personID,partnerPersonID:partner.PersonID})}),d=await r.json();if(!r.ok)throw new Error(d.message||'Unable to add Partner as biological parent');$('statusMessage').textContent=d.message||'Partner added as biological parent of child.'}
async function loadContacts(){if(!personID)return;const r=await fetch(`${BASE_URL}/familytree/persons/${personID}/contacts?familyTreeCode=${encodeURIComponent(code)}`,{headers:ah(false)}),d=await r.json();if(!r.ok)throw new Error(d.message||'Unable to load contacts');const rows=d.contacts||[];$('contactList').innerHTML=rows.length?rows.map(c=>`<div>${escapeHtml(c.ContactType||'')}${c.ContactValue?' — '+escapeHtml(c.ContactValue):''}</div>`).join(''):'None entered'}
async function saveContact(){const body={familyTreeCode:code,ContactType:nv($('ContactType').value),ContactValue:nv($('ContactValue').value),ContactNote:nv($('ContactNote').value),IsPrimary:$('ContactPrimary').checked?1:0};if(!body.ContactType||!body.ContactValue){$('contactModalStatus').textContent='Contact Type and Contact Value are required.';return}const r=await fetch(`${BASE_URL}/familytree/persons/${personID}/contacts`,{method:'POST',headers:ah(),body:JSON.stringify(body)}),d=await r.json();if(!r.ok)throw new Error(d.message||'Contact save failed');$('contactModal').classList.remove('show');$('contactStatus').textContent='Contact saved.';await loadContacts()}
async function loadEvents(){if(!personID)return;const r=await fetch(`${BASE_URL}/familytree/persons/${personID}/events?familyTreeCode=${encodeURIComponent(code)}`,{headers:ah(false)}),d=await r.json();if(!r.ok)throw new Error(d.message||'Unable to load events');const rows=d.events||[];$('eventList').innerHTML=rows.length?rows.map(e=>`<div>${escapeHtml(e.EventType||'Other')}${e.EventDate?' — '+escapeHtml(String(e.EventDate).slice(0,10)):''}${e.EventPlace?' — '+escapeHtml(e.EventPlace):''}${e.EventDescription?' — '+escapeHtml(e.EventDescription):''}</div>`).join(''):'None'}
async function saveRelated(){const p=relatedData();if(!p.FirstName&&!p.LastName)return $('rStatus').textContent='Enter First Name or Last Name.';const r=await fetch(`${BASE_URL}/familytree/related-person`,{method:'POST',headers:ah(),body:JSON.stringify({...p,familyTreeCode:code,focalPersonID:personID,relationshipKind:activeRel,confirmedDifferentPersonIDs:[...relatedDifferent]})}),d=await r.json();if(r.status===409&&d.code==='DUPLICATE_REVIEW_REQUIRED'){renderDuplicates(d.matches||[],$('rDupBody'),$('rDupWrap'),$('rStatus'),relatedDifferent,true);return}if(!r.ok)throw new Error(d.message||'Unable to save relative');$('relatedModal').classList.remove('show');await loadRel();$('statusMessage').textContent=`${activeRel} saved.`;await askPartnerParent(d.PersonID);await loadRel()}
document.addEventListener('DOMContentLoaded',()=>{if(!token()){location.href='login.html';return}$('backBtn').onclick=()=>history.length>1?history.back():location.href='FamilyTree2.html';$('familyTreeCodeDisplay').textContent=code||'New code will be assigned when saved';$('Died').onchange=()=>{$('DeathDate').disabled=!$('Died').checked};$('rDied').onchange=()=>{$('rDeathDate').disabled=!$('rDied').checked;if(!$('rDied').checked)$('rDeathDate').value=''};$('checkDuplicatesBtn').onclick=()=>duplicates(mainData(),$('duplicateBody'),$('duplicateSection'),$('statusMessage'),mainDifferent,false).catch(e=>$('statusMessage').textContent=e.message);$('clearBtn').onclick=()=>{if(saved)return;$('personForm').reset();$('duplicateSection').classList.add('hidden');mainDifferent=new Set()};
$('personForm').onsubmit=async e=>{e.preventDefault();if(saved)return;const p=mainData();if(!p.FirstName&&!p.LastName)return $('statusMessage').textContent='Enter First Name or Last Name.';$('savePersonBtn').disabled=true;const r=await fetch(`${BASE_URL}/familytree/persons`,{method:'POST',headers:ah(),body:JSON.stringify({...p,confirmedDifferentPersonIDs:[...mainDifferent]})}),d=await r.json();if(r.status===409&&d.code==='DUPLICATE_REVIEW_REQUIRED'){$('savePersonBtn').disabled=false;renderDuplicates(d.matches||[],$('duplicateBody'),$('duplicateSection'),$('statusMessage'),mainDifferent,false);return}if(!r.ok){$('savePersonBtn').disabled=false;return $('statusMessage').textContent=d.message||'Save failed'}saved=true;personID=d.PersonID;code=d.FamilyTreeCode;sessionStorage.setItem('familyTreeCode',code);$('personIDDisplay').textContent=personID;$('familyTreeCodeDisplay').textContent=code;$('savePersonBtn').style.display='none';$('clearBtn').style.display='none';document.querySelectorAll('#personForm input,#personForm select').forEach(x=>x.disabled=true);$('part2Section').classList.remove('hidden');$('statusMessage').textContent='Person saved. Part 2 actions save independently.';await Promise.all([loadRel(),loadContacts(),loadEvents()])};
document.querySelectorAll('[data-addrel]').forEach(b=>b.onclick=()=>{activeRel=b.dataset.addrel;clearRelated();$('relatedTitle').textContent='ADD '+(activeRel==='mother'?'BIOLOGICAL MOTHER':activeRel==='father'?'BIOLOGICAL FATHER':activeRel==='child'?'BIOLOGICAL CHILD':activeRel==='sibling'?'BIOLOGICAL SIBLING':activeRel.toUpperCase());$('relatedModal').classList.add('show')});$('rCloseBtn').onclick=()=> $('relatedModal').classList.remove('show');$('rCheckBtn').onclick=()=>duplicates(relatedData(),$('rDupBody'),$('rDupWrap'),$('rStatus'),relatedDifferent,true).catch(e=>$('rStatus').textContent=e.message);$('rSaveBtn').onclick=()=>saveRelated().catch(e=>$('rStatus').textContent=e.message);
$('uploadProfileBtn').onclick = async () => {
    const file = $('profileImage').files[0];
    if (!file) {
        $('profileStatus').textContent = 'Select a picture.';
        return;
    }

    const upload = async replace => {
        const formData = new FormData();
        formData.append('picture', file);
        formData.append('familyTreeCode', code);
        formData.append('pictureMode', 'profile');
        if (replace) {
            formData.append('replaceProfile', '1');
        }

        const response = await fetch(
            `${BASE_URL}/familytree/persons/${personID}/pictures?familyTreeCode=${encodeURIComponent(code)}`,
            {
                method: 'POST',
                headers: { Authorization: `Bearer ${token()}` },
                body: formData
            }
        );
        const data = await response.json();

        if (response.status === 409 && data.requiresConfirmation === true && !replace) {
            if (confirm('A profile picture already exists for this PersonID. Replace it?')) {
                return upload(true);
            }
            $('profileStatus').textContent = 'Picture was not replaced.';
            return;
        }
        if (!response.ok) {
            throw new Error(data.message || 'Picture upload failed');
        }

        $('profileStatus').textContent = 'Profile picture saved.';
        $('profilePreview').src = URL.createObjectURL(file);
    };

    await upload(false).catch(error => {
        $('profileStatus').textContent = error.message;
    });
};
$('addContactBtn').onclick=()=>{['ContactType','ContactValue','ContactNote'].forEach(id=>$(id).value='');$('ContactPrimary').checked=false;$('contactModalStatus').textContent='';$('contactModal').classList.add('show')};
$('closeContactBtn').onclick=()=>$('contactModal').classList.remove('show');
$('saveContactBtn').onclick=()=>saveContact().catch(e=>$('contactModalStatus').textContent=e.message);
$('addEventBtn').onclick=()=>{['EventType','EventDate','EventPlace','EventDescription'].forEach(id=>$(id).value='');$('eventModalStatus').textContent='';$('eventModal').classList.add('show')};
$('closeEventBtn').onclick=()=>$('eventModal').classList.remove('show');
$('saveEventBtn').onclick=async()=>{const r=await fetch(`${BASE_URL}/familytree/persons/${personID}/events`,{method:'POST',headers:ah(),body:JSON.stringify({familyTreeCode:code,eventType:nv($('EventType').value)||'Other',eventDate:nv($('EventDate').value),eventPlace:nv($('EventPlace').value),eventDescription:nv($('EventDescription').value)})}),d=await r.json();if(!r.ok){$('eventModalStatus').textContent=d.message||'Event save failed.';return}$('eventModal').classList.remove('show');$('eventStatus').textContent='Event saved.';await loadEvents()};
$('finishedBtn').onclick=()=>{if(!personID)return;location.href=`FTPerson.html?PersonID=${encodeURIComponent(personID)}&familyTreeCode=${encodeURIComponent(code)}`};
});
