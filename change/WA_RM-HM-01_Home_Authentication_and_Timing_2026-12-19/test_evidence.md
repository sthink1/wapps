# RM-HM-01 — Independent Step B evidence
December 19, 2026. Node v24.24.0 in isolated scratch. Source baseline hash ea62c6a72933ee185f0df630e861b4b575f82ae9aa551989d83f9a67eebce81f; final 436ab3caa3dc1bb8f9bfdf427bd5729c312e0236e1fec1a5230d98ad61c11bd5. Actual unchanged waPlatform.js hash 4d8a8dfb76446c31d821926d265b8fc7e530cbc830562b77e8a1363184e47f4c.
Test runs actual original and revised complete inline Home scripts and shared platform, using synthetic JWTs, HTTP responses, storage, DOM and lock stubs. No live calls and no real credentials. Delayed responses are controlled via promises; test proves request dependency and observable ordering, not elapsed network/browser time.
Reproduce:
```
node change/test_home.cjs <original-home-backup> httpdocs/home.html <authoritative-waPlatform.js>
```
Structural checks: HTMLParser 408 events each with four approved changes; CSS byte-exact. Both inline scripts Node --check passed; independent git apply forward/reverse and cmp both pass; tracking/helper preservation exact. Full per-hunk justification in home.html.verification.md.

Execution output:
```
PASS 1 ordinary login differential: one fewer session-status request; unchanged entitlement, administrator, navigation, tracking and KMLI
PASS 2 controlled delays: before restore no identity/buttons granted; after restore identity early; subscriptions gated; admin not blocking regular actions
PASS 3 nonremembered authenticated: no KMLI, normal app/Other/Contact and admin denial
PASS 4 explicit logout signed-out controls, Login Required popup and routes
PASS 5 no token/refresh denied signed-out controls, Login Required popup and routes
PASS 6 expired ordinary session signed-out controls, Login Required popup and routes
PASS 7 expired remembered session refresh uses actual shared facade and one status lookup for KMLI
PASS 8 optional KMLI lookup failure never infers remembered state
PASS 9 offline/network fail closed; recovery controls, no protected navigation
PASS 10 status server error fail closed; recovery controls, no protected navigation
PASS 11 malformed restore JSON fail closed; recovery controls, no protected navigation
PASS 12 no Web Locks fail closed; recovery controls, no protected navigation
PASS 13 missing auth module fail closed; recovery controls, no protected navigation
PASS 14 refresh unavailable fail closed; recovery controls, no protected navigation
PASS 15 subscription 401 clears same credential and stale identity; restricted remain disabled
PASS 16 subscription outage preserves verified identity but fails closed for apps
PASS 17 subscription outage preserves verified identity but fails closed for apps
PASS 18 credential replacement during restore rejects stale identity and does not clear replacement credential
PASS 19 credential replacement during subscription response does not grant old entitlements or clear new credential
PASS 20 credential replacement during subscription response does not grant old entitlements or clear new credential
PASS 21 administrator failure leaves controls hidden; normal app access preserved
PASS 22 logout 200 unchanged shared revocation and redirect; stale admin response cannot show privileges
PASS 23 logout 503 unchanged shared revocation and redirect; stale admin response cannot show privileges
PASS 24 time-spent tracking differential and exact payload preserved
PASS 25 administrator response after credential replacement leaves admin hidden
PASS 26 information modal remains independent of login and app description is fetched only once
26/26 targeted scenarios PASS (actual Home inline JS and WA platform in Node VM; synthetic DOM/API; no real timing measurement)
```
Chromium launch independently attempted, underlying /usr/lib/chromium/chromium absent. Browser visual/timing, real session/cookie and actual DB/network tests not run. Targeted local acceptance remains necessary.
Final archive protocol: exact member allowlist, archive integrity, byte comparison and SHA256SUMS, rerun full 26-case harness using actual extracted final file and same authoritative platform bytes. See install/INSTALL.md.
