(() => {
    'use strict';
    const destinations = new Set(['etfCompare.html', 'etfActivity.html?section=inventory', 'etfAPItest.html']);
    let pending = false;

    async function status() {
        const result = await window.WA.api.json('/etf/services/status', { cache: 'no-store' });
        if (!result || typeof result.ready !== 'boolean') throw new Error('Invalid readiness response.');
        return result;
    }

    function notify(message) {
        const dialog = document.getElementById('etfRequiredDialog');
        document.getElementById('etfRequiredMessage').textContent = message;
        if (!dialog.open) dialog.showModal();
    }

    async function navigate(destination) {
        if (!destinations.has(destination) || pending) return;
        pending = true;
        try {
            const session = await window.WA.session.restore();
            if (!session?.authenticated) throw new Error('Login required.');
            const token = window.WA.session.getAccessToken();
            const result = await status();
            if (localStorage.getItem('wa_explicit_logout') === '1' ||
                window.WA.session.getAccessToken() !== token) {
                notify('Your session changed. Please try again.');
                return;
            }
            if (result.ready) window.location.href = destination;
            else notify('Requires outside data. Click ETF Services button for instructions.');
        } catch (_) {
            notify('ETF service status unavailable. Check your WA session and try again.');
        } finally {
            pending = false;
        }
    }
    window.WAEtfAccess = Object.freeze({ status, navigate });
})();
