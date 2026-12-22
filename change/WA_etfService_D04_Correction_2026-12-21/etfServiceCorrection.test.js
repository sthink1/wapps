'use strict';

// Offline regression and correction tests, no actual credentials or network.
const assert = require('node:assert/strict');
const { createTiingoVerifier } = require('../routes/etfService');
const marker = 'WA_SYNTHETIC_ONLY_TEST_TOKEN';
const origin = 'https://example.test';

let passed = 0;

async function check(name, fn) {
    await fn();
    passed++;
    console.log('PASS — ' + name);
}

async function invoke(handler, options = {}) {
    const req = {
        body: options.body ?? { apiKey: marker },
        user: { userId: options.id ?? 1, client: options.client ?? 'web' },
        get: () => options.origin ?? origin,
        is: () => options.json !== false
    };
    const result = { status: 0, body: null, headers: {} };
    const res = {
        set(key, value) { result.headers[key] = value; },
        status(code) { result.status = code; return this; },
        json(data) { result.body = data; return this; }
    };
    await handler(req, res);
    assert.equal(result.headers['Cache-Control'], 'no-store');
    assert.ok(!JSON.stringify(result).includes(marker));
    return result;
}

function json(data, status = 200) {
    return new Response(JSON.stringify(data), {
        status,
        headers: { 'Content-Type': 'application/json' }
    });
}

async function main() {
    let calls = 0;
    let clock = 0;
    const valid = createTiingoVerifier({
        publicOrigin: origin,
        now: () => clock,
        fetchImpl: async (url, options) => {
            calls++;
            assert.equal(url, 'https://api.tiingo.com/api/test/');
            assert.deepEqual(options.headers, {
                Accept: 'application/json',
                'Content-Type': 'application/json',
                Authorization: 'Token ' + marker
            });
            assert.equal(options.method, 'GET');
            assert.equal(options.redirect, 'error');
            assert.equal(options.cache, 'no-store');
            assert.ok(options.signal instanceof AbortSignal);
            return json({ message: 'You successfully sent a request' });
        }
    });

    await check('documented success, exact fixed URL and headers, no secret disclosure', async () => {
        const result = await invoke(valid);
        assert.equal(result.status, 200);
        assert.deepEqual(result.body, { verified: true });
        assert.equal(calls, 1);
    });
    await check('wrong origin and native client rejected before upstream call', async () => {
        assert.equal((await invoke(valid, { origin: 'https://different.test' })).status, 403);
        assert.equal((await invoke(valid, { client: 'native' })).status, 401);
        assert.equal(calls, 1);
    });
    await check('input boundary, extra fields and non-JSON rejection preserved', async () => {
        for (const body of [{}, { apiKey: '' }, { apiKey: 'a'.repeat(513) },
            { apiKey: 'a\r\nb' }, { apiKey: marker, userId: 2 }, { apiKey: 123 }]) {
            assert.equal((await invoke(valid, { body })).status, 400);
        }
        assert.equal((await invoke(valid, { json: false })).status, 400);
        assert.equal(calls, 1);
    });
    await check('rate bounds, expiry and per-user isolation preserved', async () => {
        for (let i = 0; i < 4; i++) assert.equal((await invoke(valid)).status, 200);
        assert.equal((await invoke(valid)).status, 429);
        assert.equal((await invoke(valid, { id: 2 })).status, 200);
        clock = 60001;
        assert.equal((await invoke(valid)).status, 200);
        assert.equal(calls, 7);
    });
    await check('concurrent same-user attempts rejected', async () => {
        let release;
        const route = createTiingoVerifier({
            publicOrigin: origin,
            fetchImpl: () => new Promise(resolve => { release = resolve; })
        });
        const first = invoke(route);
        assert.equal((await invoke(route)).status, 429);
        release(json({ message: 'You successfully sent a request' }));
        assert.equal((await first).status, 200);
    });

    // The first two cases are exact message bodies observed in the owner's
    // December 21 direct Tiingo tests. They must never result in verified=true.
    for (const [name, factory, expected, code] of [
        ['observed HTTP 200 incorrect-token response', () => json({ message: 'Auth Token was not correct' }), 422, 'TOKEN_REJECTED'],
        ['observed HTTP 200 missing-content-type response', () => json({ message: "You did not set the content type to 'application/json'" }), 502, 'PROVIDER_UNAVAILABLE'],
        ['unexpected success-looking message fails closed', () => json({ message: 'Auth Token was not correct.' }), 502, 'PROVIDER_UNAVAILABLE'],
        ['provider 400', () => json({ detail: marker }, 400), 422, 'TOKEN_REJECTED'],
        ['provider 401', () => json({ detail: marker }, 401), 422, 'TOKEN_REJECTED'],
        ['provider 403', () => json({ detail: marker }, 403), 422, 'TOKEN_REJECTED'],
        ['provider 429', () => json({ detail: marker }, 429), 429, 'PROVIDER_LIMIT'],
        ['provider 503', () => json({ detail: marker }, 503), 502, 'PROVIDER_UNAVAILABLE'],
        ['unknown HTTP 200 response', () => json({ message: marker }), 502, 'PROVIDER_UNAVAILABLE'],
        ['non-JSON response', () => new Response(marker), 502, 'PROVIDER_UNAVAILABLE'],
        ['oversize JSON response', () => json({ message: 'x'.repeat(4100) }), 502, 'PROVIDER_UNAVAILABLE'],
        ['null response', () => json(null), 502, 'PROVIDER_UNAVAILABLE'],
        ['network or redirect exception', () => { throw new Error(marker); }, 502, 'PROVIDER_UNAVAILABLE']
    ]) {
        await check(name, async () => {
            const route = createTiingoVerifier({ publicOrigin: origin, fetchImpl: factory });
            const result = await invoke(route);
            assert.equal(result.status, expected);
            assert.equal(result.body.code, code);
            assert.notEqual(result.body.verified, true);
        });
    }
    console.log(passed + ' grouped checks passed.');
}

main().catch(error => {
    console.error(error.message);
    process.exitCode = 1;
});
