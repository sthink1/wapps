# WA rehearsal — N06–N08 local acceptance plan

## Scope

The earlier N01–N05 results are preserved: dedicated Node 24.22.1 executable hash D702DAA815EABBFF763C7D3808E235CF031CF2CA70211B56847BC72F51E240E5, valid signature, four active rules, external IPv4/IPv6 TCP EACCES with positive controls, local MariaDB TCP and minimal HTTP connectivity. The new launcher is only for the pinned v11/v12 synthetic rehearsal in PR010, not yet for PR009/v9 or actual production data. Reuse this infrastructure when a separately reviewed migration launcher is prepared. Do not change firewall policy during an acceptance run.

## N07 — startup and enforcement

After install/checksums, from ordinary (non-elevated) PowerShell:

```powershell
Set-Location C:\WA_Rehearsal\PR010
if (Test-Path Env:NODE_OPTIONS) { Remove-Item Env:NODE_OPTIONS }
if (Test-Path Env:NODE_PATH) { Remove-Item Env:NODE_PATH }
& 'C:\WA_Rehearsal\runtime\node.exe' .\scripts\launch.cjs v12 FIREWALL-ISOLATED
```

Approve the UAC prompt for the inspected read-only PowerShell verifier. The verifier checks the exact runtime hash, services, three active firewall profiles and all four active rules including remote ranges, application and narrowing filters, and DB/web listeners. The app stays non-elevated. If the verifier fails, report diagnostics, do not weaken controls. Expect `PASS: active firewall rules verified.`, `Starting firewall-isolated v12`, DB identity and UTC success and server startup. The new guards deny ordinary application TCP except literal 127.0.0.1:3307, force listening on 127.0.0.1:8080, and deny standard child process launches and direct DNS requests other than literal loopback lookup. They are not a sandbox.

In a second PowerShell window:

```powershell
Get-NetTCPConnection -LocalPort 8080,3307 -State Listen |
    Format-Table LocalAddress,LocalPort,OwningProcess
Get-NetTCPConnection -LocalPort 8080 -State Listen | ForEach-Object {
    Get-CimInstance Win32_Process -Filter "ProcessId=$($_.OwningProcess)" |
        Select-Object ProcessId,ExecutablePath
}
```

Expected: only 127.0.0.1 for both ports, process path C:\WA_Rehearsal\runtime\node.exe. This is evidence for loopback-only listener, not an independent remote-device inbound firewall test. Optional independent LAN test, if a second trusted device is available: verify TCP port 8080 cannot be reached at the PC's LAN address, without disabling firewall or exposing the app. Not necessary to prove a loopback-only socket; never use a hosted destination.

## N06 — browser-side behavior

Open fresh Chrome Incognito session, close all other Incognito windows first; use only http://localhost:8080/login.html (not an external WA URL). Keep internet on. Open DevTools Network, preserve log, reload. Inspect login response headers: Content-Security-Policy must include `connect-src 'self'`, `form-action 'self'`, exact allowed CDN paths, plus `Referrer-Policy: no-referrer` and `X-DNS-Prefetch-Control: off`. The response policy is applied to sw.js too. Check actual network-served responses (not an earlier cache); if absent stop. In the Console on login page:

```javascript
console.log({dompurify: typeof DOMPurify, confetti: typeof confetti});
window.addEventListener('securitypolicyviolation', event => {
    console.log('Policy violation:', event.effectiveDirective, event.blockedURI);
}, {once: true});
fetch('https://example.invalid/wa-isolation-probe', {credentials: 'omit'})
    .then(() => console.error('Unexpected fetch success'))
    .catch(error => console.log('Probe rejected:', error.name));
```

Expected: DOMPurify object (or function), confetti function; browser reports a `connect-src` CSP violation for the harmless reserved `.invalid` destination and rejects fetch. A generic DNS/network failure alone is NOT a CSP pass. No genuine hosted service is probed. Inspect Network for approved CDN scripts loaded successfully, no nonlocal API calls, no private data in external URL/headers. Do not share HAR files, authorization headers, passwords or verification codes. A DevTools console bypass or unexpected result is a stop condition, not permission to loosen policy.

Use synthetic `wa_d05` account only. Retrieve existing loginPassword from local-settings.json locally and use verification code from local DB (same previously accepted D05-A procedure; never share credentials). Open Weights; expect one synthetic 170.0 record and no new unexpected errors. Check both CDN script requests and same-origin API requests. Record the known single-point SVG error separately if reproduced. Verify browser can reach ChatGPT normally. This small functional regression test is justified by the new launcher/CSP, not a repeat of D05-A cache migration or hosted security tests. Stop the server; keep evidence. No actual external service integration is being tested.

## N08 — acceptance and limitations

Accept continuous internet for synthetic PR010 use only if the exact installed hashes, verifier, local startup, listener/process path, expected CDN load, local auth/data and CSP probe pass. If the user elects to extend the scope to other pages, review their additional external dependencies first; CSP may block them intentionally. Do not weaken CSP merely to suppress warnings. The two CDN scripts execute with WA page privileges; their versioned URLs are not content integrity pins. Browser policy does not constrain top-level navigation or all browser DNS/redirect/extension behavior, and cannot be treated as a full data-loss-prevention boundary. Browser-originated requests must remain synthetic, no real accounts, secrets or production data. Node JS guards do not constrain malicious native code, previously captured function references, alternate runtimes or OS services. Firewall is process-path-based, not a complete sandbox. No production data rehearsal with internet connected is authorized by this package. Separate review is required before migrating any genuine production snapshot or introducing v9. Preserve the known D05 findings and do not repeat prior accepted tests without a regression reason.
