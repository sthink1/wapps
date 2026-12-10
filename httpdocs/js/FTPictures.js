/* Shared Person picture entry, request construction and metadata display. */
'use strict';

window.FTPictures = (() => {
    function mountEntry(host, fileID = 'newPictureFile') {
        // The only selectable ID is a page-specific constant, never user input.
        if (fileID !== 'newPictureFile' && fileID !== 'profileImage') {
            throw new Error('Invalid picture entry field.');
        }
        host.innerHTML = `
            <div class="field full">
                <label for="${fileID}">Picture</label>
                <input id="${fileID}" type="file" accept="image/jpeg,image/png,image/webp">
            </div>
            <div class="field">
                <label for="newPictureAge">Approximate Age</label>
                <input id="newPictureAge" type="number" min="0" max="130">
            </div>
            <div class="field">
                <label for="newPictureDate">Picture Date</label>
                <input id="newPictureDate" type="date">
            </div>
            <div class="field full">
                <label for="newPictureCaption">Caption</label>
                <input id="newPictureCaption" maxlength="500">
            </div>`;
    }

    function metadataFields() {
        return {
            approxAge: document.getElementById('newPictureAge').value,
            imageDate: document.getElementById('newPictureDate').value,
            caption: document.getElementById('newPictureCaption').value
        };
    }

    function clearEntry(fileID = 'newPictureFile') {
        for (const id of [fileID, 'newPictureAge', 'newPictureDate', 'newPictureCaption']) {
            document.getElementById(id).value = '';
        }
    }

    async function upload({ baseURL, personID, familyTreeCode, token, file, mode, confirmReplace }) {
        // Capture all entered metadata once; a confirmed retry sends identical values.
        const metadata = metadataFields();
        async function send(replace) {
            const body = new FormData();
            body.append('picture', file);
            body.append('familyTreeCode', familyTreeCode);
            if (mode) body.append('pictureMode', mode);
            for (const [key, value] of Object.entries(metadata)) body.append(key, value);
            if (replace) body.append('replaceProfile', '1');

            const response = await fetch(
                `${baseURL}/familytree/persons/${personID}/pictures?familyTreeCode=${encodeURIComponent(familyTreeCode)}`,
                { method: 'POST', headers: { Authorization: `Bearer ${token()}` }, body }
            );
            const data = await response.json();
            if (mode === 'profile' && response.status === 409 &&
                data.requiresConfirmation === true && !replace) {
                return confirmReplace() ? send(true) : null;
            }
            if (!response.ok) throw new Error(data.message || 'Unable to save picture.');
            return data;
        }
        return send(false);
    }

    function renderMetadata(image, caption, details) {
        caption.textContent = image?.Caption || '';
        const values = [];
        if (image?.ApproxAge != null) values.push(`Approx. age ${image.ApproxAge}`);
        if (image?.ImageDate) {
            const date = String(image.ImageDate).slice(0, 10).split('-');
            values.push(date.length === 3 ? `${date[1]}/${date[2]}/${date[0]}` : String(image.ImageDate));
        }
        details.textContent = values.join(' — ');
    }

    // One interaction controller per real picture; dispose it before replacing the image.
    const interactions = new WeakMap();
    const holdDelay = 550;
    const moveTolerance = 10;

    function unbindOptions(image) {
        const dispose = interactions.get(image);
        if (dispose) dispose();
        image.oncontextmenu = null;
    }

    function bindOptions(image, open) {
        unbindOptions(image);
        let timer = null;
        let gesture = null;
        let suppressClick = false;
        const cancelTimer = () => {
            if (timer !== null) clearTimeout(timer);
            timer = null;
        };
        const cancel = () => {
            cancelTimer();
            gesture = null;
        };
        function activate(x, y, keyboard = false) {
            open(image, x, y, keyboard);
        }
        image.classList.add('ft-picture-interactive');
        image.setAttribute('tabindex', '0');
        image.setAttribute('role', 'button');
        image.setAttribute('aria-haspopup', 'true');
        image.setAttribute('aria-label', `${image.alt || 'Picture'} — picture options`);
        image.title = 'Click, tap, right-click or press and hold for picture options';
        image.draggable = false;

        image.onpointerdown = event => {
            cancel();
            suppressClick = false;
            if (!event.isPrimary) {
                suppressClick = true;
                return;
            }
            if (event.button !== 0 || !['touch', 'pen'].includes(event.pointerType)) return;
            gesture = { id: event.pointerId, x: event.clientX, y: event.clientY };
            timer = setTimeout(() => {
                timer = null;
                if (!gesture || image.isConnected === false) return;
                suppressClick = true;
                activate(gesture.x, gesture.y);
            }, holdDelay);
        };
        image.onpointermove = event => {
            if (!gesture || event.pointerId !== gesture.id) return;
            if (Math.hypot(event.clientX - gesture.x, event.clientY - gesture.y) > moveTolerance) {
                cancel();
                suppressClick = true;
            }
        };
        image.onpointerup = event => {
            if (gesture && event.pointerId === gesture.id) cancel();
        };
        image.onpointercancel = () => {
            cancel();
            suppressClick = true;
        };
        image.onpointerleave = () => {
            if (gesture && timer !== null) suppressClick = true;
            cancel();
        };
        image.oncontextmenu = event => {
            event.preventDefault();
            event.stopPropagation();
            cancel();
            if (suppressClick) return;
            suppressClick = true;
            activate(event.clientX, event.clientY);
        };
        image.onclick = event => {
            event.stopPropagation();
            cancel();
            if (suppressClick) {
                event.preventDefault();
                return;
            }
            activate(event.clientX, event.clientY);
        };
        image.onkeydown = event => {
            if (!['Enter', ' ', 'ContextMenu'].includes(event.key) &&
                !(event.shiftKey && event.key === 'F10')) return;
            event.preventDefault();
            event.stopPropagation();
            if (event.repeat) return;
            cancel();
            const rect = image.getBoundingClientRect();
            activate(rect.left + rect.width / 2, rect.top + rect.height / 2, true);
        };
        interactions.set(image, () => {
            cancel();
            for (const name of ['pointerdown', 'pointermove', 'pointerup', 'pointercancel',
                'pointerleave', 'contextmenu', 'click', 'keydown']) image[`on${name}`] = null;
            image.classList.remove('ft-picture-interactive');
            for (const name of ['tabindex', 'role', 'aria-haspopup', 'aria-label', 'title', 'draggable']) {
                image.removeAttribute(name);
            }
            interactions.delete(image);
        });
    }

    return Object.freeze({ mountEntry, clearEntry, upload, renderMetadata, bindOptions, unbindOptions });
})();
