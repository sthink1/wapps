(() => {
    'use strict';
    const providers = document.getElementById('providers');
    const sessionStatus = document.getElementById('sessionStatus');
    const readiness = document.getElementById('readiness');
    const message = document.getElementById('serviceMessage');
    const resultDialog = document.getElementById('serviceResultDialog');
    const resultTitle = document.getElementById('serviceResultTitle');
    let resultFocus = null;
    const metadata = {
        TIINGO: { plan: 'Free Starter', detail: 'Historical ETF price information', dialog: 'tiingoDialog' },
        FINNHUB: { plan: 'Free individual plan', detail: 'Current ETF prices', dialog: 'finnhubDialog' },
        MASSIVE: { plan: 'Free Stocks Basic', detail: 'ETF reference and historical data', dialog: 'massiveDialog' }
    };
    let generation = 0;
    let sessionToken = null;
    let pending = false;

    function node(tag, text, className) {
        const el = document.createElement(tag);
        if (text) el.textContent = text;
        if (className) el.className = className;
        return el;
    }
    function clearInputs() {
        providers.querySelectorAll('input').forEach(input => { input.value = ''; });
    }
    function reset() {
        generation++;
        sessionToken = null;
        clearInputs();
        providers.replaceChildren();
        readiness.textContent = '';
        message.textContent = '';
        resultTitle.textContent = 'ETF Services';
        resultFocus = null;
        if (resultDialog.open) resultDialog.close();
        Object.values(metadata).forEach(info => {
            const dialog = document.getElementById(info.dialog);
            if (dialog.open) dialog.close();
        });
    }
    function sameSession(token, attempt) {
        return attempt === generation && Boolean(token) && token === window.WA.session.getAccessToken() &&
            localStorage.getItem('wa_explicit_logout') !== '1';
    }
    function button(text, action, parent) {
        const el = node('button', text);
        el.type = 'button';
        el.addEventListener('click', action);
        parent.append(el);
        return el;
    }
    function showProvider(provider) {
        const info = Object.hasOwn(metadata, provider.code) ? metadata[provider.code] : {};
        const section = node('section', '', 'provider');
        const heading = node('div', '', 'provider-heading');
        heading.append(node('h2', provider.name), node('span', info.plan || '', 'plan'));
        section.append(heading);
        const body = node('div', '', 'provider-body');
        if (provider.active === false) {
            body.append(node('p', 'Provider inactive — saved key can be removed.', 'status'));
            button('Remove Key', () => {
                if (window.confirm('Remove this saved API key from Wonderful Apps?')) perform(provider, 'remove', null);
            }, body);
            section.append(body);
            providers.append(section);
            return;
        }
        if (provider.supported && info.dialog) {
            const dialog = document.getElementById(info.dialog);
            const setup = button('Setup Account Instructions', () => dialog.showModal(), body);
            setup.className = 'setup-instructions';
            setup.setAttribute('aria-haspopup', 'dialog');
            dialog.onclose = () => {
                if (setup.isConnected) setup.focus();
            };
        }
        if (info.detail) body.append(node('p', info.detail));
        const saved = provider.state !== 'MISSING';
        const states = {
            VERIFIED: 'Connected — API key securely saved',
            REAUTH_REQUIRED: 'API key needs verification',
            UNAVAILABLE: 'Saved key unavailable — check service configuration',
            MISSING: 'Not connected'
        };
        const status = node('p', (states[provider.state] || 'Unavailable') + (provider.required ? ' (required)' : ''), 'status');
        status.dataset.state = provider.state === 'VERIFIED' ? 'success' : 'error';
        body.append(status);
        if (!provider.supported) {
            body.append(node('p', 'This provider is not yet supported by WA.'));
            section.append(body);
            providers.append(section);
            return;
        }
        const label = node('label', 'Personal API key');
        const input = node('input');
        input.type = 'password';
        input.autocomplete = 'off';
        input.spellcheck = false;
        input.autocapitalize = 'none';
        input.maxLength = 512;
        input.id = 'key-' + provider.code;
        label.htmlFor = input.id;
        body.append(label, input);
        const actions = node('div', '', 'actions');
        const save = button(saved ? 'Verify & Replace' : 'Verify & Save', () => perform(provider, 'save', input), actions);
        save.disabled = true;
        let compare;
        if (saved) {
            compare = button('Compare API Key', () => perform(provider, 'compare', input), actions);
            compare.disabled = true;
            button('Test Connection', () => perform(provider, 'test', input), actions);
            button('Remove Key', () => {
                if (window.confirm('Remove this saved API key from Wonderful Apps?')) perform(provider, 'remove', input);
            }, actions);
        }
        input.addEventListener('input', () => {
            const enabled = /^[!-~]{1,512}$/.test(input.value);
            save.disabled = pending || !enabled;
            if (compare) compare.disabled = pending || !enabled;
        });
        body.append(actions);
        section.append(body);
        providers.append(section);
    }
    async function refresh(attempt, token) {
        // Pin this operation to the session authenticated for this page.
        const response = await fetch('/etf/services/status', {
            headers: { Authorization: 'Bearer ' + token }, cache: 'no-store', credentials: 'same-origin'
        });
        if (!sameSession(token, attempt)) return;
        if (!response.ok) throw new Error('ETF subscription or session access could not be verified.');
        const data = await response.json();
        if (!sameSession(token, attempt)) return;
        providers.replaceChildren();
        data.providers.forEach(showProvider);
        readiness.textContent = data.verifiedCount + ' of ' + data.requiredCount + ' required providers verified.';
        sessionStatus.textContent = 'Signed in to Wonderful Apps';
    }
    async function restore() {
        reset();
        const attempt = generation;
        try {
            const session = await window.WA.session.restore();
            if (attempt !== generation) return;
            if (!session?.authenticated) throw new Error('Login required.');
            sessionToken = window.WA.session.getAccessToken();
            await refresh(attempt, sessionToken);
        } catch (_) {
            if (attempt === generation) sessionStatus.textContent = 'Log in with ETF subscription access to manage services.';
        }
    }
    async function perform(provider, action, input) {
        if (pending || !sessionToken || !sameSession(sessionToken, generation)) return;
        const token = sessionToken;
        const attempt = generation;
        const needsKey = action === 'save' || action === 'compare';
        let key = needsKey ? input.value : '';
        if (needsKey && !/^[!-~]{1,512}$/.test(key)) return;
        pending = true;
        clearInputs();
        providers.querySelectorAll('button, input').forEach(el => { el.disabled = true; });
        sessionStatus.textContent = 'Working…';
        let outcome = '';
        try {
            // Explicitly use the verified session; never replay a credential mutation
            // following token expiration, logout, account change or network failure.
            const request = fetch('/etf/services/' + encodeURIComponent(provider.code) + '/' + action, {
                method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + token },
                body: JSON.stringify(needsKey ? { apiKey: key } : {}),
                cache: 'no-store', credentials: 'same-origin'
            });
            key = '';
            const response = await request;
            const data = await response.json();
            if (!sameSession(token, attempt)) return;
            if (!response.ok) {
                outcome = typeof data.message === 'string' ? data.message : 'Request unsuccessful. Try again.';
            } else if (action === 'compare') {
                outcome = data.matches === true ? 'The API key you entered matches the key on file.' : 'The API key you entered does not match the key on file.';
            } else if (action === 'remove') {
                outcome = 'Saved API key removed.';
            } else {
                outcome = action === 'save' ? 'Connection verified — API key securely saved.' : 'Saved API key connection successful.';
            }
            // A compare does not call a provider, change a row or require another provider test.
        } catch (_) {
            if (sameSession(token, attempt)) outcome = 'Request outcome unavailable. Refresh status before trying again.';
        } finally {
            key = '';
            pending = false;
            if (sameSession(token, attempt)) {
                try { await refresh(attempt, token); }
                catch (_) {
                    if (!sameSession(token, attempt)) return;
                    providers.replaceChildren();
                    readiness.textContent = '';
                    sessionStatus.textContent = 'ETF service status unavailable. Reload the page.';
                    outcome += ' ETF service status unavailable. Reload the page.';
                }
                if (sameSession(token, attempt) && outcome) {
                    resultTitle.textContent = provider.name;
                    message.textContent = outcome;
                    resultFocus = document.getElementById('key-' + provider.code) || document.getElementById('etfMenu');
                    resultDialog.showModal();
                }
            }
        }
    }
    resultDialog.addEventListener('close', () => {
        if (resultDialog.open) return;
        if (resultFocus?.isConnected) resultFocus.focus();
        resultFocus = null;
        message.textContent = '';
    });
    document.getElementById('etfMenu').addEventListener('click', () => {
        reset();
        window.location.href = 'etf.html';
    });
    window.addEventListener('storage', event => {
        if (event.key === 'token' || event.key === 'wa_explicit_logout' || event.key === null) {
            void restore();
        }
    });
    window.addEventListener('pagehide', reset);
    window.addEventListener('pageshow', event => { if (event.persisted) void restore(); });
    void restore();
})();
