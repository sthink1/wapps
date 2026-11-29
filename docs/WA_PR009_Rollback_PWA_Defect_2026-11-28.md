# WA-PR-009 — Rollback PWA cache-preservation defect

**Date:** November 28, 2026  
**Status:** Confirmed, unresolved; correction not authorized.  
**Scope:** D05-B reverse PWA transition, isolated origin http://localhost:8080.

## Observed behavior

Forward v9→v12 transition produced `[wa-pr009-unrelated-test, wonderful-apps-cache-v12]`; the unrelated marker `PR009 unrelated cache marker` remained intact, service worker activated, and v12 cache contained 41 entries. During rollback, a normal refresh produced only `[wonderful-apps-cache-v9]`. Registration scope was http://localhost:8080/, active state activated, no waiting or installing worker. Reading the marker threw TypeError because caches.match returned undefined. No manual deletion or clearing was requested in this transition.

| Assertion | Result |
|---|---|
| Reverse worker activation | PASS |
| Obsolete v12 WA cache removed | PASS |
| Current v9 WA cache present | PASS |
| Unrelated cache and marker preserved | FAIL |
| Database recovery and fresh rollback login | PASS independently |

## Root cause

Compared supplied v9 and v12 `httpdocs/sw.js` (Nov 28 pasted source 160517). V9 activate handler lines 166–178 of the combined transcript deletes every cache except its own:

```javascript
if (cacheName !== CACHE_NAME) {
    return caches.delete(cacheName);
}
```

V12 defines `WA_CACHE_PREFIX = 'wonderful-apps-cache-v'` and restricts activation cleanup (combined transcript lines 360–373):

```javascript
if (cacheName !== CACHE_NAME && cacheName.startsWith(WA_CACHE_PREFIX) &&
    /^\d+$/.test(cacheName.slice(WA_CACHE_PREFIX.length))) {
    return caches.delete(cacheName);
}
```

V12 also scopes reads to its own cache; v9 uses global caches.match in fallback/static paths. This second difference is a source observation, not a separately demonstrated runtime failure. The confirmed deletion defect is inherited from v9, not introduced by v12. Cache Storage is origin-scoped: no evidence of deletion on other origins or of production data loss. Loss of unrelated same-origin cached resources is nevertheless possible during rollback.

## Release implications

Do not equate successful database recovery with a completely successful PWA rollback. The unmodified v9 rollback is not cache-preservation safe. Actual production impact depends on same-origin caches, which have not been inventoried. No severity classification or risk acceptance is approved. Recommend resolving this or explicitly accepting the documented risk before cutover; no production deployment is authorized.

## Proposed A — Agree (not implementation approval)

Review authoritative README, standards, file-development procedure and exact rollback source. Agree on a rollback-compatible service worker limited to necessary cache ownership behavior. Preserve v9 functional compatibility, authentication bypass, network-only API handling and existing unrelated functionality. Decide whether scoped reads belong in this correction and whether a distinct cache generation is required. No modifications to accepted snapshots or main without owner approval.

Acceptance criteria: normal reverse transition activates the intended worker; obsolete WA cache removed; unrelated cache and marker byte-equivalent; current application cache usable; no manual cache clearing; protected API responses remain uncached; fresh rollback authentication and recovered data still work. Use disposable fixture and a new controlled transition; do not recreate the marker and label the original failed run PASS. Preserve original failure evidence.

## B–D (future, conditional)

After explicit scope approval, prepare a separate installable package at exact WA-relative paths with complete readable source, unified diff, per-file verification report, SHA-256 evidence and rollback instructions. Independently test feasible logic; owner installs manually; targeted browser acceptance follows. Preserve previously accepted results unless regression risk warrants retest. Commit, merge, deployment and production changes require separate authorization. No corrective code included here.
