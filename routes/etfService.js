'use strict';

const express = require('express');
const { getCredentialService, validToken, sendError } = require('../services/etfCredentials');

// Mounted ahead of ordinary ETF usage tracking. No provider activity analytics.
function createEtfServiceRouter({ publicOrigin, service = getCredentialService(), invalidate = () => {}, now = Date.now }) {
    if (!publicOrigin) throw new TypeError('Canonical origin required');
    const router = express.Router();
    const attempts = new Map();
    const inFlight = new Set();
    const cleanup = setInterval(() => {
        for (const [id, entry] of attempts) if (entry.until <= now()) attempts.delete(id);
    }, 60000);
    cleanup.unref();

    router.use((req, res, next) => {
        res.set('Cache-Control', 'no-store');
        if (req.user?.client !== 'web' || req.user?.userId == null) {
            return res.status(401).json({ code: 'LOGIN_REQUIRED', message: 'Please log in to Wonderful Apps.' });
        }
        next();
    });
    router.get('/status', async (req, res) => {
        try { res.json(await service.status(req.user.userId)); }
        catch (error) { sendError(res, error); }
    });
    router.post('/:provider/:action', async (req, res) => {
        const reply = (status, code, message) => res.status(status).json({ code, message, error: message });
        if (req.get('Origin') !== publicOrigin) return reply(403, 'ORIGIN_DENIED', 'Request origin not permitted.');
        const { provider, action } = req.params;
        if (!/^[A-Z0-9_]{1,30}$/.test(provider) || !['save', 'compare', 'test', 'remove'].includes(action)) {
            return reply(400, 'INVALID_ACTION', 'Invalid service action.');
        }
        const needsKey = action === 'save' || action === 'compare';
        if (!req.is('application/json') || !req.body || typeof req.body !== 'object' || Array.isArray(req.body) ||
            Object.keys(req.body).length !== (needsKey ? 1 : 0) || (needsKey && !validToken(req.body.apiKey))) {
            return reply(400, 'INVALID_KEY_FORMAT', 'Check the API key and try again.');
        }
        let key = req.body.apiKey;
        delete req.body.apiKey;
        const id = req.user.userId;
        let entry = attempts.get(id);
        if (entry && entry.until <= now()) { attempts.delete(id); entry = undefined; }
        if (inFlight.has(id) || inFlight.size >= 10 || (!entry && attempts.size >= 1000) || entry?.count >= 5) {
            return reply(429, 'TRY_LATER', 'Please wait a minute before trying again.');
        }
        if (!entry) { entry = { count: 0, until: now() + 60000 }; attempts.set(id, entry); }
        entry.count++;
        inFlight.add(id);
        try {
            const result = await service.manage(id, provider, action, key);
            if (action === 'save' || action === 'remove') invalidate(id);
            res.json(result);
        } catch (error) {
            if (error.code === 'TOKEN_REJECTED' && action === 'test') invalidate(id);
            sendError(res, error);
        } finally {
            key = undefined;
            inFlight.delete(id);
        }
    });
    // Prevent unrecognized service routes from reaching usage recording.
    router.use((req, res) => res.status(404).json({ message: 'Service action not found.' }));
    return router;
}
module.exports = { createEtfServiceRouter };
