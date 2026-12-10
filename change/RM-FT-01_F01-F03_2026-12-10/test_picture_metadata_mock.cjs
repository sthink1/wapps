'use strict';
// Offline-only test harness. No real server, credentials, database, storage,
// network or notification delivery. Usage:
// node test_picture_mock.cjs <original-familyTree.js> <original-FTPersonNew.js>
//   <candidate-familyTree.js> <candidate-FTPersonNew.js> <FTPerson.js> <ftPrivacy.js> <FTPictures.js>
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const files = process.argv.slice(2);
assert.equal(files.length, 7, 'Supply seven source paths in the order shown above');
const [oldServer, oldClient, newServer, newClient, existingClient, privacySource, sharedSource] = files.map(file => fs.readFileSync(file, 'utf8'));
const tests = [];
let failures = 0;
async function test(name, work) {
    try {
        await work();
        tests.push(`PASS ${name}`);
    } catch (err) {
        failures++;
        tests.push(`FAIL ${name}: ${err.stack}`);
    }
}
const TREE = 'FT-TEST1234';
const OTHER_TREE = 'FT-OTHER123';
const PERSON = 900001;
const USER = 900002;
const IMAGE = { buffer: Buffer.from('synthetic-not-a-real-image'), originalname: 'synthetic.png', mimetype: 'image/png' };
function image(id, type, order, key) {
    return { ImageID: id, PersonID: PERSON, ImageType: type, SortOrder: order, StorageKey: key, ApproxAge: null, ImageDate: null, Caption: null };
}
const PROFILE = image(11, 'Profile', 0, `${PERSON}.jpg`);
function createRouter() {
    const registrations = [];
    const router = { registrations };
    for (const method of ['get', 'post', 'put', 'delete', 'patch', 'use']) {
        router[method] = (path, ...handlers) => registrations.push({ method, path, handlers });
    }
    return router;
}
function evalModule(code, modules, label) {
    const module = { exports: {} };
    vm.runInNewContext(code, {
        module, exports: module.exports,
        require(name) {
            assert(Object.hasOwn(modules, name), `Unexpected import ${name}`);
            return modules[name];
        },
        console: { error() {}, warn() {}, log() {} },
        Buffer,
        process: { env: {} }
    }, { filename: label });
    return module.exports;
}
function environment(serverSource, options = {}) {
    const state = {
        images: (options.images || []).map(row => ({ ...row })),
        objects: new Set(options.objects || []),
        writes: [], deletes: [], sql: [], activity: [], inserts: [], updates: [], dbDeletes: [], copies: [], signs: [],
        payloads: new Map((options.objects || []).map(key => [key, `contents:${key}`])),
        optimized: 0, heads: 0, begun: 0, committed: 0, rolledBack: 0,
        released: 0, parsed: 0, notificationCalls: 0
    };
    const knownTree = { FamilyTreeID: 41, FamilyTreeCode: TREE, MergedIntoFamilyTreeID: null };
    const otherTree = { FamilyTreeID: 42, FamilyTreeCode: OTHER_TREE, MergedIntoFamilyTreeID: null };
    const member = options.member !== false;
    const exactPerson = options.exactPerson !== false;
    const admin = options.admin === true;
    const validTree = val => val === TREE ? knownTree : val === OTHER_TREE ? otherTree : null;
    const fakeConnection = {
        async beginTransaction() { state.begun++; },
        async commit() { state.committed++; },
        async rollback() { state.rolledBack++; },
        release() { state.released++; },
        async query(sql, params = []) {
            const q = String(sql).replace(/\s+/g, ' ').trim();
            state.sql.push({ q, params });
            if (q.startsWith('SELECT') && q.includes('JOIN FTFamilyTreeUserT u')) {
                if (q.includes('WHERE ft.FamilyTreeCode=?')) {
                    const t = validTree(params[0]);
                    return [member && t && t.FamilyTreeID === 41 ? [t] : []];
                }
                return [member && params[0] === 41 ? [knownTree] : []];
            }
            if (q.startsWith('SELECT') && q.includes('FROM FamilyTreeT') && q.includes('WHERE FamilyTreeCode=?')) {
                const t = validTree(params[0]);
                return [t ? [t] : []];
            }
            if (q.startsWith('SELECT') && q.includes('FROM FamilyTreeT') && q.includes('WHERE FamilyTreeID=?')) {
                const t = params[0] === 41 ? knownTree : params[0] === 42 ? otherTree : null;
                return [t ? [t] : []];
            }
            if (q.startsWith('SELECT') && q.includes('FROM FTFamilyTreeUserT')) {
                return [member && params[0] === 41 ? [{ FamilyTreeUserID: 1 }] : []];
            }
            if (q.startsWith('SELECT') && q.includes('FROM FTFamilyTreePersonT')) {
                return [exactPerson ? [{ n: 1 }] : []];
            }
            if (q.startsWith('SELECT PersonID,IsPrivate FROM FTPersonPrivacyT')) {
                return [[{ PersonID: PERSON, IsPrivate: options.private ? 1 : 0 }]];
            }
            if (q.startsWith('SELECT 1 AS yes FROM FTPrivacyUnlockT')) {
                return [options.unlocked ? [{ yes: 1 }] : []];
            }
            if (q.startsWith('SELECT PersonID FROM FTPersonPrivacyT WHERE IsPrivate=1')) {
                return [options.private ? [{ PersonID: PERSON }] : []];
            }
            if (q.startsWith('SELECT') && q.includes('FROM FTImageT')) {
                if (options.readFailure) throw new Error('SYNTHETIC_INTERNAL_DB_ERROR');
                let rows = state.images.map(x => ({ ...x }));
                if (q.includes('WHERE ImageID=? AND PersonID=?')) {
                    rows = rows.filter(x => x.ImageID === params[0] && x.PersonID === params[1]);
                } else if (q.includes('WHERE PersonID=?')) {
                    rows = rows.filter(x => x.PersonID === params[0]);
                }
                if (q.includes('ImageID IN (')) rows = rows.filter(x => params.slice(1).includes(x.ImageID));
                if (q.includes("ImageType='Profile'")) rows = rows.filter(x => x.ImageType === 'Profile').slice(0, 1);
                if (q.includes("ImageType IN ('Profile', 'Life')")) {
                    assert.equal(params.length, 3); assert.equal(params[1], params[2]);
                    rows = rows.filter(x => ['Profile', 'Life'].includes(x.ImageType));
                    if (params[1] !== null) rows = rows.filter(x => x.ImageType === params[1]);
                }
                if (q.includes('ORDER BY SortOrder, ImageID')) rows.sort((a,b) => a.SortOrder - b.SortOrder || a.ImageID - b.ImageID);
                return [rows];
            }
            if (q.startsWith('DELETE FROM FTImageT')) {
                assert(q.includes('WHERE PersonID=?') && q.includes('ImageID IN ('));
                state.dbDeletes.push([...params]);
                const count = state.images.length;
                state.images = state.images.filter(x => !(x.PersonID === params[0] && params.slice(1).includes(x.ImageID)));
                return [{ affectedRows: count - state.images.length }];
            }
            if (q.startsWith('INSERT INTO FTImageT')) {
                state.inserts.push([...params]);
                // Candidate uses a single explicit parameter list for both modes.
                if (params.length === 9) {
                    state.images.push({ ImageID: 500, PersonID: params[0], ImageType: params[1], ApproxAge: params[2], ImageDate: params[3], StorageKey: params[4], OriginalFileName: params[5], Caption: params[6], SortOrder: params[7] });
                }
                return [{ insertId: 500 }];
            }
            if (q.startsWith('UPDATE FTImageT')) {
                state.updates.push([...params]);
                const row = state.images.find(x => x.ImageID === params.at(-1));
                assert(row, 'Expected existing image row');
                if (q.includes("SET ImageType='Life'")) {
                    row.ImageType = 'Life'; row.SortOrder = params[0]; row.StorageKey = params[1];
                } else if (q.includes("SET ImageType='Profile'")) {
                    row.ImageType = 'Profile'; row.SortOrder = 0; row.StorageKey = params[0];
                } else {
                    row.StorageKey = params[0]; row.OriginalFileName = params[1];
                    if (q.includes("ApproxAge=?, ImageDate=?, Caption=?")) {
                        row.ApproxAge = params[2]; row.ImageDate = params[3]; row.Caption = params[4];
                    }
                }
                return [{ affectedRows: 1 }];
            }
            if (q.startsWith('INSERT INTO FTFamilyTreeActivityT')) {
                state.activity.push([...params]);
                return [{ insertId: 501 }];
            }
            if (q.startsWith('UPDATE FamilyTreeT') || q.startsWith('UPDATE FTFamilyTreeUserT')) return [{ affectedRows: 1 }];
            // Suppress mock notification scheduling after exercising real activity recording.
            if (q.startsWith('SELECT * FROM FTPersonT WHERE PersonID=')) return [[]];
            throw new Error(`Unrecognized mock SQL: ${q}`);
        }
    };
    const pool = { getConnection: async () => fakeConnection, query: (...args) => fakeConnection.query(...args) };
    const marked = new WeakSet();
    const modules = {
        express: { Router: createRouter },
        crypto,
        '../dbConnection': { pool },
        '../services/notificationService': { async sendNotification() { state.notificationCalls++; } },
        '../services/administratorAccess': { async isVerifiedAdministrator() { return admin; } },
        '../services/stage6ExpectedClientError': {
            markExpectedClientError(error) { marked.add(error); return error; },
            isExpectedClientError(error) { return marked.has(error); }
        },
        '../middleware/auth': function auth(req, res, next) { return next(); },
        '../r2Storage': {
            async optimizeFamilyTreeImage(buffer) { state.optimized++; assert(Buffer.isBuffer(buffer)); return Buffer.from('optimized'); },
            async putImage(key, buffer) { assert.equal(buffer.toString(), 'optimized'); state.writes.push(key); state.objects.add(key); state.payloads.set(key, 'optimized'); },
            async deleteImage(key) { state.deletes.push(key); state.objects.delete(key); state.payloads.delete(key); },
            async copyImage(source, destination) { assert(state.objects.has(source), 'Missing mock source'); state.copies.push([source, destination]); state.objects.add(destination); state.payloads.set(destination, state.payloads.get(source)); },
            async imageExists(key) { state.heads++; if (options.headFailure) throw new Error('SYNTHETIC_INTERNAL_STORAGE_ERROR'); return state.objects.has(key); },
            async getSignedImageUrl(key) { state.signs.push(key); if (options.signFailure) throw new Error('SYNTHETIC_INTERNAL_SIGN_ERROR'); return `https://example.invalid/${key}`; }
        }
    };
    function multer() {
        return {
            single(field) {
                const parser = (req, res, next) => {
                    state.parsed++;
                    req.body = req._mockFields;
                    req.file = req._mockFileField === field ? req._mockFile : undefined;
                    return next();
                };
                parser.mockField = field;
                return parser;
            }
        };
    }
    multer.memoryStorage = () => ({});
    multer.MulterError = class extends Error {};
    modules.multer = multer;
    const privacy = evalModule(privacySource, modules, 'actual-ftPrivacy.js');
    modules['./ftPrivacy'] = privacy;
    const router = evalModule(serverSource, modules, 'actual-familyTree.js');
    const routes = router.registrations;
    const find = (name, method = 'post') => routes.find(x => x.method === method && x.path === `/persons/:id/${name}`);
    async function request({ endpoint = 'pictures', method = 'POST', query = TREE, queryType, body = { familyTreeCode: TREE }, file = IMAGE, field = 'picture', usePrivacy = true, headers = {}, imageID } = {}) {
        const route = find(endpoint, method.toLowerCase());
        assert(route, `Missing endpoint ${method} ${endpoint}`);
        const multipart = method === 'POST' && route.handlers.some(handler => handler.mockField);
        const req = {
            method, path: `/persons/${PERSON}/${endpoint.replace(':imageID', String(imageID))}`, params: { id: String(PERSON), imageID: String(imageID) },
            user: { userId: USER }, query: query === null ? {} : { familyTreeCode: query }, headers,
            body: method === 'GET' || (multipart && usePrivacy) ? undefined : body, _mockFields: body, _mockFile: file, _mockFileField: field
        };
        if (queryType !== undefined) req.query.imageType = queryType;
        let finish;
        const done = new Promise(resolve => { finish = resolve; });
        const res = { statusCode: 200, status(n) { this.statusCode = n; return this; }, json(data) { finish({ status: this.statusCode, data }); return this; }, send(data) { return this.json(data); } };
        const run = i => i < route.handlers.length ? route.handlers[i](req, res, () => run(i + 1)) : undefined;
        if (usePrivacy) await privacy.protection(req, res, () => run(0));
        else await run(0);
        let timeout;
        try {
            return await Promise.race([done, new Promise((_, reject) => { timeout = setTimeout(() => reject(new Error('No response from handler')), 1500); })]);
        } finally { clearTimeout(timeout); }
    }
    return { state, routes, find, request };
}
function noMutation(e) {
    assert.equal(e.state.optimized, 0);
    assert.equal(e.state.writes.length, 0);
    assert.equal(e.state.inserts.length, 0);
    assert.equal(e.state.updates.length, 0);
    assert.equal(e.state.deletes.length, 0);
    assert.equal(e.state.activity.length, 0);
    assert.equal(e.state.dbDeletes.length, 0);
    assert.equal(e.state.copies.length, 0);
}
const profileBody = extra => ({ familyTreeCode: TREE, pictureMode: 'profile', ...extra });
const countFive = [PROFILE, ...[1, 2, 3, 4].map(n => image(11 + n, 'Life', n, `${PERSON}_${n}.jpg`))];
function browser(source, { existing = false, outcomes = [201], confirmAnswer = false, selectFile = true } = {}) {
    const nodes = new Map();
    const callbacks = {};
    const requests = [];
    const prompts = [];
    const node = id => {
        if (!nodes.has(id)) nodes.set(id, {
            files: [], value: '', textContent: '', style: {}, dataset: {},
            classList: { add() {}, remove() {}, toggle() {} }, removeAttribute() {},
            querySelectorAll() { return []; }
        });
        return nodes.get(id);
    };
    const code = 'FT-A&B +#'; // deliberately exercises percent-encoding
    class FakeFormData {
        constructor() { this.fields = {}; }
        append(key, value) { this.fields[key] = value; }
    }
    const document = { getElementById: node, querySelectorAll() { return []; }, addEventListener(name, cb) { callbacks[name] = cb; } };
    const location = { hostname: 'localhost', port: '8080', origin: 'http://localhost:8080', search: `?PersonID=${PERSON}&familyTreeCode=${encodeURIComponent(code)}` };
    class FakeURL extends URL { static createObjectURL() { return 'blob:synthetic'; } }
    const ctx = vm.createContext({
        window: { location, addEventListener() {} }, location, document,
        sessionStorage: { getItem: () => code, setItem() {} }, localStorage: { getItem: () => 'synthetic-test-token' },
        FormData: FakeFormData, URL: FakeURL, URLSearchParams,
        fetch: async (url, options) => {
            requests.push({ url, options });
            const outcome = outcomes[requests.length - 1];
            assert(outcome, 'Unexpected request');
            const status = typeof outcome === 'number' ? outcome : outcome.status;
            const data = typeof outcome === 'object' ? outcome.data : { message: 'simulated denial' };
            return { status, ok: status >= 200 && status < 300, json: async () => data };

        },
        confirm(message) { prompts.push(message); return confirmAnswer; },
        console
    });
    vm.runInContext(sharedSource, ctx, { filename: 'actual-FTPictures.js' });
    vm.runInContext(source, ctx, { filename: existing ? 'actual-FTPerson.js' : 'actual-FTPersonNew.js' });
    const fileNode = node(existing ? 'newPictureFile' : 'profileImage');
    fileNode.files = selectFile ? [IMAGE] : [];
    if (existing) {
        node('newPictureAge').value = '20';
        node('newPictureDate').value = '2000-01-01';
        node('newPictureCaption').value = 'synthetic caption';
        // Only image reload is stubbed, to isolate the upload request itself.
        vm.runInContext('loadImages = async () => {};', ctx);
    } else {
        callbacks.DOMContentLoaded();
        vm.runInContext(`personID = ${PERSON}; code = ${JSON.stringify(code)};`, ctx);
    }
    return { code, node, requests, prompts, async click() {
        if (existing) await vm.runInContext('saveNewPicture()', ctx);
        else { await node('uploadProfileBtn').onclick(); await new Promise(resolve => setImmediate(resolve)); }
    } };
}
function assertRequest(b, index, mode) {
    const { url, options } = b.requests[index];
    const parsed = new URL(url);
    assert.equal(parsed.pathname, `/familytree/persons/${PERSON}/pictures`);
    assert.equal(parsed.searchParams.get('familyTreeCode'), b.code);
    assert.equal(options.method, 'POST');
    assert.equal(options.headers.Authorization, 'Bearer synthetic-test-token');
    assert.equal(options.headers['Content-Type'], undefined);
    assert.equal(options.body.fields.picture, IMAGE);
    assert.equal(options.body.fields.familyTreeCode, b.code);
    assert.equal(options.body.fields.pictureMode, mode);
}
function pictureBrowser(source, outcomes) {
    const nodes = new Map();
    const requests = [];
    function element(tag) {
        const classes = new Set();
        let html = '';
        const result = {
            tag, children: [], dataset: {}, textContent: '', style: {},
            setAttribute(name, value) { this[name] = value; },
            querySelector(tag) { return this.children.find(child => child.tag === tag); },
            classList: { add: (...n) => n.forEach(x => classes.add(x)), remove: (...n) => n.forEach(x => classes.delete(x)), contains: n => classes.has(n) },
            append(...values) { this.children.push(...values); }, appendChild(value) { this.children.push(value); },
            removeAttribute(name) { if (name === 'data-image-id') delete this.dataset.imageId; else delete this[name]; }
        };
        Object.defineProperty(result, 'innerHTML', { get() { return html; }, set(value) { html = value; this.children = []; } });
        return result;
    }
    const node = id => { if (!nodes.has(id)) nodes.set(id, element(id)); return nodes.get(id); };
    const code = 'FT-A&B +#';
    const location = { hostname: 'localhost', port: '8080', origin: 'http://localhost:8080', search: `?PersonID=${PERSON}&familyTreeCode=${encodeURIComponent(code)}` };
    const document = { getElementById: node, createElement: element, addEventListener() {} };
    const ctx = vm.createContext({
        window: { location, addEventListener() {} }, location, document, URL, URLSearchParams,
        sessionStorage: { getItem: () => code }, localStorage: { getItem: () => 'synthetic-test-token' }, console,
        fetch: async (url, options) => {
            requests.push({url, options}); const outcome = outcomes[requests.length - 1]; assert(outcome);
            if (outcome.networkError) throw new Error('Synthetic network failure');
            return { status: outcome.status, ok: outcome.status >= 200 && outcome.status < 300, json: async () => outcome.data };
        }
    });
    vm.runInContext(sharedSource, ctx, { filename: 'actual-FTPictures.js' });
    vm.runInContext(source, ctx, { filename: 'actual-FTPerson.js' });
    return { requests, code, node, load: () => vm.runInContext('loadImages()', ctx), state: () => JSON.parse(vm.runInContext('JSON.stringify({currentProfile,currentLifeImages})', ctx)) };
}
const sampleLife = { ...image(12, 'Life', 1, `${PERSON}_1.jpg`), ApproxAge: 20, ImageDate: '2000-01-01', Caption: 'synthetic life caption' };
const displayRows = [PROFILE, sampleLife].map(({StorageKey, ...row}) => ({...row, url: `https://example.invalid/${StorageKey}`}));
(async () => {
    await test('Original frontend sends old POST with no URL tree code; actual privacy middleware denies before multipart', async () => {
        const b = browser(oldClient);
        await b.click();
        const originalUrl = new URL(b.requests[0].url);
        assert.equal(originalUrl.pathname, `/familytree/persons/${PERSON}/profile-image`);
        assert.equal(originalUrl.searchParams.has('familyTreeCode'), false);
        const e = environment(oldServer);
        const r = await e.request({ endpoint: 'profile-image', query: null, body: { familyTreeCode: TREE }, field: 'profileImage' });
        assert.equal(r.status, 403);
        assert.equal(r.data.message, 'You are not authorized for this Family Tree.');
        assert.equal(e.state.parsed, 0); noMutation(e);
    });
    await test('New browser handler sends shared POST, matching encoded tree code, picture field and explicit profile mode', async () => {
        const b = browser(newClient);
        await b.click(); assert.equal(b.requests.length, 1); assertRequest(b, 0, 'profile');
        assert.equal(b.requests[0].options.body.fields.replaceProfile, undefined);
        assert.equal(b.requests[0].options.body.fields.approxAge, '');
        assert.equal(b.requests[0].options.body.fields.imageDate, '');
        assert.equal(b.requests[0].options.body.fields.caption, '');
        assert.equal(b.node('profileStatus').textContent, 'Profile picture saved.');
        assert.equal(b.node('profilePreview').src, 'blob:synthetic');
    });
    await test('Existing browser handler continues default shared POST and image metadata', async () => {
        const b = browser(existingClient, { existing: true }); await b.click();
        assertRequest(b, 0, undefined);
        assert.equal(b.requests[0].options.body.fields.approxAge, '20');
        assert.equal(b.requests[0].options.body.fields.imageDate, '2000-01-01');
        assert.equal(b.requests[0].options.body.fields.caption, 'synthetic caption');
        assert.equal(b.node('pictureStatus').textContent, 'Picture Was Saved');
    });
    await test('New browser cancels conflict without second request', async () => {
        const b = browser(newClient, { outcomes: [{ status: 409, data: { requiresConfirmation: true } }] }); await b.click();
        assert.equal(b.prompts.length, 1); assert.equal(b.requests.length, 1);
        assert.equal(b.node('profileStatus').textContent, 'Picture was not replaced.');
    });
    await test('New browser confirms once and retries only with explicit replacement flag', async () => {
        const b = browser(newClient, { outcomes: [{ status: 409, data: { requiresConfirmation: true } }, 201], confirmAnswer: true }); await b.click();
        assert.equal(b.prompts.length, 1); assert.equal(b.requests.length, 2);
        assertRequest(b, 0, 'profile'); assertRequest(b, 1, 'profile');
        assert.equal(b.requests[1].options.body.fields.replaceProfile, '1');
    });
    await test('New browser displays 403 and does not retry', async () => {
        const b = browser(newClient, { outcomes: [403] }); await b.click();
        assert.equal(b.requests.length, 1); assert.equal(b.prompts.length, 0);
        assert.equal(b.node('profileStatus').textContent, 'simulated denial');
    });
    await test('New browser with no selected file sends no request', async () => {
        const b = browser(newClient, { selectFile: false }); await b.click();
        assert.equal(b.requests.length, 0); assert.equal(b.node('profileStatus').textContent, 'Select a picture.');
    });
    await test('New profile through actual privacy and route logic: one insert, one image, one audit record, 201', async () => {
        const e = environment(newServer); const r = await e.request({ body: profileBody() });
        assert.equal(r.status, 201); assert.equal(r.data.ImageID, 500); assert.equal(r.data.StorageKey, `${PERSON}.jpg`);
        assert.equal(r.data.ImageType, 'Profile'); assert.equal(r.data.SortOrder, 0);
        assert.equal(e.state.parsed, 1); assert.equal(e.state.writes.length, 1); assert.equal(e.state.inserts.length, 1);
        assert.deepEqual(e.state.inserts[0], [PERSON, 'Profile', null, null, `${PERSON}.jpg`, 'synthetic.png', null, 0, USER]);
        assert.equal(e.state.activity.length, 1); assert.equal(e.state.activity[0][7], 'Saved profile image'); assert.equal(e.state.committed, 1);
    });
    await test('Default first picture retains metadata and response fields', async () => {
        const e = environment(newServer); const r = await e.request({ body: { familyTreeCode: TREE, approxAge: '20', imageDate: '2000-01-01', caption: 'synthetic caption' } });
        assert.equal(r.status, 201); assert.equal(r.data.ImageType, 'Profile'); assert.equal(r.data.SortOrder, 0);
        assert.deepEqual(e.state.inserts[0], [PERSON, 'Profile', 20, '2000-01-01', `${PERSON}.jpg`, 'synthetic.png', 'synthetic caption', 0, USER]);
    });
    await test('Default add with existing profile uses first free life slot and preserves metadata', async () => {
        const e = environment(newServer, { images: [PROFILE, image(13, 'Life', 2, `${PERSON}_2.jpg`)], objects: [`${PERSON}.jpg`, `${PERSON}_2.jpg`] });
        const r = await e.request({ body: { familyTreeCode: TREE, approxAge: '30', caption: 'life' } });
        assert.equal(r.status, 201); assert.equal(r.data.ImageType, 'Life'); assert.equal(r.data.SortOrder, 1); assert.equal(r.data.StorageKey, `${PERSON}_1.jpg`);
        assert.equal(e.state.inserts[0][2], 30); assert.equal(e.state.inserts[0][6], 'life');
    });
    await test('Default add at five-picture limit returns 400 before writing', async () => {
        const e = environment(newServer, { images: countFive }); const r = await e.request();
        assert.equal(r.status, 400); noMutation(e);
    });
    await test('Profile conflict with existing row returns 409 and no mutation', async () => {
        const e = environment(newServer, { images: [PROFILE], objects: [`${PERSON}.jpg`] });
        const r = await e.request({ body: profileBody() }); assert.equal(r.status, 409); assert.equal(r.data.requiresConfirmation, true); noMutation(e);
    });
    await test('Explicit profile replacement at capacity updates same row, preserves metadata and no new slot', async () => {
        const e = environment(newServer, { images: [{ ...PROFILE, ApproxAge: 42, Caption: 'old' }, ...countFive.slice(1)], objects: [`${PERSON}.jpg`] });
        const r = await e.request({ body: profileBody({ replaceProfile: '1' }) });
        assert.equal(r.status, 201); assert.equal(r.data.ImageID, 11); assert.equal(e.state.inserts.length, 0);
        assert.deepEqual(e.state.updates[0], [`${PERSON}.jpg`, 'synthetic.png', 42, null, 'old', USER, 11]);
        assert.equal(e.state.images.length, 5); assert.equal(e.state.images[0].ApproxAge, 42); assert.equal(e.state.images[0].Caption, 'old');
        assert.equal(e.state.deletes.length, 0);
    });
    await test('Legacy profile storage key cleanup retained for confirmed replacement (mock only)', async () => {
        const e = environment(newServer, { images: [image(11, 'Profile', 0, 'legacy-test-key.jpg')], objects: ['legacy-test-key.jpg'] });
        const r = await e.request({ body: profileBody({ replaceProfile: '1' }) });
        assert.equal(r.status, 201); assert.deepEqual(e.state.deletes, ['legacy-test-key.jpg']);
    });
    await test('Profile mode refuses existing storage-only key without offering confirmation', async () => {
        const e = environment(newServer, { objects: [`${PERSON}.jpg`] });
        const r = await e.request({ body: profileBody() }); assert.equal(r.status, 409); assert.equal(r.data.requiresConfirmation, undefined); noMutation(e);
    });
    await test('Default add refuses occupied storage key instead of overwriting (new protective check)', async () => {
        const e = environment(newServer, { objects: [`${PERSON}.jpg`] }); const r = await e.request();
        assert.equal(r.status, 409); noMutation(e);
    });
    await test('Default add refuses occupied free life slot key', async () => {
        const e = environment(newServer, { images: [PROFILE], objects: [`${PERSON}.jpg`, `${PERSON}_1.jpg`] });
        const r = await e.request(); assert.equal(r.status, 409); noMutation(e);
    });
    await test('Default add cannot use replaceProfile to override occupied key', async () => {
        const e = environment(newServer, { objects: [`${PERSON}.jpg`] });
        const r = await e.request({ body: { familyTreeCode: TREE, replaceProfile: '1' } }); assert.equal(r.status, 409); noMutation(e);
    });
    await test('Query/body tree mismatch rejected before transaction or storage', async () => {
        const e = environment(newServer); const r = await e.request({ body: profileBody({ familyTreeCode: OTHER_TREE }) });
        assert.equal(r.status, 400); assert.equal(e.state.begun, 0); noMutation(e);
    });
    await test('Canonical case and whitespace equivalence is accepted consistently', async () => {
        const e = environment(newServer); const r = await e.request({ query: TREE.toLowerCase(), body: profileBody({ familyTreeCode: ` ${TREE} ` }) });
        assert.equal(r.status, 201); assert.equal(e.state.writes.length, 1);
    });
    await test('Repeated URL tree field rejected even if outer privacy could accept it', async () => {
        const e = environment(newServer); const r = await e.request({ query: [TREE], body: profileBody(), usePrivacy: false });
        assert.equal(r.status, 400); noMutation(e);
    });
    await test('Missing query denied by actual privacy middleware before parser', async () => {
        const e = environment(newServer); const r = await e.request({ query: null, body: profileBody() });
        assert.equal(r.status, 403); assert.equal(e.state.parsed, 0); noMutation(e);
    });
    await test('Nonmember tree denied by actual privacy middleware', async () => {
        const e = environment(newServer, { member: false }); const r = await e.request({ body: profileBody() });
        assert.equal(r.status, 403); assert.equal(e.state.parsed, 0); noMutation(e);
    });
    await test('Mismatched person/tree denied by actual privacy middleware', async () => {
        const e = environment(newServer, { exactPerson: false }); const r = await e.request({ body: profileBody() });
        assert.equal(r.status, 404); assert.equal(e.state.parsed, 0); noMutation(e);
    });
    await test('Private locked person denied by actual privacy middleware', async () => {
        const e = environment(newServer, { private: true }); const r = await e.request({ body: profileBody() });
        assert.equal(r.status, 423); assert.equal(r.data.code, 'PRIVATE_LOCKED'); assert.equal(e.state.parsed, 0); noMutation(e);
    });
    await test('Private person with accepted page-token lookup is allowed in mock', async () => {
        const e = environment(newServer, { private: true, unlocked: true });
        const r = await e.request({ body: profileBody(), headers: { 'x-ft-page-token': 'a'.repeat(64) } });
        assert.equal(r.status, 201); assert.equal(e.state.writes.length, 1);
    });
    await test('Verified-admin permission branch retained in mock', async () => {
        const e = environment(newServer, { private: true, member: false, admin: true });
        const r = await e.request({ body: profileBody() }); assert.equal(r.status, 201);
    });
    await test('Backend independently denies nonmember if direct route tested without outer privacy', async () => {
        const e = environment(newServer, { member: false }); const r = await e.request({ body: profileBody(), usePrivacy: false });
        assert.equal(r.status, 403); assert.equal(e.state.rolledBack, 1); noMutation(e);
    });
    await test('Backend independently denies wrong person if direct route tested without outer privacy', async () => {
        const e = environment(newServer, { exactPerson: false }); const r = await e.request({ body: profileBody(), usePrivacy: false });
        assert.equal(r.status, 404); assert.equal(e.state.rolledBack, 1); noMutation(e);
    });
    await test('Invalid mode rejected before storage', async () => {
        const e = environment(newServer); const r = await e.request({ body: profileBody({ pictureMode: 'unsupported' }) });
        assert.equal(r.status, 400); noMutation(e);
    });
    await test('Missing file rejected before storage', async () => {
        const e = environment(newServer); const r = await e.request({ body: profileBody(), file: null });
        assert.equal(r.status, 400); noMutation(e);
    });
    await test('Unexpected R2 existence-check failure is generic 500, no write', async () => {
        const e = environment(newServer, { headFailure: true }); const r = await e.request({ body: profileBody() });
        assert.equal(r.status, 500); assert.equal(r.data.message, 'Internal Server Error'); noMutation(e);
    });
    await test('Orphaned profile storage key cannot be overwritten even with replacement flag', async () => {
        const e = environment(newServer, { objects: [`${PERSON}.jpg`] });
        const r = await e.request({ body: profileBody({ replaceProfile: '1' }) });
        assert.equal(r.status, 409); assert.equal(r.data.requiresConfirmation, undefined); noMutation(e);
    });
    await test('Existing legacy profile row cannot authorize replacement of a different occupied canonical key', async () => {
        const e = environment(newServer, { images: [image(11, 'Profile', 0, 'legacy-test.jpg')], objects: ['legacy-test.jpg', `${PERSON}.jpg`] });
        const r = await e.request({ body: profileBody({ replaceProfile: '1' }) });
        assert.equal(r.status, 409); assert.equal(r.data.requiresConfirmation, undefined); noMutation(e);
    });
    await test('Browser does not prompt or retry a nonreplaceable storage conflict', async () => {
        const b = browser(newClient, { outcomes: [{ status: 409, data: { message: 'Occupied key' } }], confirmAnswer: true });
        await b.click(); assert.equal(b.requests.length, 1); assert.equal(b.prompts.length, 0);
        assert.equal(b.node('profileStatus').textContent, 'Occupied key');
    });
    await test('Explicit life mode without a profile retains legacy life-only capability and metadata', async () => {
        const e = environment(newServer); const r = await e.request({ body: { familyTreeCode: TREE, pictureMode: 'life', approxAge: '21', caption: 'life only' } });
        assert.equal(r.status, 201); assert.equal(r.data.ImageType, 'Life'); assert.equal(r.data.SortOrder, 1);
        assert.equal(e.state.inserts[0][2], 21); assert.equal(e.state.inserts[0][6], 'life only'); assert.equal(e.state.activity[0][7], 'Saved life-stage image 1');
    });
    await test('Explicit life mode cannot exceed four life pictures even when no profile exists', async () => {
        const e = environment(newServer, { images: countFive.slice(1) });
        const r = await e.request({ body: { familyTreeCode: TREE, pictureMode: 'life' } }); assert.equal(r.status, 400); noMutation(e);
    });
    await test('Life mode uses the same orphan-key protection', async () => {
        const e = environment(newServer, { objects: [`${PERSON}_1.jpg`] });
        const r = await e.request({ body: { familyTreeCode: TREE, pictureMode: 'life', replaceProfile: '1' } }); assert.equal(r.status, 409); noMutation(e);
    });
    await test('Unified GET returns profile and life in slot order, signed URL, no internal storage metadata or writes', async () => {
        const other = { ...image(88, 'Profile', 0, 'other.jpg'), PersonID: PERSON + 1 };
        const e = environment(newServer, { images: [sampleLife, other, PROFILE], objects: [`${PERSON}.jpg`, `${PERSON}_1.jpg`, 'other.jpg'] });
        const r = await e.request({ method: 'GET' }); assert.equal(r.status, 200);
        assert.deepEqual(Array.from(r.data.images, x => x.ImageID), [11,12]);
        assert.equal(r.data.images[1].Caption, sampleLife.Caption); assert.equal(r.data.images[1].ApproxAge, 20);
        assert.equal(r.data.images[1].ImageDate, '2000-01-01');
        assert(r.data.images.every(x => x.PersonID === PERSON && !('StorageKey' in x) && !('OriginalFileName' in x) && x.url.startsWith('https://example.invalid/')));
        assert.deepEqual(e.state.signs, [`${PERSON}.jpg`, `${PERSON}_1.jpg`]);
        assert.equal(e.state.sql.filter(x => x.q.includes('FROM FTImageT')).length, 1); noMutation(e);
    });
    await test('Unified GET filters profile/life and accepts case-insensitive type', async () => {
        for (const [queryType,expected] of [['profile',11],['LIFE',12]]) {
            const e = environment(newServer,{images:[PROFILE,sampleLife]}); const r = await e.request({method:'GET',queryType});
            assert.equal(r.status,200); assert.deepEqual(Array.from(r.data.images,x=>x.ImageID),[expected]); assert.equal(e.state.signs.length,1); noMutation(e);
        }
    });
    await test('Unified GET returns empty images list for a person without pictures or without the requested type', async () => {
        for (const [images,queryType] of [[[],undefined],[[sampleLife],'Profile']]) {
            const e = environment(newServer,{images}); const r = await e.request({method:'GET',queryType});
            assert.equal(r.status,200); assert.equal(r.data.images.length,0); assert.equal(e.state.signs.length,0); noMutation(e);
        }
    });
    await test('Unified GET rejects invalid or repeated type filter before image query or signing', async () => {
        for (const queryType of ['Other',['Profile','Life'],'']) {
            const e=environment(newServer,{images:[PROFILE]}); const r=await e.request({method:'GET',queryType});
            assert.equal(r.status,400); assert.equal(e.state.signs.length,0); assert.equal(e.state.sql.filter(x=>x.q.includes('FROM FTImageT')).length,0); noMutation(e);
        }
    });
    await test('Unified GET rejects invalid Tree and nonmember/person mismatch without signing', async () => {
        for (const [opts,req,status] of [[{member:false},{},403],[{exactPerson:false},{},404],[{},{query:null},403],[{},{query:[TREE],usePrivacy:false},400],[{exactPerson:false},{usePrivacy:false},404],[{member:false},{usePrivacy:false},403]]) {
            const e=environment(newServer,{images:[PROFILE],...opts}); const r=await e.request({method:'GET',...req});
            assert.equal(r.status,status); assert.equal(e.state.signs.length,0); noMutation(e);
        }
    });
    await test('Unified GET private-locked denial returns no signed URLs', async () => {
        const e=environment(newServer,{private:true,images:[PROFILE]}); const r=await e.request({method:'GET'});
        assert.equal(r.status,423); assert.equal(r.data.code,'PRIVATE_LOCKED'); assert.equal(e.state.signs.length,0); noMutation(e);
    });
    await test('Unified GET authorized private person retains full image data through actual privacy response filter', async () => {
        const e=environment(newServer,{private:true,unlocked:true,images:[PROFILE,sampleLife]});
        const r=await e.request({method:'GET',headers:{'x-ft-page-token':'a'.repeat(64)}});
        assert.equal(r.status,200); assert.equal(r.data.images.length,2); assert(r.data.images.every(x=>x.url && x.ImageID)); assert.equal(e.state.signs.length,2); noMutation(e);
    });
    await test('Unified GET centrally verified administrator retains access in mock', async () => {
        const e=environment(newServer,{private:true,member:false,admin:true,images:[PROFILE]}); const r=await e.request({method:'GET'});
        assert.equal(r.status,200); assert.equal(r.data.images[0].ImageID,11); assert.equal(e.state.signs.length,1); noMutation(e);
    });
    await test('Unified GET unexpected DB or signing error remains sanitized', async () => {
        for (const opts of [{readFailure:true},{signFailure:true}]) {
            const e=environment(newServer,{images:[PROFILE],...opts}); const r=await e.request({method:'GET'});
            assert.equal(r.status,500); assert.equal(r.data.message,'Internal Server Error'); assert.equal(r.data.images,undefined); noMutation(e);
        }
    });
    await test('Actual existing-person client loads profile and life pictures in one authorized GET, preserves four slots and metadata', async () => {
        const b=pictureBrowser(existingClient,[{status:200,data:{images:displayRows}}]); await b.load();
        assert.equal(b.requests.length,1); const req=b.requests[0]; const url=new URL(req.url);
        assert.equal(url.pathname,`/familytree/persons/${PERSON}/pictures`); assert.equal(url.searchParams.get('familyTreeCode'),b.code);
        assert.equal(req.options.headers.Authorization,'Bearer synthetic-test-token'); assert.equal(req.options.headers['Content-Type'],undefined);
        assert.equal(b.node('profileImage').dataset.imageId,11); assert.equal(b.node('profileImage').src,displayRows[0].url); assert.equal(typeof b.node('profileImage').oncontextmenu,'function');
        const cards=b.node('lifeStrip').children; assert.equal(cards.length,4); assert.equal(cards[0].children[0].dataset.imageId,12); assert.equal(cards[0].children[1].textContent,sampleLife.Caption);
        assert.match(cards[0].children[2].textContent,/Approx. age 20/); assert.match(cards[0].children[2].textContent,/01\/01\/2000/);
        assert(cards.slice(1).every(x=>x.innerHTML.includes('Not entered'))); assert.equal(b.state().currentLifeImages.length,1);
    });
    await test('Existing-person client displays placeholder for empty collection and no-profile with life pictures', async () => {
        for (const rows of [[],displayRows.slice(1)]) {
            const b=pictureBrowser(existingClient,[{status:200,data:{images:rows}}]); await b.load();
            assert.equal(b.node('profileImage').src,'images/person-placeholder.svg'); assert.equal(b.node('profileImage').oncontextmenu,null);
            assert(b.node('profileImage').classList.contains('placeholder-photo')); assert.equal(b.node('lifeStrip').children.length,4);
            assert.equal(b.state().currentProfile,null); assert.equal(b.state().currentLifeImages.length,rows.length);
        }
    });
    await test('Existing-person client clears prior pictures after denied, malformed or failed GET', async () => {
        for (const outcome of [{status:423,data:{message:'Private locked'}},{status:403,data:{message:'Denied'}},{status:200,data:{}},{networkError:true}]) {
            const b=pictureBrowser(existingClient,[{status:200,data:{images:displayRows}},outcome]); await b.load(); await assert.rejects(b.load());
            assert.equal(b.node('profileImage').src,'images/person-placeholder.svg'); assert.equal(b.node('profileImage').dataset.imageId,undefined);
            assert.equal(b.node('profileImage').oncontextmenu,null); assert.equal(b.node('lifeStrip').children.length,0);
            assert.equal(b.state().currentProfile,null); assert.equal(b.state().currentLifeImages.length,0);
        }
    });
    await test('Actual DELETE handler deletes only selected image belonging to the authorized person', async () => {
        const other={...image(88,'Life',1,'other.jpg'),PersonID:PERSON+1};
        const e=environment(newServer,{images:[PROFILE,sampleLife,other],objects:[PROFILE.StorageKey,sampleLife.StorageKey,'other.jpg']});
        const r=await e.request({method:'DELETE',query:null,body:{familyTreeCode:TREE,imageIDs:[12]}});
        assert.equal(r.status,200); assert.equal(r.data.deletedCount,1); assert.deepEqual(e.state.dbDeletes,[[PERSON,12]]); assert.deepEqual(e.state.deletes,[sampleLife.StorageKey]);
        assert(e.state.objects.has(PROFILE.StorageKey)); assert(e.state.objects.has('other.jpg')); assert.equal(e.state.images.length,2); assert.equal(e.state.activity[0][2],'DELETE_IMAGE');
    });
    await test('DELETE rejects missing or foreign image IDs without modifying records or storage', async () => {
        for (const ids of [[],[88],[12,88]]) {
            const other={...image(88,'Life',1,'other.jpg'),PersonID:PERSON+1}; const e=environment(newServer,{images:[PROFILE,sampleLife,other],objects:[PROFILE.StorageKey,sampleLife.StorageKey,'other.jpg']});
            const r=await e.request({method:'DELETE',query:null,body:{familyTreeCode:TREE,imageIDs:ids}}); assert.equal(r.status,ids.length?404:400); noMutation(e);
        }
    });
    await test('DELETE and promotion reject inconsistent query/body Tree codes', async () => {
        for (const [method,endpoint] of [['DELETE','pictures'],['POST','pictures/:imageID/make-profile']]) {
            const e=environment(newServer,{images:[PROFILE,sampleLife]}); const r=await e.request({method,endpoint,imageID:12,body:{familyTreeCode:OTHER_TREE,imageIDs:[12]}});
            assert.equal(r.status,400); assert.equal(e.state.begun,0); noMutation(e);
        }
    });
    await test('DELETE and promotion preserve unauthorized Tree/Person and private-lock denials', async () => {
        for (const [method,endpoint] of [['DELETE','pictures'],['POST','pictures/:imageID/make-profile']]) {
            for (const [opts,status] of [[{member:false},403],[{exactPerson:false},404],[{private:true},423]]) {
                const e=environment(newServer,{images:[PROFILE,sampleLife],...opts}); const r=await e.request({method,endpoint,imageID:12,query:null,body:{familyTreeCode:TREE,imageIDs:[12]}});
                assert.equal(r.status,status); noMutation(e);
            }
        }
    });
    await test('Actual promotion swaps existing profile and life records and storage payloads, cleans temporary keys', async () => {
        const e=environment(newServer,{images:[PROFILE,sampleLife],objects:[PROFILE.StorageKey,sampleLife.StorageKey]});
        const r=await e.request({method:'POST',endpoint:'pictures/:imageID/make-profile',imageID:12,query:null,body:{familyTreeCode:TREE}});
        assert.equal(r.status,200); assert.equal(r.data.ImageID,12);
        const p=e.state.images.find(x=>x.ImageID===12), l=e.state.images.find(x=>x.ImageID===11);
        assert.equal(p.ImageType,'Profile'); assert.equal(p.SortOrder,0); assert.equal(p.StorageKey,PROFILE.StorageKey);
        assert.equal(l.ImageType,'Life'); assert.equal(l.SortOrder,1); assert.equal(l.StorageKey,sampleLife.StorageKey);
        assert.equal(p.Caption,sampleLife.Caption); assert.equal(e.state.payloads.get(PROFILE.StorageKey),`contents:${sampleLife.StorageKey}`);
        assert.equal(e.state.payloads.get(sampleLife.StorageKey),`contents:${PROFILE.StorageKey}`); assert.equal(e.state.objects.size,2);
        assert(![...e.state.objects].some(x=>x.startsWith('_swap/'))); assert.equal(e.state.activity[0][2],'EDIT_IMAGE');
    });
    await test('Promotion without prior profile preserves life picture ID and frees old life slot', async () => {
        const e=environment(newServer,{images:[sampleLife],objects:[sampleLife.StorageKey]});
        const r=await e.request({method:'POST',endpoint:'pictures/:imageID/make-profile',imageID:12,query:null,body:{familyTreeCode:TREE}});
        assert.equal(r.status,200); assert.equal(e.state.images[0].ImageType,'Profile'); assert.equal(e.state.images[0].SortOrder,0);
        assert.equal(e.state.objects.size,1); assert(e.state.objects.has(PROFILE.StorageKey)); assert.equal(e.state.payloads.get(PROFILE.StorageKey),`contents:${sampleLife.StorageKey}`);
    });
    await test('Promotion rejects untracked occupied destination without copying or deleting storage', async () => {
        const e=environment(newServer,{images:[sampleLife],objects:[sampleLife.StorageKey,PROFILE.StorageKey]});
        const r=await e.request({method:'POST',endpoint:'pictures/:imageID/make-profile',imageID:12,query:null,body:{familyTreeCode:TREE}});
        assert.equal(r.status,409); noMutation(e);
    });
    await test('Promotion of an existing profile is a no-op; unknown or foreign image ID denied', async () => {
        for (const [imageID,status] of [[11,200],[88,404]]) {
            const other={...image(88,'Life',1,'other.jpg'),PersonID:PERSON+1}; const e=environment(newServer,{images:[PROFILE,sampleLife,other],objects:[PROFILE.StorageKey,sampleLife.StorageKey,'other.jpg']});
            const r=await e.request({method:'POST',endpoint:'pictures/:imageID/make-profile',imageID,query:null,body:{familyTreeCode:TREE}});
            assert.equal(r.status,status); noMutation(e);
        }
    });
    await test('Only the four standardized Person picture operations remain; unrelated route registrations unchanged', async () => {
        const a=environment(oldServer).routes.map(x=>`${x.method}:${typeof x.path==='string'?x.path:'middleware'}`);
        const b=environment(newServer).routes.map(x=>`${x.method}:${typeof x.path==='string'?x.path:'middleware'}`);
        const legacy=a.filter(x=>/:(?:\/persons\/:id\/(?:profile-image|life-images))$/.test(x)); assert.equal(legacy.length,4);
        assert(!b.some(x=>/\/persons\/:id\/(?:profile-image|life-images)$/.test(x)));
        const expected=a.filter(x=>!legacy.includes(x)).concat(['get:/persons/:id/pictures']);
        assert.deepEqual([...b].sort(),expected.sort());
        assert.equal(environment(newServer).find('pictures').handlers[1].mockField,'picture');
        assert(!/\/(?:profile-image|life-images)(?:`|\?)/.test(newClient+existingClient+sharedSource));
    });
    await test('New-person entry mounts common metadata fields and uploads age zero, date and caption', async () => {
        const b = browser(newClient, {outcomes:[{status:201,data:{ApproxAge:0,ImageDate:'2000-01-01',Caption:'New <picture>'}}]});
        const markup = b.node('pictureEntryFields').innerHTML;
        for (const id of ['profileImage','newPictureAge','newPictureDate','newPictureCaption']) assert(markup.includes(`id="${id}"`));
        b.node('newPictureAge').value='0'; b.node('newPictureDate').value='2000-01-01'; b.node('newPictureCaption').value='New <picture>';
        await b.click(); assertRequest(b,0,'profile');
        assert.equal(b.requests[0].options.body.fields.approxAge,'0');
        assert.equal(b.requests[0].options.body.fields.imageDate,'2000-01-01');
        assert.equal(b.requests[0].options.body.fields.caption,'New <picture>');
        assert.equal(b.node('profileCaption').textContent,'New <picture>');
        assert.equal(b.node('profileDetails').textContent,'Approx. age 0 — 01/01/2000');
        assert.equal(b.node('uploadProfileBtn').disabled,false);
    });
    await test('Shared metadata retry retains entered fields exactly when replacement confirmed', async () => {
        const b=browser(newClient,{outcomes:[{status:409,data:{requiresConfirmation:true}},201],confirmAnswer:true});
        b.node('newPictureAge').value='21'; b.node('newPictureDate').value='2001-02-03'; b.node('newPictureCaption').value='replacement';
        await b.click(); assert.equal(b.requests.length,2);
        for (const k of ['approxAge','imageDate','caption']) assert.equal(b.requests[0].options.body.fields[k],b.requests[1].options.body.fields[k]);
        assert.equal(b.requests[1].options.body.fields.replaceProfile,'1');
    });
    await test('Profile mode stores all optional metadata and unified GET returns it, including age zero', async () => {
        const e=environment(newServer); const r=await e.request({body:profileBody({approxAge:'0',imageDate:'2000-02-29',caption:'New profile'})});
        assert.equal(r.status,201); assert.equal(r.data.ApproxAge,0); assert.equal(r.data.ImageDate,'2000-02-29'); assert.equal(r.data.Caption,'New profile');
        assert.equal(e.state.inserts[0][2],0); assert.equal(e.state.inserts[0][3],'2000-02-29'); assert.equal(e.state.inserts[0][6],'New profile');
        const read=await e.request({method:'GET'}); assert.equal(read.status,200); assert.equal(read.data.images[0].ApproxAge,0); assert.equal(read.data.images[0].Caption,'New profile');
    });
    await test('Confirmed profile replacement updates the same row with new metadata and explicit blanks clear old values', async () => {
        const e=environment(newServer,{images:[{...PROFILE,ApproxAge:31,ImageDate:'2001-01-01',Caption:'Old'}],objects:[PROFILE.StorageKey]});
        const r=await e.request({body:profileBody({replaceProfile:'1',approxAge:'42',imageDate:'2010-03-02',caption:'Replacement'})});
        assert.equal(r.status,201); assert.equal(r.data.ImageID,11); assert.equal(e.state.images[0].ApproxAge,42); assert.equal(e.state.images[0].Caption,'Replacement');
        assert.equal(e.state.images[0].ImageDate,'2010-03-02'); assert.equal(e.state.images.length,1);
        const clear=await e.request({body:profileBody({replaceProfile:'1',approxAge:'',imageDate:'',caption:''})});
        assert.equal(clear.status,201); assert.equal(e.state.images[0].ApproxAge,null); assert.equal(e.state.images[0].ImageDate,null); assert.equal(e.state.images[0].Caption,null);
    });
    await test('Invalid metadata rejected before database transaction or storage writes in all upload modes', async () => {
        for (const mode of ['add','profile','life']) for (const fields of [
            {approxAge:'131'},{approxAge:'-1'},{approxAge:'1.5'},{approxAge:'NaN'},{approxAge:['2','3']},
            {imageDate:'2026-02-30'},{imageDate:'not-date'},{imageDate:['2000-01-01']}, {caption:'x'.repeat(501)},{caption:['x','y']}
        ]) {
            const e=environment(newServer); const r=await e.request({body:profileBody({pictureMode:mode,...fields})});
            assert.equal(r.status,400); assert.equal(e.state.begun,0); noMutation(e);
        }
    });
    await test('Profile and life use identical text-only metadata display and failed GET clears old profile metadata', async () => {
        const meta={ApproxAge:0,ImageDate:'2000-01-01',Caption:'<img src=x onerror=alert(1)>'};
        const rows=displayRows.map(row=>({...row,...meta}));
        const b=pictureBrowser(existingClient,[{status:200,data:{images:rows}},{status:403,data:{message:'Denied'}}]);
        await b.load(); assert.equal(b.node('profileCaption').textContent,meta.Caption); assert.equal(b.node('profileDetails').textContent,'Approx. age 0 — 01/01/2000');
        assert.equal(b.node('lifeStrip').children[0].children[1].textContent,meta.Caption);
        assert.equal(b.node('lifeStrip').children[0].children[2].textContent,b.node('profileDetails').textContent);
        await assert.rejects(b.load()); assert.equal(b.node('profileCaption').textContent,''); assert.equal(b.node('profileDetails').textContent,'');
    });
    await test('Make Profile preserves all three metadata fields on both original image records', async () => {
        const old={...PROFILE,ApproxAge:4,ImageDate:'1994-04-04',Caption:'Former profile'};
        const e=environment(newServer,{images:[old,sampleLife],objects:[old.StorageKey,sampleLife.StorageKey]});
        const r=await e.request({method:'POST',endpoint:'pictures/:imageID/make-profile',imageID:12,query:null,body:{familyTreeCode:TREE}});
        assert.equal(r.status,200); const read=await e.request({method:'GET'}); assert.equal(read.status,200);
        for (const image of [old,sampleLife]) {
            const saved=read.data.images.find(x=>x.ImageID===image.ImageID);
            for (const k of ['ApproxAge','ImageDate','Caption']) assert.equal(saved[k],image[k]);
        }
        assert.equal(read.data.images.find(x=>x.ImageID===12).ImageType,'Profile');
    });
    for (const line of tests) console.log(line);
    console.log(`\n${tests.length - failures}/${tests.length} PASS; ${failures} FAIL; Node ${process.version}`);
    if (failures) process.exitCode = 1;
})().catch(error => { console.error(error); process.exitCode = 1; });
