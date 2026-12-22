'use strict';

// Offline handler and real-browser smoke tests; uses synthetic data only.
// Run from extracted package: node change/etfService.test.js
// Browser part requires Playwright, Chromium and a verified waPlatform.js path:
// WA_PLATFORM_TEST_FILE=/path/to/waPlatform.js CHROMIUM_EXECUTABLE=/path/to/chromium node change/etfService.test.js
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const { createTiingoVerifier } = require('../routes/etfService');
const root = path.join(__dirname, '..');
const secret = 'synthetic_ETF_key_not_real';
let tests = 0;

function check(name, fn) {
    return Promise.resolve().then(fn).then(() => {
        tests++;
        console.log('PASS', name);
    });
}

async function invoke(handler, opts = {}) {
    const req = {
        user: { userId: opts.id ?? 1, client: opts.client ?? 'web' },
        body: opts.body ?? { apiKey: secret },
        get: () => opts.origin ?? 'https://example.test',
        is: () => opts.isJson !== false
    };
    const result = { headers: {}, status: 0, body: null };
    const res = {
        set(key, value) { result.headers[key] = value; },
        status(code) { result.status = code; return this; },
        json(value) { result.body = value; return this; }
    };
    await handler(req, res);
    assert.equal(result.headers['Cache-Control'], 'no-store');
    assert.ok(!JSON.stringify(result).includes(secret));
    return result;
}

function validResponse() {
    return new Response(JSON.stringify({ message: 'You successfully sent a request' }), { status: 200 });
}

async function main() {
    let calls = 0;
    let clock = 0;
    const handler = createTiingoVerifier({
        publicOrigin: 'https://example.test',
        now: () => clock,
        fetchImpl: async (url, options) => {
            calls++;
            assert.equal(url, 'https://api.tiingo.com/api/test/');
            assert.equal(options.headers.Authorization, 'Token ' + secret);
            assert.equal(options.redirect, 'error');
            assert.equal(options.method, 'GET');
            assert.ok(options.signal instanceof AbortSignal);
            return validResponse();
        }
    });
    await check('valid key, fixed endpoint/header, no leakage', async () => {
        assert.deepEqual((await invoke(handler)).body, { verified: true });
        assert.equal(calls, 1);
    });
    await check('origin and native denied without upstream request', async () => {
        assert.equal((await invoke(handler, { origin: 'https://wrong.test' })).status, 403);
        assert.equal((await invoke(handler, { client: 'native' })).status, 401);
        assert.equal(calls, 1);
    });
    await check('bad body, extra properties, long key, CRLF, content type denied', async () => {
        for (const body of [{}, { apiKey: '' }, { apiKey: 'a'.repeat(513) },
            { apiKey: 'a\r\nb' }, { apiKey: secret, userId: 2 }, { apiKey: 123 }]) {
            assert.equal((await invoke(handler, { body })).status, 400);
        }
        assert.equal((await invoke(handler, { isJson: false })).status, 400);
        assert.equal(calls, 1);
    });
    await check('rate bound, per-user isolation and expiry', async () => {
        for (let i = 0; i < 4; i++) assert.equal((await invoke(handler)).status, 200);
        assert.equal((await invoke(handler)).status, 429);
        assert.equal((await invoke(handler, { id: 2 })).status, 200);
        clock = 60001;
        assert.equal((await invoke(handler)).status, 200);
        assert.equal(calls, 7);
    });
    await check('concurrent requests for same user blocked', async () => {
        let release;
        const blocked = createTiingoVerifier({
            publicOrigin: 'https://example.test',
            fetchImpl: () => new Promise(resolve => { release = resolve; })
        });
        const first = invoke(blocked);
        assert.equal((await invoke(blocked)).status, 429);
        release(validResponse());
        assert.equal((await first).status, 200);
    });
    for (const [name, factory, expected] of [
        ['provider rejects key', () => new Response(secret, { status: 401 }), 422],
        ['provider rate limited', () => new Response(secret, { status: 429 }), 429],
        ['provider outage', () => new Response(secret, { status: 503 }), 502],
        ['malformed success', () => new Response(secret, { status: 200 }), 502],
        ['wrong success body', () => new Response(JSON.stringify({ message: secret })), 502],
        ['oversized success body', () => new Response('x'.repeat(4100)), 502],
        ['network error sanitized', () => { throw new Error(secret); }, 502]
    ]) {
        await check(name, async () => {
            const route = createTiingoVerifier({ publicOrigin: 'https://example.test', fetchImpl: factory });
            assert.equal((await invoke(route)).status, expected);
        });
    }
    await check('actual server mount order and existing ETF usage preserved', () => {
        const server = fs.readFileSync(path.join(root, 'server.js'), 'utf8');
        const newMount = "app.post('/etf/services/verify-tiingo', authenticateToken, requireAppAccess('etf_investing'),";
        const oldMount = "app.use('/etf', authenticateToken, requireAppAccess('etf_investing'), usageActivity('etf_investing'), etfRoutes);";
        assert.ok(server.includes(newMount));
        assert.ok(server.indexOf(newMount) < server.indexOf(oldMount));
        assert.equal(server.split(oldMount).length, 2);
        assert.ok(server.includes("'/budget', '/familytree', '/etf'"));
    });
    await check('frontend controller handlers with simulated DOM and WA session', frontendTest);
    if (process.env.WA_PLATFORM_TEST_FILE) await browserTest();
    else console.log('Browser test NOT RUN: supply WA_PLATFORM_TEST_FILE.');
    console.log(tests + ' grouped checks passed');
}

async function frontendTest() {
    const vm = require('node:vm');
    const nodes = new Map();
    const events = {};
    class Node {
        constructor() {
            this.value = '';
            this.disabled = true;
            this.dataset = {};
            this.events = {};
            this.open = false;
        }
        addEventListener(name, fn) { this.events[name] = fn; }
        showModal() { this.open = true; }
        focus() { this.focused = true; }
    }
    const get = id => {
        if (!nodes.has(id)) nodes.set(id, new Node());
        return nodes.get(id);
    };
    const buttons = ['tiingo', 'finnhub', 'massive'].map(name => {
        const n = new Node();
        n.dataset.setup = name;
        return n;
    });
    let calls = 0;
    let rejected = false;
    let sent;
    const document = {
        getElementById: get,
        querySelectorAll: () => buttons
    };
    const window = {
        location: { href: '' },
        addEventListener(name, fn) { events[name] = fn; },
        WA: {
            session: { restore: async () => ({ authenticated: true }) },
            api: { request: async (url, options) => {
                calls++;
                sent = { url, options };
                return { ok: !rejected, status: rejected ? 422 : 200,
                    json: async () => ({ verified: true }) };
            } }
        }
    };
    vm.runInNewContext(fs.readFileSync(path.join(root, 'httpdocs/js/etfService.js'), 'utf8'),
        { document, window });
    await new Promise(resolve => setImmediate(resolve));
    const input = get('tiingoKey');
    const test = get('testTiingo');
    const status = get('tiingoStatus');
    assert.equal(input.disabled, false);
    assert.equal(test.disabled, true);
    for (const button of buttons) {
        button.events.click();
        const dialog = get(button.dataset.setup + 'Dialog');
        assert.equal(dialog.open, true);
        dialog.events.close();
        assert.equal(button.focused, true);
    }
    input.value = secret;
    input.events.input();
    assert.equal(test.disabled, false);
    await test.events.click();
    assert.equal(calls, 1);
    assert.equal(sent.url, '/etf/services/verify-tiingo');
    assert.equal(sent.options.method, 'POST');
    assert.equal(JSON.parse(sent.options.body).apiKey, secret);
    assert.equal(status.dataset.state, 'success');
    assert.equal(input.value, '');
    rejected = true;
    input.value = secret;
    input.events.input();
    await test.events.click();
    assert.equal(status.dataset.state, 'error');
    assert.equal(input.value, '');
    input.value = secret;
    events.pagehide();
    assert.equal(input.value, '');
    assert.equal(test.disabled, true);
    get('etfMenu').events.click();
    assert.equal(window.location.href, 'etf.html');
}

async function browserTest() {
    const { chromium } = require('playwright');
    const token = 'fake.' + Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 }))
        .toString('base64url') + '.fake';
    const platform = fs.readFileSync(process.env.WA_PLATFORM_TEST_FILE);
    const requests = [];
    let reject = false;
    let origin;
    let verifier;
    const server = http.createServer(async (req, res) => {
        if (req.url === '/users/session-status') {
            res.writeHead(200, { 'Content-Type': 'application/json' });
            return res.end(JSON.stringify({ userId: 1 }));
        }
        if (req.url === '/etf/services/verify-tiingo' && req.method === 'POST') {
            const chunks = [];
            for await (const c of req) chunks.push(c);
            const body = JSON.parse(Buffer.concat(chunks).toString());
            assert.deepEqual(body, { apiKey: secret });
            assert.equal(req.headers.authorization, 'Bearer ' + token);
            requests.push(req.url);
            return verifier({
                user: { userId: 1, client: 'web' }, body,
                get: name => req.headers[name.toLowerCase()], is: () => true
            }, {
                set: (key, value) => res.setHeader(key, value),
                status(code) { res.statusCode = code; return this; },
                json(value) { res.setHeader('Content-Type', 'application/json'); res.end(JSON.stringify(value)); }
            });
        }
        if (req.url === '/js/waPlatform.js') {
            res.writeHead(200, { 'Content-Type': 'application/javascript' });
            return res.end(platform);
        }
        if (req.url === '/css/wa-buttons.css' || req.url.startsWith('/js/usageTracking.js')) {
            return res.end('');
        }
        const allowed = ['/etf.html', '/etfService.html', '/js/etfService.js'];
        if (!allowed.includes(req.url)) { res.statusCode = 404; return res.end(); }
        res.setHeader('Content-Type', req.url.endsWith('.html') ? 'text/html' : 'application/javascript');
        res.end(fs.readFileSync(path.join(root, 'httpdocs', req.url.slice(1))));
    });
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    origin = 'http://127.0.0.1:' + server.address().port;
    verifier = createTiingoVerifier({
        publicOrigin: origin,
        fetchImpl: async () => reject ? new Response('', { status: 401 }) : validResponse()
    });
    let browser;
    try {
        browser = await chromium.launch({
        executablePath: process.env.CHROMIUM_EXECUTABLE || undefined,
        headless: true,
        args: ['--no-sandbox']
        });
        const page = await browser.newPage({ viewport: { width: 1100, height: 800 } });
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        await page.route('**/*', route => route.request().url().startsWith(origin + '/') ? route.continue() : route.abort());
        await page.addInitScript(value => localStorage.setItem('token', value), token);
        await check('actual ETF menu links to new screen; other controls present', async () => {
            await page.goto(origin + '/etf.html');
            for (const name of ['Home', 'Categories', 'Symbols', 'Compare', 'Activity', 'Inventory', 'ETF Test']) {
                assert.equal(await page.getByRole('button', { name, exact: true }).count(), 1);
            }
            await page.getByRole('button', { name: 'ETF Services' }).click();
            await page.waitForURL('**/etfService.html');
            await page.getByText('Signed in to Wonderful Apps').waitFor();
        });
        await check('three modal controls, keyboard dismissal and focus restoration', async () => {
            for (const [i, name] of ['Tiingo', 'Finnhub', 'Massive'].entries()) {
                const button = page.getByRole('button', { name: 'Set Up Service' }).nth(i);
                await button.click();
                await page.getByRole('dialog', { name: 'Set Up ' + name + ' Service' }).waitFor();
                await page.keyboard.press('Escape');
                assert.equal(await page.getByRole('dialog').count(), 0);
                assert.equal(await button.evaluate(el => el === document.activeElement), true);
            }
        });
        await check('actual shared WA transport and valid/invalid flows; no persistent key', async () => {
            const input = page.getByLabel('Personal API token');
            assert.equal(await input.getAttribute('type'), 'password');
            await input.fill(secret);
            await page.getByRole('button', { name: 'Test Connection' }).click();
            await page.getByText('Connection successful — token not saved.').waitFor();
            assert.equal(await input.inputValue(), '');
            reject = true;
            await input.fill(secret);
            await page.getByRole('button', { name: 'Test Connection' }).click();
            await page.getByText('Tiingo did not accept this API token.').waitFor();
            assert.equal(await input.inputValue(), '');
            assert.equal(requests.length, 2);
            assert.ok(!JSON.stringify(await page.evaluate(() => ({ local: {...localStorage}, session: {...sessionStorage} }))).includes(secret));
            await page.reload();
            await page.getByText('Not connected', { exact: true }).waitFor();
            assert.equal(await input.inputValue(), '');
        });
        await check('mobile layout and back navigation; no page errors', async () => {
            await page.setViewportSize({ width: 360, height: 740 });
            assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
            await page.getByRole('button', { name: 'Set Up Service' }).first().click();
            assert.ok(await page.getByRole('dialog').evaluate(el => el.getBoundingClientRect().width <= innerWidth));
            await page.getByRole('button', { name: 'Close' }).click();
            await page.getByRole('button', { name: 'ETF Menu' }).click();
            await page.waitForURL('**/etf.html');
            assert.deepEqual(errors, []);
        });
    } finally {
        if (browser) await browser.close();
        await new Promise(resolve => server.close(resolve));
    }
}

main().catch(error => {
    console.error(error.message);
    process.exitCode = 1;
});
