const BASE_URL =
    window.location.hostname === 'localhost' && window.location.port !== '8080'
        ? 'http://localhost:8080'
        : window.location.origin;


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
const $ = id => document.getElementById(id);
const token = () => localStorage.getItem('token');

const authHeaders = (json = true) => {
    const headers = {
        Authorization: `Bearer ${token()}`
    };

    if (json) {
        headers['Content-Type'] = 'application/json';
    }

    return headers;
};

const params = new URLSearchParams(window.location.search);
const personID = Number(params.get('PersonID'));

let familyTreeCode =
    params.get('familyTreeCode') ||
    sessionStorage.getItem('familyTreeCode') ||
    '';

let activeRelationship = '';
let currentPartners = [];
let currentPerson = null;
let currentProfile = null;
let currentLifeImages = [];
let contextImageID = null;
let contextImageUrl = '';
let contextImageAlt = 'Picture';
let contextImageElement = null;
let currentParents = [];
let currentSiblings = [];
let currentChildren = [];
let relatedDifferent = new Set();

function ageOf(person) {
    if (!person || !person.BirthDate) return '';

    const deceased = Number(person.Died) === 1 || !!person.DeathDate;

    // If the Person is known to be deceased but no death date is known,
    // the age at death cannot be calculated.
    if (deceased && !person.DeathDate) return '';

    const start = new Date(`${String(person.BirthDate).slice(0, 10)}T00:00:00`);
    const end = person.DeathDate
        ? new Date(`${String(person.DeathDate).slice(0, 10)}T00:00:00`)
        : new Date();

    let age = end.getFullYear() - start.getFullYear();
    const monthDifference = end.getMonth() - start.getMonth();

    if (
        monthDifference < 0 ||
        (monthDifference === 0 && end.getDate() < start.getDate())
    ) {
        age--;
    }

    return age >= 0 ? age : '';
}

function isDeceased(person) {
    return Boolean(
        person &&
        (Number(person.Died) === 1 || person.DeathDate)
    );
}

function ageClass(person) {
    return isDeceased(person) ? 'deceased-age' : '';
}

function updatePersonActionAvailability() {
    const deceased = isDeceased(currentPerson);
    const contactButton = $('contactBtn');
    const networkButton = $('networkBtn');
    const searchNetworkingButton = $('searchNetworkingBtn');
    const networkStatus = $('networkButtonStatus');

    if (contactButton) {
        contactButton.disabled = deceased;
    }

    if (networkButton) {
        networkButton.disabled = deceased;
    }

    if (searchNetworkingButton) {
        searchNetworkingButton.disabled = deceased;
    }

    if (networkStatus) {
        networkStatus.style.display = deceased ? 'none' : '';
    }
}

function nameOf(person) {
    const firstPart = [
        person.FirstName,
        person.MiddleName,
        person.SuffixName
    ].filter(Boolean).join(' ');

    let name = [
        person.LastName ? `${person.LastName},` : '',
        firstPart
    ].filter(Boolean).join(' ').trim();

    const parenthetical = [
        person.NickName,
        person.MaidenName
    ].filter(Boolean).join(' ');

    if (parenthetical) {
        name += ` (${parenthetical})`;
    }

    return name || `Person ${person.PersonID}`;
}

const shortNames = list => (list || []).map(nameOf).filter(Boolean).join('; ') || 'None';

function dateUS(value) {
    if (!value) return '';

    const parts = String(value).slice(0, 10).split('-');

    return parts.length === 3
        ? `${parts[1]}/${parts[2]}/${parts[0]}`
        : value;
}

function dateInputValue(value) {
    return value ? String(value).slice(0, 10) : '';
}

function nullable(value) {
    const text = String(value ?? '').trim();
    return text === '' ? null : text;
}

function setPageStatus(message) {
    $('pageStatus').textContent = message || '';
}

function compactFamilyRow(person) {
    if (person.IsPrivate) return `<tr>
       <td><button class="person-link icon-action" data-id="${person.PersonID}" type="button" title="Privacy Lock"><img src="images/privacy-key.svg" alt="Privacy Lock"></button></td>
       <td><button class="tree-link icon-action" data-id="${person.PersonID}" type="button" title="View Ancestor Tree"><img src="images/tree.svg" alt="Tree"></button></td>
       <td></td><td></td><td style="white-space:normal;min-width:220px">${escapeHtml(nameOf(person))}</td>
       </tr>`;
    return `
        <tr>
            <td><button class="person-link icon-action" data-id="${person.PersonID}" type="button" title="View Person" aria-label="View Person"><img src="images/person.svg" alt=""></button></td>
            <td><button class="tree-link icon-action" data-id="${person.PersonID}" type="button" title="View Ancestor Tree" aria-label="View Ancestor Tree"><img src="images/tree.svg" alt=""></button></td>
            <td>${escapeHtml(person.Gender || '')}</td>
            <td class="${ageClass(person)}">${ageOf(person)}</td>
            <td style="white-space:normal;min-width:220px">${escapeHtml(nameOf(person))}</td>
        </tr>`;
}

function wirePersonLinks() {
    document.querySelectorAll('.person-link').forEach(button => {
        button.onclick = () => {
            window.FTPrivacy.openPerson(Number(button.dataset.id), familyTreeCode);
        };
    });
    document.querySelectorAll('.tree-link').forEach(button => {
        button.onclick = () => {
            window.location.href = `FTAncestor.html?PersonID=${encodeURIComponent(button.dataset.id)}&familyTreeCode=${encodeURIComponent(familyTreeCode)}`;
        };
    });
}

async function loadContactEventCounts() {
    const [contactResponse, eventResponse] = await Promise.all([
        fetch(`${BASE_URL}/familytree/persons/${personID}/contacts?familyTreeCode=${encodeURIComponent(familyTreeCode)}`, { headers: authHeaders(false) }),
        fetch(`${BASE_URL}/familytree/persons/${personID}/events?familyTreeCode=${encodeURIComponent(familyTreeCode)}`, { headers: authHeaders(false) })
    ]);
    const [contactData, eventData] = await Promise.all([contactResponse.json(), eventResponse.json()]);
    if (!contactResponse.ok) throw new Error(contactData.message || 'Unable to load contacts.');
    if (!eventResponse.ok) throw new Error(eventData.message || 'Unable to load events.');
    $('contactBtn').textContent = `CONTACT (${(contactData.contacts || []).length})`;
    $('eventBtn').textContent = `EVENT (${(eventData.events || []).length})`;
}

async function loadPerson() {
    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}` +
        `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
        {
            headers: authHeaders(false)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(data.message || 'Unable to load person.');
    }

    currentPerson = data.person;
    familyTreeCode = data.FamilyTreeCode || familyTreeCode;

    /* Viewing a Person in a separated Tree does not change the user's current Tree. */

    [
        'PersonID',
        'Gender',
        'FirstName',
        'MiddleName',
        'LastName',
        'SuffixName',
        'NickName',
        'MaidenName',
        'BirthPlace'
    ].forEach(key => {
        $(key).textContent = currentPerson[key] || '';
    });

    $('BirthDate').textContent = dateUS(currentPerson.BirthDate);
    $('DeathDate').textContent = dateUS(currentPerson.DeathDate);
    $('DeathPlace').textContent = currentPerson.DeathPlace || '';
    $('Age').textContent = ageOf(currentPerson);
    $('Age').classList.toggle('deceased-age', isDeceased(currentPerson));
    $('Died').textContent = Number(currentPerson.Died) ? 'Yes' : 'No';
    $('CurrentHome').textContent = [currentPerson.CurrentCity, currentPerson.CurrentState].filter(Boolean).join(', ');
    $('FamilyTreeCode').textContent = familyTreeCode;
    updatePersonActionAvailability();
}

async function loadRelationships() {
    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/relationships` +
        `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
        {
            headers: authHeaders(false)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(data.message || 'Unable to load relationships.');
    }

    const parents = Array.isArray(data.parents)
        ? data.parents
        : [
            ...(data.mother || []),
            ...(data.father || [])
        ];
    currentParents = parents;

    $('parentBody').innerHTML = parents.length ? parents.map(compactFamilyRow).join('') : '<tr><td colspan="5">None entered</td></tr>';

    const siblings = data.siblings || [];
    currentSiblings = siblings;
    $('siblingTitle').textContent = `BIOLOGICAL SIBLINGS (${siblings.length})`;
    $('siblingBody').innerHTML = siblings.length ? siblings.map(compactFamilyRow).join('') : '<tr><td colspan="5">None entered</td></tr>';

    currentPartners = data.partners || [];

    $('partnerBody').innerHTML = currentPartners.length ? currentPartners.map(compactFamilyRow).join('') : '<tr><td colspan="5">None entered</td></tr>';

    currentChildren = data.children || [];
    $('childBody').innerHTML = currentChildren.length ? currentChildren.map(compactFamilyRow).join('') : '<tr><td colspan="5">None entered</td></tr>';

    wirePersonLinks();
}

function showImageContextMenu(image, x, y, imageID, isProfile, keyboard = false) {

    contextImageID = isProfile ? null : Number(imageID);
    contextImageUrl = safeImageUrl(image.src);
    contextImageAlt = image.alt || 'Picture';
    contextImageElement = image;

    const menu = $('imageContextMenu');
    const makeProfileButton = $('makeProfileMenuBtn');

    if (isProfile) {
        makeProfileButton.textContent = 'CURRENT PROFILE PICTURE';
        makeProfileButton.disabled = true;
    } else {
        makeProfileButton.textContent = 'MAKE PROFILE PICTURE';
        makeProfileButton.disabled = false;
    }

    menu.classList.add('show');
    const width = menu.offsetWidth;
    const height = menu.offsetHeight;
    menu.style.left = `${Math.max(0, Math.min(x, window.innerWidth - width))}px`;
    menu.style.top = `${Math.max(0, Math.min(y, window.innerHeight - height))}px`;
    if (keyboard) $('zoomPictureMenuBtn').focus({ preventScroll: true });
}

function hideImageContextMenu() {
    $('imageContextMenu').classList.remove('show');
}

function openPictureZoom() {
    if (!contextImageUrl) return;

    const image = $('pictureZoomImage');
    image.src = contextImageUrl;
    image.alt = contextImageAlt;
    hideImageContextMenu();
    $('pictureZoomModal').classList.add('show');
}

function closePictureZoom() {
    $('pictureZoomModal').classList.remove('show');
    $('pictureZoomImage').removeAttribute('src');
}

async function loadImages() {
    currentProfile = null;
    currentLifeImages = [];

    const profileImage = $('profileImage');
    const host = $('lifeStrip');
    const profileCaption = $('profileCaption');
    const profileDetails = $('profileDetails');
    hideImageContextMenu();
    closePictureZoom();
    contextImageID = null;
    contextImageUrl = '';
    contextImageElement = null;
    window.FTPictures.unbindOptions(profileImage);
    for (const card of host.children) {
        const image = card.querySelector('img');
        if (image) window.FTPictures.unbindOptions(image);
    }
    window.FTPictures.renderMetadata(null, profileCaption, profileDetails);
    let images;

    try {
        const response = await fetch(
            `${BASE_URL}/familytree/persons/${personID}/pictures` +
            `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
            {
                headers: authHeaders(false)
            }
        );
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || 'Unable to load pictures.');
        }
        if (!Array.isArray(data.images)) {
            throw new Error('Invalid picture response.');
        }
        images = data.images;
    } catch (error) {
        // Do not retain previously displayed pictures after a failed authorized read.
        profileImage.src = 'images/person-placeholder.svg';
        profileImage.classList.add('placeholder-photo');
        profileImage.removeAttribute('data-image-id');
        profileImage.oncontextmenu = null;
        host.innerHTML = '';
        throw error;
    }

    currentProfile = images.find(image => image.ImageType === 'Profile') || null;
    currentLifeImages = images.filter(image => image.ImageType === 'Life');
    window.FTPictures.renderMetadata(currentProfile, profileCaption, profileDetails);

    if (currentProfile) {
        const image = currentProfile;
        profileImage.classList.remove('placeholder-photo');
        profileImage.src = safeImageUrl(image.url);
        profileImage.dataset.imageId = image.ImageID;
        window.FTPictures.bindOptions(profileImage, (element, x, y, keyboard) =>
            showImageContextMenu(element, x, y, image.ImageID, true, keyboard));
    } else {
        profileImage.src = 'images/person-placeholder.svg';
        profileImage.classList.add('placeholder-photo');
        profileImage.removeAttribute('data-image-id');
        profileImage.oncontextmenu = null;
    }

    host.innerHTML = '';

    for (let slot = 1; slot <= 4; slot++) {
        const image = currentLifeImages.find(
            item => Number(item.SortOrder) === slot
        );

        const card = document.createElement('div');
        card.className = 'life-card';

        if (image) {
            const img = document.createElement('img');
            img.src = safeImageUrl(image.url);
            img.alt = image.Caption || `Picture ${slot + 1}`;
            img.dataset.imageId = image.ImageID;
            window.FTPictures.bindOptions(img, (element, x, y, keyboard) =>
                showImageContextMenu(element, x, y, image.ImageID, false, keyboard));

            const caption = document.createElement('div');
            const details = document.createElement('div');
            details.className = 'small';
            window.FTPictures.renderMetadata(image, caption, details);

            const label = document.createElement('div');
            label.className = 'picture-label';
            label.textContent = `Picture ${slot + 1} — Picture of YOU at various stages of your life.`;

            card.append(img, caption, details, label);
        } else {
            card.innerHTML = `<img src="images/person-placeholder.svg" alt="Picture not entered"><div class="small">Picture ${slot + 1} — Picture of YOU at various stages of your life.<br><b>Not entered</b></div>`;
        }

        host.appendChild(card);
    }
}

function fillEditForm() {
    if (!currentPerson) return;

    $('eFirstName').value = currentPerson.FirstName || '';
    $('eMiddleName').value = currentPerson.MiddleName || '';
    $('eLastName').value = currentPerson.LastName || '';
    $('eSuffixName').value = currentPerson.SuffixName || '';
    $('eNickName').value = currentPerson.NickName || '';
    $('eMaidenName').value = currentPerson.MaidenName || '';
    $('eGender').value = currentPerson.Gender || '';
    $('eBirthDate').value = dateInputValue(currentPerson.BirthDate);
    $('eBirthPlace').value = currentPerson.BirthPlace || '';
    $('eCurrentCity').value = currentPerson.CurrentCity || '';
    $('eCurrentState').value = currentPerson.CurrentState || '';
    $('eDied').checked = Number(currentPerson.Died) === 1;
    $('eDeathDate').value = dateInputValue(currentPerson.DeathDate);
    $('eDeathPlace').value = currentPerson.DeathPlace || '';
    $('eDeathPlace').disabled = !$('eDied').checked;
    $('eDeathDate').disabled = !$('eDied').checked;
    $('editStatus').textContent = '';
}

async function saveEdit() {
    const body = {
        familyTreeCode,
        FirstName: nullable($('eFirstName').value),
        MiddleName: nullable($('eMiddleName').value),
        LastName: nullable($('eLastName').value),
        SuffixName: nullable($('eSuffixName').value),
        NickName: nullable($('eNickName').value),
        MaidenName: nullable($('eMaidenName').value),
        Gender: nullable($('eGender').value),
        BirthDate: nullable($('eBirthDate').value),
        BirthPlace: nullable($('eBirthPlace').value),
        CurrentCity: nullable($('eCurrentCity').value),
        CurrentState: nullable($('eCurrentState').value),
        Died: $('eDied').checked ? 1 : 0,
        DeathDate: $('eDied').checked
            ? nullable($('eDeathDate').value)
            : null,
        DeathPlace: $('eDied').checked ? nullable($('eDeathPlace').value) : null
    };

    if (!body.FirstName && !body.LastName) {
        $('editStatus').textContent =
            'First Name or Last Name is required.';
        return;
    }

    if (
        body.BirthDate &&
        body.DeathDate &&
        body.DeathDate < body.BirthDate
    ) {
        $('editStatus').textContent =
            'Death Date cannot be earlier than Birth Date.';
        return;
    }

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}`,
        {
            method: 'PUT',
            headers: authHeaders(),
            body: JSON.stringify(body)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(data.message || 'Unable to save person changes.');
    }

    $('editPersonModal').classList.remove('show');
    setPageStatus('Person changes saved.');
    await loadPerson();

    if (!isDeceased(currentPerson)) {
        await loadNetworkButtonStatus();
    }
}

function clearPictureForm() {
    window.FTPictures.clearEntry();
    $('addPictureStatus').textContent = '';
}

async function saveNewPicture() {
    const file = $('newPictureFile').files[0];
    if (!file) {
        $('addPictureStatus').textContent = 'Select a picture first.';
        return;
    }

    $('addPictureStatus').textContent = 'Please wait — preparing and uploading picture...';
    $('savePictureBtn').disabled = true;
    $('cancelPictureBtn').disabled = true;
    try {
        await window.FTPictures.upload({
            baseURL: BASE_URL,
            personID,
            familyTreeCode,
            token,
            file
        });
        $('addPictureModal').classList.remove('show');
        $('pictureStatus').textContent = 'Picture Was Saved';
        await loadImages();
    } finally {
        $('savePictureBtn').disabled = false;
        $('cancelPictureBtn').disabled = false;
    }
}

function deletePictureCard(image, label) {
    const imageID = Number(image.ImageID);
    const url = safeImageUrl(image.url);
    const caption = image.Caption || '';

    return `
        <label class="life-card" style="cursor:pointer">
            <input
                type="checkbox"
                class="delete-picture-choice"
                value="${imageID}"
                style="width:auto;margin-bottom:6px"
            >
            ${url ? `<img src="${escapeHtml(url)}" alt="${escapeHtml(label)}" style="cursor:pointer">` : ''}
            <div class="picture-label">${escapeHtml(label)}</div>
            ${caption ? `<div class="small">${escapeHtml(caption)}</div>` : ''}
        </label>
    `;
}

function openDeletePictureModal() {
    const pictures = [];

    if (currentProfile) {
        pictures.push({
            image: currentProfile,
            label: 'Profile Picture'
        });
    }

    currentLifeImages.forEach(image => {
        pictures.push({
            image,
            label: `Picture ${Number(image.SortOrder) + 1}`
        });
    });

    if (!pictures.length) {
        $('pictureStatus').textContent = 'There are no pictures to delete.';
        return;
    }

    $('deletePictureChoices').innerHTML = pictures
        .map(item => deletePictureCard(item.image, item.label))
        .join('');

    $('deletePictureStatus').textContent = '';
    $('deletePictureModal').classList.add('show');
}

async function deleteSelectedPictures() {
    const imageIDs = Array.from(
        document.querySelectorAll('.delete-picture-choice:checked')
    ).map(input => Number(input.value));

    if (!imageIDs.length) {
        $('deletePictureStatus').textContent =
            'Select at least one picture to delete.';
        return;
    }

    const deletingProfile =
        currentProfile &&
        imageIDs.includes(Number(currentProfile.ImageID));

    const message = deletingProfile
        ? `Delete ${imageIDs.length} selected picture(s)? The Profile Picture is included.`
        : `Delete ${imageIDs.length} selected picture(s)?`;

    if (!window.confirm(message)) {
        return;
    }

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/pictures`,
        {
            method: 'DELETE',
            headers: authHeaders(),
            body: JSON.stringify({
                familyTreeCode,
                imageIDs
            })
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(data.message || 'Unable to delete picture(s).');
    }

    $('deletePictureModal').classList.remove('show');
    $('pictureStatus').textContent =
        `${data.deletedCount} picture(s) deleted.`;

    await loadImages();
}

async function makeProfilePicture() {
    if (!contextImageID) return;

    const image = currentLifeImages.find(
        item => Number(item.ImageID) === Number(contextImageID)
    );

    if (!image) return;

    const confirmed = window.confirm(
        'Make this the Profile Picture? The current Profile Picture will remain with the other pictures.'
    );

    if (!confirmed) return;

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/pictures/${contextImageID}/make-profile`,
        {
            method: 'POST',
            headers: authHeaders(),
            body: JSON.stringify({
                familyTreeCode
            })
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message || 'Unable to change the Profile Picture.'
        );
    }

    hideImageContextMenu();
    $('pictureStatus').textContent = 'Profile Picture changed.';
    await loadImages();
}

function relatedPersonData() {
    return {
        FirstName: nullable($('rFirstName').value),
        MiddleName: nullable($('rMiddleName').value),
        LastName: nullable($('rLastName').value),
        SuffixName: nullable($('rSuffixName').value),
        NickName: nullable($('rNickName').value),
        MaidenName: nullable($('rMaidenName').value),
        Gender: nullable($('rGender').value),
        BirthDate: nullable($('rBirthDate').value),
        BirthPlace: nullable($('rBirthPlace').value),
        CurrentCity: nullable($('rCurrentCity').value),
        CurrentState: nullable($('rCurrentState').value),
        Died: $('rDied').checked ? 1 : 0,
        DeathDate: $('rDied').checked ? nullable($('rDeathDate').value) : null,
        DeathPlace: $('rDied').checked ? nullable($('rDeathPlace').value) : null
    };
}

function clearRelatedForm() {
    [
        'rFirstName',
        'rMiddleName',
        'rLastName',
        'rSuffixName',
        'rNickName',
        'rMaidenName',
        'rBirthDate',
        'rBirthPlace',
        'rCurrentCity',
        'rCurrentState',
        'rDeathDate',
        'rDeathPlace'
    ].forEach(id => {
        $(id).value = '';
    });

    $('rGender').value = '';
    $('rDied').checked = false;
    $('rDeathDate').disabled = true;
    $('rDeathPlace').disabled = true;
    $('rDupWrap').classList.add('hidden');
    $('rDupBody').innerHTML = '';
    $('rStatus').textContent = '';
    relatedDifferent = new Set();
}

function oneTreeRedirect(relatedPersonID) {
    const query = new URLSearchParams({
        sourceFamilyTreeCode: familyTreeCode,
        targetPersonID: String(relatedPersonID),
        returnTo: 'related',
        focalPersonID: String(personID),
        relationshipKind: activeRelationship
    });
    window.location.href = `FTOneTreeMerge.html?${query.toString()}`;
}

function renderRelatedDuplicates(matches) {
    $('rDupWrap').classList.toggle('hidden', !matches.length);
    $('rDupBody').innerHTML = matches.map(person => `
        <tr data-dup-id="${escapeHtml(person.PersonID)}">
            <td><img class="dup-photo" src="${escapeHtml(safeImageUrl(person.ProfileImageUrl)||'images/person-placeholder.svg')}" alt=""></td>
            <td><button type="button" class="view-existing" data-id="${escapeHtml(person.PersonID)}">${escapeHtml(person.PersonID)}</button></td>
            <td>${escapeHtml(nameOf(person))}</td>
            <td>${escapeHtml(dateUS(person.BirthDate))}</td>
            <td>${escapeHtml(person.BirthPlace || '')}</td>
            <td>${escapeHtml(shortNames(person.parents))}</td>
            <td>${escapeHtml(shortNames(person.partners))}</td>
            <td>${escapeHtml(shortNames(person.children))}</td>
            <td>${escapeHtml(person.FamilyTreeCode || person.OldestFamilyTreeCode || '')}</td>
            <td>${escapeHtml((person.MatchReasons || []).join(', '))}</td>
            <td>
                <button type="button" class="use-existing" data-id="${person.PersonID}">USE THIS PERSON</button>
                <button type="button" class="different-person" data-id="${person.PersonID}">${relatedDifferent.has(Number(person.PersonID)) ? 'MARKED DIFFERENT' : 'THIS IS A DIFFERENT PERSON'}</button>
            </td>
        </tr>
    `).join('');

    $('rStatus').textContent = matches.length
        ? `${matches.length} possible duplicate(s) found. Review each match before creating a new Person.`
        : 'No possible duplicates found.';

    $('rDupBody').querySelectorAll('.view-existing').forEach(button => {
        button.onclick = () => window.open(
            `FTPersonDuplicate.html?PersonID=${encodeURIComponent(button.dataset.id)}`,
            '_blank'
        );
    });

    $('rDupBody').querySelectorAll('.use-existing').forEach(button => {
        button.onclick = () => useExistingRelationship(Number(button.dataset.id))
            .catch(error => { $('rStatus').textContent = error.message; });
    });

    $('rDupBody').querySelectorAll('.different-person').forEach(button => {
        button.onclick = () => {
            relatedDifferent.add(Number(button.dataset.id));
            button.textContent = 'MARKED DIFFERENT';
            button.disabled = true;
            $('rStatus').textContent = 'Marked as a different person. Press SAVE NEW PERSON again after reviewing all possible duplicates.';
        };
    });
}

async function checkRelatedDuplicates() {
    const person = relatedPersonData();
    const query = new URLSearchParams();

    ['FirstName','MiddleName','LastName','BirthDate','BirthPlace','MaidenName','Gender'].forEach(key => {
        if (person[key]) query.set(key, person[key]);
    });

    if (!person.FirstName && !person.LastName && !person.BirthDate) {
        $('rStatus').textContent = 'Enter a name or birth date first.';
        return;
    }

    const response = await fetch(
        `${BASE_URL}/familytree/persons/duplicates?${query.toString()}`,
        { headers: authHeaders(false) }
    );
    const data = await response.json();
    if (!response.ok) throw new Error(data.message || 'Duplicate check failed.');
    renderRelatedDuplicates(data.matches || []);
}

async function askPartnerParent(childID) {
    if (!currentPartners.length || !childID) return;

    const modal = $('partnerParentModal');
    const question = $('partnerParentQuestion');
    const choices = $('partnerParentChoices');
    const singleActions = $('partnerParentSingleActions');
    const multiActions = $('partnerParentMultiActions');
    $('partnerParentStatus').textContent = '';

    const selectedPartnerIDs = await new Promise(resolve => {
        if (currentPartners.length === 1) {
            const partner = currentPartners[0];
            question.textContent = `Is ${nameOf(partner)} also a biological parent of this child?`;
            choices.innerHTML = '';
            singleActions.classList.remove('hidden');
            multiActions.classList.add('hidden');
            $('partnerParentYesBtn').onclick = () => {
                modal.classList.remove('show');
                resolve([Number(partner.PersonID)]);
            };
            $('partnerParentNoBtn').onclick = () => {
                modal.classList.remove('show');
                resolve([]);
            };
        } else {
            question.textContent = 'Which Partner(s), if any, are biological parents of this child?';
            choices.innerHTML = currentPartners.map(partner => `
                <label style="display:block;margin:8px 0">
                    <input class="partner-parent-choice" type="checkbox" value="${partner.PersonID}" style="width:auto">
                    ${escapeHtml(nameOf(partner))}
                </label>
            `).join('');
            singleActions.classList.add('hidden');
            multiActions.classList.remove('hidden');
            $('partnerParentAddBtn').onclick = () => {
                const ids = Array.from(
                    document.querySelectorAll('.partner-parent-choice:checked')
                ).map(input => Number(input.value));
                modal.classList.remove('show');
                resolve(ids);
            };
            $('partnerParentNoneBtn').onclick = () => {
                modal.classList.remove('show');
                resolve([]);
            };
        }
        modal.classList.add('show');
    });

    for (const partnerPersonID of selectedPartnerIDs) {
        const response = await fetch(
            `${BASE_URL}/familytree/children/${childID}/partner-parent`,
            {
                method: 'POST',
                headers: authHeaders(),
                body: JSON.stringify({
                    familyTreeCode,
                    focalPersonID: personID,
                    partnerPersonID
                })
            }
        );
        const data = await response.json();
        if (!response.ok) {
            throw new Error(data.message || 'Unable to add Partner as biological parent.');
        }
    }

    if (selectedPartnerIDs.length) {
        setPageStatus(
            `${selectedPartnerIDs.length} Partner${selectedPartnerIDs.length === 1 ? '' : 's'} added as biological parent${selectedPartnerIDs.length === 1 ? '' : 's'} of the child.`
        );
    }
}


async function chooseSharedParentPeople(questionText, people, cssClass) {
    if (!people.length) return [];

    const modal = $('sharedParentModal');
    $('sharedParentQuestion').textContent = questionText;
    $('sharedParentStatus').textContent = '';
    $('sharedParentChoices').innerHTML = people.map(person => `
        <label style="display:block;margin:8px 0">
            <input class="${cssClass}" type="checkbox" value="${person.PersonID}" style="width:auto">
            ${escapeHtml(nameOf(person))}
        </label>
    `).join('');

    return new Promise(resolve => {
        $('sharedParentAddBtn').onclick = () => {
            const ids = Array.from(
                document.querySelectorAll(`.${cssClass}:checked`)
            ).map(input => Number(input.value));
            modal.classList.remove('show');
            resolve(ids);
        };

        $('sharedParentNoneBtn').onclick = () => {
            modal.classList.remove('show');
            resolve([]);
        };

        modal.classList.add('show');
    });
}

async function askWhichParentsApplyToSibling(siblingID) {
    if (!siblingID || !currentParents.length) return;

    const sibling = currentSiblings.find(
        person => Number(person.PersonID) === Number(siblingID)
    );
    const siblingName = sibling ? nameOf(sibling) : `PersonID ${siblingID}`;

    const parentIDs = await chooseSharedParentPeople(
        `Which of this Person's recorded biological parent(s), if any, are also biological parents of ${siblingName}?`,
        currentParents,
        'shared-parent-choice'
    );

    if (!parentIDs.length) return;

    const response = await fetch(
        `${BASE_URL}/familytree/siblings/${siblingID}/shared-parents`,
        {
            method: 'POST',
            headers: authHeaders(),
            body: JSON.stringify({
                familyTreeCode,
                focalPersonID: personID,
                parentPersonIDs: parentIDs
            })
        }
    );

    const data = await response.json();
    if (!response.ok) {
        throw new Error(data.message || 'Unable to add the selected biological parent relationship(s).');
    }

    setPageStatus('Selected biological parent relationship(s) added to the sibling.');
}

async function askWhichSiblingsShareParent(parentID) {
    if (!parentID || !currentSiblings.length) return;

    const parent = currentParents.find(
        person => Number(person.PersonID) === Number(parentID)
    );
    const parentName = parent ? nameOf(parent) : `PersonID ${parentID}`;

    const siblingIDs = await chooseSharedParentPeople(
        `Which biological sibling(s), if any, also have ${parentName} as a biological parent?`,
        currentSiblings,
        'parent-sibling-choice'
    );

    if (!siblingIDs.length) return;

    const response = await fetch(
        `${BASE_URL}/familytree/parents/${parentID}/shared-siblings`,
        {
            method: 'POST',
            headers: authHeaders(),
            body: JSON.stringify({
                familyTreeCode,
                focalPersonID: personID,
                siblingPersonIDs: siblingIDs
            })
        }
    );

    const data = await response.json();
    if (!response.ok) {
        throw new Error(data.message || 'Unable to add the biological parent to the selected sibling(s).');
    }

    setPageStatus('Biological parent added to the selected sibling(s).');
}


async function eligibleChildrenForPartner(partnerID) {
    if (!partnerID || !currentChildren.length) return [];

    const results = await Promise.all(
        currentChildren.map(async child => {
            const response = await fetch(
                `${BASE_URL}/familytree/persons/${child.PersonID}/relationships` +
                `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
                { headers: authHeaders(false) }
            );

            const data = await response.json();
            if (!response.ok) {
                throw new Error(
                    data.message ||
                    `Unable to review biological parents for ${nameOf(child)}.`
                );
            }

            const parents = Array.isArray(data.parents)
                ? data.parents
                : [
                    ...(data.mother || []),
                    ...(data.father || [])
                ];

            const parentIDs = new Set(
                parents.map(parent => Number(parent.PersonID))
            );

            /*
             * Do not ask about a child when:
             * - the newly added Partner is already a biological parent; or
             * - both biological parent positions are already represented.
             *
             * The second check includes both the normal Mother/Father case
             * and older rows where ancestry side may be blank.
             */
            if (parentIDs.has(Number(partnerID))) return null;

            const hasMother = (data.mother || []).length > 0;
            const hasFather = (data.father || []).length > 0;

            if ((hasMother && hasFather) || parents.length >= 2) {
                return null;
            }

            return child;
        })
    );

    return results.filter(Boolean);
}

async function askWhichChildrenSharePartner(partnerID) {
    if (!partnerID || !currentChildren.length) return;

    const partner = currentPartners.find(
        person => Number(person.PersonID) === Number(partnerID)
    );
    const partnerName = partner
        ? nameOf(partner)
        : `PersonID ${partnerID}`;

    const eligibleChildren = await eligibleChildrenForPartner(partnerID);
    if (!eligibleChildren.length) return;

    const childIDs = await chooseSharedParentPeople(
        `Which of these children, if any, are also biological children of ${partnerName}?`,
        eligibleChildren,
        'partner-child-choice'
    );

    if (!childIDs.length) return;

    let added = 0;

    for (const childID of childIDs) {
        const response = await fetch(
            `${BASE_URL}/familytree/children/${childID}/partner-parent`,
            {
                method: 'POST',
                headers: authHeaders(),
                body: JSON.stringify({
                    familyTreeCode,
                    focalPersonID: personID,
                    partnerPersonID: partnerID
                })
            }
        );

        const data = await response.json();
        if (!response.ok) {
            throw new Error(
                data.message ||
                'Unable to add the Partner as a biological parent of the selected child.'
            );
        }

        added++;
    }

    if (added) {
        setPageStatus(
            `${partnerName} added as a biological parent of ` +
            `${added} selected child${added === 1 ? '' : 'ren'}.`
        );
    }
}

async function runPostRelationshipQuestions(relationshipKind, relatedPersonID) {
    await loadRelationships();

    if (relationshipKind === 'child') {
        await askPartnerParent(relatedPersonID);
    } else if (relationshipKind === 'partner') {
        await askWhichChildrenSharePartner(relatedPersonID);
    } else if (relationshipKind === 'sibling') {
        await askWhichParentsApplyToSibling(relatedPersonID);
    } else if (relationshipKind === 'mother' || relationshipKind === 'father') {
        await askWhichSiblingsShareParent(relatedPersonID);
    }

    await loadRelationships();
}

async function useExistingRelationship(relatedPersonID) {
    const response = await fetch(
        `${BASE_URL}/familytree/use-existing-person`,
        {
            method: 'POST',
            headers: authHeaders(),
            body: JSON.stringify({
                personID: relatedPersonID,
                familyTreeCode,
                focalPersonID: personID,
                relationshipKind: activeRelationship,
                confirmedDifferentPersonIDs: [...relatedDifferent]
            })
        }
    );

    const data = await response.json();
    if (response.status === 409 && data.code === 'ONE_TREE_REVIEW_REQUIRED') {
        oneTreeRedirect(relatedPersonID);
        return;
    }
    if (!response.ok) throw new Error(data.message || 'Unable to create relationship.');

    familyTreeCode = data.FamilyTreeCode || familyTreeCode;
    sessionStorage.setItem('familyTreeCode', familyTreeCode);
    $('relatedModal').classList.remove('show');
    setPageStatus(`${activeRelationship} saved.`);
    await runPostRelationshipQuestions(
        activeRelationship,
        data.PersonID || relatedPersonID
    );
}

async function saveRelatedPerson() {
    const person = relatedPersonData();

    if (!person.FirstName && !person.LastName) {
        $('rStatus').textContent =
            'Enter First Name or Last Name.';
        return;
    }

    const response = await fetch(
        `${BASE_URL}/familytree/related-person`,
        {
            method: 'POST',
            headers: authHeaders(),
            body: JSON.stringify({
                ...person,
                familyTreeCode,
                focalPersonID: personID,
                relationshipKind: activeRelationship,
                confirmedDifferentPersonIDs: [...relatedDifferent]
            })
        }
    );

    const data = await response.json();

    if (response.status === 409 && data.code === 'DUPLICATE_REVIEW_REQUIRED') {
        renderRelatedDuplicates(data.matches || []);
        return;
    }

    if (!response.ok) {
        throw new Error(data.message || 'Unable to save related person.');
    }

    $('relatedModal').classList.remove('show');
    setPageStatus(`${activeRelationship} saved.`);
    await runPostRelationshipQuestions(
        activeRelationship,
        data.PersonID
    );
}

function navigateTo(fileName) {
    if (fileName === 'FTContact.html' || fileName === 'FTEvent.html' || fileName === 'FTNetwork.html') {
        window.FTPrivacy.navigateRelated(fileName, personID, familyTreeCode);
        return;
    }
    window.location.href =
        `${fileName}?PersonID=${encodeURIComponent(personID)}` +
        `&familyTreeCode=${encodeURIComponent(familyTreeCode)}`;
}

async function deletePerson() {
    const confirmed = window.confirm(
        `Delete PersonID ${personID} from this Family Tree?`
    );

    if (!confirmed) return;

    const deleteButton = $('deleteBtn');
    deleteButton.disabled = true;
    setPageStatus('Deleting person...');

    try {
        const response = await fetch(
            `${BASE_URL}/familytree/persons/${personID}` +
            `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
            {
                method: 'DELETE',
                headers: authHeaders(false)
            }
        );

        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || 'Delete failed.');
        }

        window.alert(data.message || 'Person deleted.');

        /*
         * Person List now rebuilds its split display from the database. Do not
         * change the current FamilyTreeCode merely because the deleted/viewed
         * person belonged to a separated branch.
         */
        if (data.treeDeleted) {
            window.location.replace('FamilyTree2.html');
            return;
        }

        window.location.replace('FTPersonList.html');
    } catch (error) {
        deleteButton.disabled = false;
        setPageStatus(error.message || 'Delete failed.');
        throw error;
    }
}


window.addEventListener('pageshow', async event => {
    if (
        event.persisted &&
        token() &&
        personID &&
        familyTreeCode
    ) {
        if (!await window.FTPrivacy.resumeReady()) return;
        loadContactEventCounts()
            .catch(error => setPageStatus(error.message));

        if (!isDeceased(currentPerson)) {
            loadNetworkButtonStatus()
                .catch(() => {});
        } else {
            updatePersonActionAvailability();
        }
    }
});




const NETWORK_PROFILE_FIELDS = [
    'BusinessSeekingVendor',
    'VendorSeekingBusiness',
    'SeekingProfessionalServices',
    'ProfessionalOfferingServices',
    'CustomerSeekingBusiness',
    'BusinessSeekingCustomers',
    'PeopleNeedJobs',
    'JobsNeedPeople',
    'SeekingRelativesInArea',
    'SeekingSchoolConnection'
];

function setNetworkButtonStatus(profile) {
    const element = $('networkButtonStatus');

    if (!element) {
        return;
    }

    const verificationStatus =
        profile.effectiveVerificationStatus ||
        profile.VerificationStatus ||
        'NOT_REQUESTED';

    const isActive =
        Number(profile.IncludeInSearch) === 1 &&
        verificationStatus === 'VERIFIED';

    element.textContent = isActive ? 'Active' : 'Not Active';
    element.classList.toggle('active', isActive);
    element.classList.toggle('inactive', !isActive);
}

async function loadNetworkButtonStatus() {
    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/network` +
        `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
        {
            headers: authHeaders(false)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message || 'Unable to determine Networking status.'
        );
    }

    setNetworkButtonStatus(data.profile || {});
}

function setNetworkVerification(profile) {
    const email = profile.currentEmail || profile.VerifiedEmail || '';
    $('nVerificationEmail').textContent = email || 'No email contact entered';

    const status =
        profile.effectiveVerificationStatus ||
        profile.VerificationStatus ||
        'NOT_REQUESTED';

    const element = $('nVerificationStatus');
    element.className =
        status === 'VERIFIED'
            ? 'verified'
            : status === 'PENDING'
                ? 'pending'
                : status === 'DECLINED'
                    ? 'declined'
                    : '';

    element.textContent =
        status === 'VERIFIED'
            ? 'Verified ✓'
            : status === 'PENDING'
                ? 'Pending Verification'
                : status === 'DECLINED'
                    ? 'Declined'
                    : 'Not Verified';
}

async function loadNetwork() {
    $('networkStatus').textContent = 'Loading...';

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/network` +
        `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
        {
            headers: authHeaders(false)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message || 'Unable to load Network information.'
        );
    }

    const profile = data.profile || {};

    $('networkPersonName').textContent =
        nameOf(currentPerson || { PersonID: personID });

    $('nInclude').checked = Number(profile.IncludeInSearch) === 1;
    $('nNote').value = profile.NetworkNote || '';
    $('nPreferred').value = profile.PreferredContactType || '';

    NETWORK_PROFILE_FIELDS.forEach(field => {
        const checkbox = $(`n${field}`);
        if (checkbox) {
            checkbox.checked = Number(profile[field]) === 1;
        }
    });

    setNetworkVerification(profile);
    setNetworkButtonStatus(profile);
    $('networkStatus').textContent = '';
}

function networkValue(id) {
    const value = $(id).value.trim();
    return value || null;
}

async function saveNetwork() {
    const body = {
        familyTreeCode,
        IncludeInSearch: $('nInclude').checked ? 1 : 0,
        NetworkNote: networkValue('nNote'),
        PreferredContactType: networkValue('nPreferred')
    };

    NETWORK_PROFILE_FIELDS.forEach(field => {
        const checkbox = $(`n${field}`);
        body[field] = checkbox && checkbox.checked ? 1 : 0;
    });

    $('networkStatus').textContent = 'Saving...';

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/network`,
        {
            method: 'PUT',
            headers: authHeaders(),
            body: JSON.stringify(body)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message || 'Unable to save Network information.'
        );
    }

    $('networkStatus').textContent =
        data.message || 'Network saved.';

    await loadNetwork();
}

async function deleteNetwork() {
    if (!confirm('Delete all Network information for this Person?')) {
        return;
    }

    const response = await fetch(
        `${BASE_URL}/familytree/persons/${personID}/network` +
        `?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
        {
            method: 'DELETE',
            headers: authHeaders(false)
        }
    );

    const data = await response.json();

    if (!response.ok) {
        throw new Error(
            data.message || 'Unable to delete Network information.'
        );
    }

    $('networkStatus').textContent =
        data.message || 'Network deleted.';

    await loadNetwork();
}

document.addEventListener('DOMContentLoaded', async () => {
    if (!token()) {
        window.location.href = 'login.html';
        return;
    }

    if (!personID || !familyTreeCode) {
        setPageStatus('PersonID and FamilyTreeCode are required.');
        return;
    }

    try {
        if (!await window.FTPrivacy.ensurePageAccess(personID, familyTreeCode)) {
            setPageStatus('Private Person access was not authorized.');
            return;
        }
        await loadPerson();
        window.FTPrivacy.buildControl(personID, familyTreeCode);
        await Promise.all([
            loadRelationships(),
            loadImages(),
            loadContactEventCounts(),
            window.FTPets.init()
        ]);

        if (!isDeceased(currentPerson)) {
            loadNetworkButtonStatus()
                .catch(() => {});
        }
        const coParentChildID = Number(params.get('askPartnerParentChildID') || 0);
        if (coParentChildID) {
            await askPartnerParent(coParentChildID);
            params.delete('askPartnerParentChildID');
            await loadRelationships();
        }

        const partnerChildrenPersonID = Number(params.get('askPartnerChildrenPersonID') || 0);
        if (partnerChildrenPersonID) {
            await askWhichChildrenSharePartner(partnerChildrenPersonID);
            params.delete('askPartnerChildrenPersonID');
            await loadRelationships();
        }

        const siblingParentPersonID = Number(params.get('askSiblingParentsPersonID') || 0);
        if (siblingParentPersonID) {
            await askWhichParentsApplyToSibling(siblingParentPersonID);
            params.delete('askSiblingParentsPersonID');
            await loadRelationships();
        }

        const parentSiblingPersonID = Number(params.get('askParentSiblingsPersonID') || 0);
        if (parentSiblingPersonID) {
            await askWhichSiblingsShareParent(parentSiblingPersonID);
            params.delete('askParentSiblingsPersonID');
            await loadRelationships();
        }

        const clean = `${window.location.pathname}?${params.toString()}`;
        window.history.replaceState({}, '', clean);
    } catch (error) {
        setPageStatus(error.message);
    }

    $('backBtn').onclick = () => {
        if (history.length > 1) history.back();
        else window.location.href = 'FamilyTree2.html';
    };

    $('rDied').onchange = () => {
        $('rDeathDate').disabled = !$('rDied').checked;
        $('rDeathPlace').disabled = !$('rDied').checked;
        if (!$('rDied').checked) { $('rDeathDate').value = ''; $('rDeathPlace').value = ''; }
    };

    document.querySelectorAll('[data-addrel]').forEach(button => {
        button.onclick = () => {
            activeRelationship = button.dataset.addrel;
            clearRelatedForm();
            const relationshipLabel =
                activeRelationship === 'mother'
                    ? 'BIOLOGICAL MOTHER'
                    : activeRelationship === 'father'
                        ? 'BIOLOGICAL FATHER'
                        : activeRelationship === 'child'
                            ? 'BIOLOGICAL CHILD'
                            : activeRelationship === 'sibling'
                                ? 'BIOLOGICAL SIBLING'
                                : activeRelationship.toUpperCase();
            $('relatedTitle').textContent = `ADD ${relationshipLabel}`;
            $('relatedModal').classList.add('show');
        };
    });

    $('rCloseBtn').onclick = () =>
        $('relatedModal').classList.remove('show');

    $('rCheckBtn').onclick = () =>
        checkRelatedDuplicates()
            .catch(error => {
                $('rStatus').textContent = error.message;
            });

    $('rSaveBtn').onclick = () =>
        saveRelatedPerson()
            .catch(error => {
                $('rStatus').textContent = error.message;
            });

    $('treeHeadingBtn').onclick = () =>
        navigateTo('FTAncestor.html');

    $('contactBtn').onclick = () => {
        if (isDeceased(currentPerson)) return;
        navigateTo('FTContact.html');
    };

    const networkBtn = $('networkBtn');
    if (networkBtn) {
        networkBtn.onclick = async () => {
            if (isDeceased(currentPerson)) return;
            if (!await window.FTPrivacy.ensurePageAccess(personID, familyTreeCode)) return;

            loadNetwork()
                .then(() => $('networkModal').classList.add('show'))
                .catch(error => setPageStatus(error.message));
        };
    }

    const searchNetworkingBtn = $('searchNetworkingBtn');
    if (searchNetworkingBtn) {
        searchNetworkingBtn.onclick = () => {
            if (isDeceased(currentPerson)) return;

            navigateTo('FTNetwork.html');
        };
    }

    $('eventBtn').onclick = () =>
        navigateTo('FTEvent.html');

    $('editBtn').onclick = () => {
        fillEditForm();
        $('editPersonModal').classList.add('show');
    };

    $('cancelEditBtn').onclick = () =>
        $('editPersonModal').classList.remove('show');

    document.querySelectorAll('[data-clear-date]').forEach(button => {
        button.addEventListener('click', () => {
            const target = $(button.dataset.clearDate);
            if (target && !target.disabled) {
                target.value = '';
                target.dispatchEvent(new Event('change', { bubbles: true }));
            }
        });
    });

    $('eDied').onchange = () => {
        $('eDeathDate').disabled = !$('eDied').checked;
        $('eDeathPlace').disabled = !$('eDied').checked;

        if (!$('eDied').checked) {
            $('eDeathDate').value = '';
            $('eDeathPlace').value = '';
        }
    };

    $('saveEditBtn').onclick = () =>
        saveEdit()
            .catch(error => {
                $('editStatus').textContent = error.message;
            });

    $('deleteBtn').onclick = () =>
        deletePerson()
            .catch(error => {
                setPageStatus(error.message);
            });

    window.FTPictures.mountEntry($('pictureEntryFields'));
    $('addPictureBtn').onclick = () => {
        if (Number(Boolean(currentProfile)) + currentLifeImages.length >= 5) {
            window.alert('A person may have no more than five pictures.');
            return;
        }
        clearPictureForm();
        $('addPictureModal').classList.add('show');
    };

    $('newPictureFile').onclick = () => {
        $('addPictureStatus').textContent = 'Please wait — choose a picture...';
    };

    $('newPictureFile').onchange = () => {
        const file = $('newPictureFile').files[0];
        $('addPictureStatus').textContent = file
            ? `Picture selected: ${file.name}. Ready to save.`
            : '';
    };

    $('deletePictureBtn').onclick = () =>
        openDeletePictureModal();

    $('cancelDeletePicturesBtn').onclick = () =>
        $('deletePictureModal').classList.remove('show');

    $('confirmDeletePicturesBtn').onclick = () =>
        deleteSelectedPictures()
            .catch(error => {
                $('deletePictureStatus').textContent = error.message;
            });

    $('cancelPictureBtn').onclick = () =>
        $('addPictureModal').classList.remove('show');

    $('savePictureBtn').onclick = () =>
        saveNewPicture()
            .catch(error => {
                $('addPictureStatus').textContent = error.message;
            });

    const networkCloseBtn = $('networkCloseBtn');
    const networkSaveBtn = $('networkSaveBtn');
    const networkDeleteBtn = $('networkDeleteBtn');

    if (networkCloseBtn) {
        networkCloseBtn.onclick = () =>
            $('networkModal').classList.remove('show');
    }
    if (networkSaveBtn) {
        networkSaveBtn.onclick = () =>
            saveNetwork().catch(error => {
                const status = $('networkStatus');
                if (status) status.textContent = error.message;
            });
    }
    if (networkDeleteBtn) {
        networkDeleteBtn.onclick = () =>
            deleteNetwork().catch(error => {
                const status = $('networkStatus');
                if (status) status.textContent = error.message;
            });
    }

    $('zoomPictureMenuBtn').onclick = openPictureZoom;
    $('pictureZoomCloseBtn').onclick = closePictureZoom;
    $('pictureZoomModal').onclick = event => {
        if (event.target === $('pictureZoomModal')) closePictureZoom();
    };

    $('makeProfileMenuBtn').onclick = () =>
        makeProfilePicture()
            .catch(error => {
                hideImageContextMenu();
                setPageStatus(error.message);
            });

    document.addEventListener('click', event => {
        if (!event.target.closest('#imageContextMenu')) {
            hideImageContextMenu();
        }
    });

    document.addEventListener('keydown', event => {
        if (event.key !== 'Escape') return;
        if ($('pictureZoomModal').classList.contains('show')) {
            closePictureZoom();
            contextImageElement?.focus({ preventScroll: true });
        } else if ($('imageContextMenu').classList.contains('show')) {
            hideImageContextMenu();
            contextImageElement?.focus({ preventScroll: true });
        }
    });

    window.addEventListener('scroll', hideImageContextMenu);
    window.addEventListener('resize', hideImageContextMenu);
});
