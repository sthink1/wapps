'use strict';

const crypto = require('node:crypto');

const ADAPTERS = Object.freeze({
    TIINGO: {
        origin: 'https://api.tiingo.com',
        headers: key => ({ Authorization: 'Token ' + key, 'Content-Type': 'application/json' }),
        testPath: '/api/test/'
    },
    FINNHUB: {
        origin: 'https://finnhub.io',
        headers: key => ({ 'X-Finnhub-Token': key }),
        testPath: '/api/v1/quote?symbol=SPY'
    },
    MASSIVE: {
        origin: 'https://api.massive.com',
        headers: key => ({ Authorization: 'Bearer ' + key }),
        testPath: '/v3/reference/tickers/SPY'
    }
});
const supported = code => Object.hasOwn(ADAPTERS, code);
const validToken = value => typeof value === 'string' && /^[!-~]{1,512}$/.test(value);

class CredentialError extends Error {
    constructor(status, code, message) {
        super(message);
        this.status = status;
        this.code = code;
    }
}
const unavailable = () => new CredentialError(503, 'CREDENTIAL_SERVICE_UNAVAILABLE', 'ETF credential service unavailable. Try again later.');
const required = () => new CredentialError(409, 'ETF_SERVICES_REQUIRED', 'Requires outside data. Click ETF Services button for instructions.');
const rejected = () => new CredentialError(422, 'TOKEN_REJECTED', 'Provider did not accept this API key.');
const limited = () => new CredentialError(429, 'PROVIDER_LIMIT', 'Provider request limit reached. Try again later.');
const planDenied = () => new CredentialError(424, 'PROVIDER_PLAN', 'This provider request is not available under the current API plan or permissions. Check your provider account.');
const providerDown = () => new CredentialError(502, 'PROVIDER_UNAVAILABLE', 'Provider verification or data request unavailable. Try again later.');

function keyring(env = process.env) {
    const active = Number(env.ETF_TOKEN_KEY_VERSION || '1');
    if (!Number.isInteger(active) || active < 1 || active > 65535) throw unavailable();
    function get(version) {
        if (!Number.isInteger(version) || version < 1 || version > 65535) throw unavailable();
        const value = env['ETF_TOKEN_KEY_V' + version];
        if (typeof value !== 'string' || !/^[0-9a-fA-F]{64}$/.test(value)) throw unavailable();
        return Buffer.from(value, 'hex');
    }
    return { active, get };
}

function aad(userId, providerId, version) {
    return Buffer.from(JSON.stringify(['WA-etf-token-v1', String(userId), String(providerId), version]));
}
function encrypt(token, userId, providerId, keys) {
    if (!validToken(token)) throw new CredentialError(400, 'INVALID_KEY_FORMAT', 'Enter an API key without spaces.');
    const version = keys.active;
    const key = keys.get(version);
    try {
        const iv = crypto.randomBytes(12);
        const cipher = crypto.createCipheriv('aes-256-gcm', key, iv, { authTagLength: 16 });
        cipher.setAAD(aad(userId, providerId, version));
        return {
            EncryptedToken: Buffer.concat([cipher.update(token, 'utf8'), cipher.final()]),
            InitializationVector: iv,
            AuthenticationTag: cipher.getAuthTag(),
            EncryptionKeyVersion: version
        };
    } finally {
        key.fill(0);
    }
}
function decrypt(row, userId, keys) {
    const version = Number(row.EncryptionKeyVersion);
    const key = keys.get(version);
    try {
        const decipher = crypto.createDecipheriv('aes-256-gcm', key, row.InitializationVector, { authTagLength: 16 });
        decipher.setAAD(aad(userId, row.etfProviderID, version));
        decipher.setAuthTag(row.AuthenticationTag);
        const token = Buffer.concat([decipher.update(row.EncryptedToken), decipher.final()]);
        if (!validToken(token.toString('utf8'))) {
            token.fill(0);
            throw unavailable();
        }
        return token;
    } catch (_) {
        throw unavailable();
    } finally {
        key.fill(0);
    }
}
function matches(saved, submitted) {
    // Compare fixed-size digests of the two temporary plaintext values.
    const digest = value => crypto.createHash('sha256').update(value).digest();
    const a = digest(saved);
    const b = digest(submitted);
    try { return crypto.timingSafeEqual(a, b); }
    finally { a.fill(0); b.fill(0); }
}

async function smallJson(response) {
    const reader = response.body?.getReader();
    if (!reader) throw providerDown();
    const decoder = new TextDecoder();
    let bytes = 0;
    let text = '';
    try {
        for (;;) {
            const { done, value } = await reader.read();
            if (done) break;
            bytes += value.byteLength;
            if (bytes > 16384) throw providerDown();
            text += decoder.decode(value, { stream: true });
        }
        return JSON.parse(text + decoder.decode());
    } finally {
        await reader.cancel().catch(() => {});
    }
}

function definitiveRejection(code, status, body) {
    const message = [body?.message, body?.detail, body?.error].filter(x => typeof x === 'string').join(' ');
    if (code === 'TIINGO' && body?.message === 'Auth Token was not correct') return true;
    if (/invalid (?:api[ -]?)?(?:key|token)|(?:api[ -]?)?(?:key|token) (?:is )?(?:invalid|expired|revoked)|auth token was not correct|api key (?:was )?not found/i.test(message)) return true;
    // A 403/NOT_AUTHORIZED may be plan entitlement, not an invalid credential.
    return status === 401;
}

async function verify(code, token, fetchImpl = globalThis.fetch) {
    if (!supported(code)) throw unavailable();
    const adapter = ADAPTERS[code];
    try {
        const response = await fetchImpl(adapter.origin + adapter.testPath, {
            headers: { Accept: 'application/json', ...adapter.headers(token) },
            redirect: 'error', cache: 'no-store', signal: AbortSignal.timeout(8000)
        });
        if (response.status === 429) {
            await response.body?.cancel().catch(() => {});
            throw limited();
        }
        const data = await smallJson(response).catch(() => null);
        if (definitiveRejection(code, response.status, data)) throw rejected();
        if (response.status === 403) throw planDenied();
        if (!response.ok || !data) throw providerDown();
        const accepted = code === 'TIINGO'
            ? data.message === 'You successfully sent a request'
            : code === 'FINNHUB'
                ? typeof data.c === 'number' && Number.isFinite(data.c) && data.c > 0
                : data.status === 'OK' && data.results?.ticker === 'SPY';
        if (!accepted) throw providerDown();
    } catch (error) {
        if (error instanceof CredentialError) throw error;
        throw providerDown();
    }
}

const SELECT = `SELECT p.etfProviderID, p.ProviderCode, p.ProviderName, p.IsRequired,
    p.DisplayOrder, p.IsActive, t.EncryptedToken, t.InitializationVector, t.AuthenticationTag,
    t.EncryptionKeyVersion, t.CredentialStatus, t.VerifiedAt
    FROM etfProviderT p LEFT JOIN etfApiTokenT t
      ON t.etfProviderID = p.etfProviderID AND t.UserID = ?
    WHERE (p.IsActive = 1 OR t.UserID IS NOT NULL) ORDER BY p.DisplayOrder, p.etfProviderID`;

function createCredentialService({ pool, env = process.env, fetchImpl = globalThis.fetch, axios }) {
    const keys = () => keyring(env);
    async function rows(userId) {
        const [result] = await pool.query(SELECT, [userId]);
        return result;
    }
    async function status(userId) {
        const entries = await rows(userId);
        const providers = entries.map(row => {
            let state = row.IsActive ? (row.CredentialStatus || 'MISSING') : 'INACTIVE';
            if (state === 'VERIFIED') {
                try {
                    if (!supported(row.ProviderCode)) throw unavailable();
                    const token = decrypt(row, userId, keys());
                    token.fill(0);
                } catch (_) {
                    state = 'UNAVAILABLE';
                }
            }
            return { code: row.ProviderCode, name: row.ProviderName, active: Boolean(row.IsActive), required: Boolean(row.IsActive && row.IsRequired),
                supported: supported(row.ProviderCode), state, verifiedAt: row.VerifiedAt || null };
        });
        const needed = providers.filter(p => p.required);
        return { providers, requiredCount: needed.length,
            verifiedCount: needed.filter(p => p.state === 'VERIFIED').length,
            ready: needed.length > 0 && needed.every(p => p.state === 'VERIFIED') };
    }
    async function loadRequired(userId) {
        const entries = (await rows(userId)).filter(row => row.IsActive);
        const needed = entries.filter(row => row.IsRequired);
        if (!needed.length || needed.some(row => row.CredentialStatus !== 'VERIFIED' || !supported(row.ProviderCode))) throw required();
        const tokens = new Map();
        const revisions = [];
        try {
            for (const row of entries) {
                if (row.CredentialStatus !== 'VERIFIED' || !supported(row.ProviderCode)) continue;
                const token = decrypt(row, userId, keys());
                tokens.set(row.ProviderCode, { row, token });
                revisions.push([row.etfProviderID, row.InitializationVector.toString('hex'), Boolean(row.IsRequired)]);
            }
        } catch (error) {
            for (const item of tokens.values()) item.token.fill(0);
            throw error;
        }
        return {
            tokens,
            revision: crypto.createHash('sha256').update(JSON.stringify(revisions)).digest('hex'),
            clear() { for (const item of tokens.values()) item.token.fill(0); tokens.clear(); }
        };
    }
    async function markRejected(userId, row) {
        // A delayed failure must not invalidate a newer replacement.
        await pool.query(`UPDATE etfApiTokenT SET CredentialStatus='REAUTH_REQUIRED', UpdatedAt=UTC_TIMESTAMP()
            WHERE UserID=? AND etfProviderID=? AND InitializationVector=?`,
        [userId, row.etfProviderID, row.InitializationVector]);
    }
    async function request(userId, context, code, path) {
        const item = context.tokens.get(code);
        if (!item || !supported(code)) throw required();
        const adapter = ADAPTERS[code];
        if (typeof path !== 'string' || !path.startsWith('/') || path.startsWith('//')) throw providerDown();
        const url = new URL(path, adapter.origin);
        if (url.origin !== adapter.origin) throw providerDown();
        try {
            const response = await axios.get(url.href, {
                headers: { Accept: 'application/json', ...adapter.headers(item.token.toString('utf8')) },
                timeout: 10000, maxRedirects: 0, maxContentLength: 12 * 1024 * 1024
            });
            if (definitiveRejection(code, response.status, response.data)) {
                await markRejected(userId, item.row).catch(() => { throw unavailable(); });
                throw rejected();
            }
            return response;
        } catch (error) {
            if (error instanceof CredentialError) throw error;
            if (definitiveRejection(code, error.response?.status, error.response?.data)) {
                await markRejected(userId, item.row).catch(() => { throw unavailable(); });
                throw rejected();
            }
            if (error.response?.status === 429) throw limited();
            if (error.response?.status === 403) throw planDenied();
            // Preserve only safe status for the existing not-found branch.
            if (error.response?.status === 404) {
                const notFound = providerDown();
                notFound.response = { status: 404 };
                throw notFound;
            }
            throw providerDown();
        }
    }
    async function manage(userId, code, action, submitted) {
        const row = (await rows(userId)).find(entry => entry.ProviderCode === code);
        if (!row) throw new CredentialError(400, 'UNKNOWN_PROVIDER', 'Provider not available.');
        if (action === 'remove') {
            await pool.query('DELETE FROM etfApiTokenT WHERE UserID=? AND etfProviderID=?', [userId, row.etfProviderID]);
            return { removed: true };
        }
        if (!row.IsActive || !supported(code)) throw new CredentialError(400, 'UNKNOWN_PROVIDER', 'Provider not available.');
        if (action === 'save') {
            // Validate the encryption configuration before spending provider quota.
            const encrypted = encrypt(submitted, userId, row.etfProviderID, keys());
            await verify(code, submitted, fetchImpl);
            await pool.query(`INSERT INTO etfApiTokenT
                (UserID, etfProviderID, EncryptedToken, InitializationVector, AuthenticationTag,
                 EncryptionKeyVersion, CredentialStatus, CreatedAt, UpdatedAt, VerifiedAt)
                VALUES (?, ?, ?, ?, ?, ?, 'VERIFIED', UTC_TIMESTAMP(), UTC_TIMESTAMP(), UTC_TIMESTAMP())
                ON DUPLICATE KEY UPDATE EncryptedToken=VALUES(EncryptedToken),
                InitializationVector=VALUES(InitializationVector), AuthenticationTag=VALUES(AuthenticationTag),
                EncryptionKeyVersion=VALUES(EncryptionKeyVersion), CredentialStatus='VERIFIED',
                UpdatedAt=UTC_TIMESTAMP(), VerifiedAt=UTC_TIMESTAMP()`,
            [userId, row.etfProviderID, encrypted.EncryptedToken, encrypted.InitializationVector,
                encrypted.AuthenticationTag, encrypted.EncryptionKeyVersion]);
            return { verified: true };
        }
        if (!row.CredentialStatus) throw required();
        const token = decrypt(row, userId, keys());
        try {
            if (action === 'compare') return { matches: matches(token, submitted) };
            if (action !== 'test') throw unavailable();
            try { await verify(code, token.toString('utf8'), fetchImpl); }
            catch (error) {
                if (error.code === 'TOKEN_REJECTED') await markRejected(userId, row);
                throw error;
            }
            const [result] = await pool.query(`UPDATE etfApiTokenT SET CredentialStatus='VERIFIED',
                VerifiedAt=UTC_TIMESTAMP(), UpdatedAt=UTC_TIMESTAMP()
                WHERE UserID=? AND etfProviderID=? AND InitializationVector=?`,
            [userId, row.etfProviderID, row.InitializationVector]);
            if (!result.affectedRows) throw new CredentialError(409, 'CREDENTIAL_CHANGED', 'Credential changed. Refresh and try again.');
            return { verified: true };
        } finally {
            token.fill(0);
        }
    }
    return { status, loadRequired, manage, request };
}

let singleton;
function getCredentialService() {
    if (!singleton) singleton = createCredentialService({
        pool: require('../dbConnection').pool, axios: require('axios')
    });
    return singleton;
}

function sendError(res, error) {
    const safe = error instanceof CredentialError ? error : unavailable();
    return res.status(safe.status).json({ code: safe.code, message: safe.message, error: safe.message });
}

async function requireProviderReadiness(req, res, next) {
    try {
        req.etfCredentials = await getCredentialService().loadRequired(req.user.userId);
        const clear = () => req.etfCredentials?.clear();
        res.once('finish', clear);
        res.once('close', clear);
        next();
    } catch (error) { sendError(res, error); }
}

module.exports = { createCredentialService, getCredentialService, requireProviderReadiness, sendError,
    CredentialError, validToken, keyring, encrypt, decrypt, matches, verify, definitiveRejection };
