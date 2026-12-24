# Wonderful Apps — Independent Engineering Review of etfService

**Date:** December 22, 2026  
**Reviewer:** OpenAI Codex, acting as an independent security and implementation engineer  
**Release candidate:** `etfService` at `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`  
**Production baseline:** `main` at `904fc714f6cdb87f566bd3be5e8324656d98175f`  
**Repository:** `sthink1/wapps`  
**Report status:** Independent review for owner disposition; not deployment authority

## 1. Executive recommendation

**FAIL / HOLD production release.**

The candidate has a sound core credential design: authenticated and entitled web identity is used for all personal-credential operations; database reads and writes are scoped by authenticated `UserID`; AES-256-GCM ciphertext is bound to user, provider and key version; raw saved keys are not returned; provider targets are fixed HTTPS origins with redirects disabled; unsupported required providers fail closed; authenticated responses are `no-store`; the comparison cache is bounded and separated by user and credential revision; and inventory highlighting now uses a database-only endpoint.

Production release is nevertheless blocked by **ETF-IR-001**, a reproducible database-pool deadlock. The three provider-backed handlers execute external calls while holding a transaction connection. A definitive provider rejection then calls `markRejected()` through the pool and requests a second connection. When concurrent requests occupy the hosted pool limit, all wait indefinitely and can prevent unrelated Wonderful Apps database work.

**ETF-IR-002** is also unresolved under Standard #1. A provider plan response or quota response for one symbol now aborts the entire Compare or Inventory operation, whereas `main` preserved partial results and Inventory attempted its Tiingo fallback. The developer evidence identifies the change, but the supplied approval record does not establish explicit owner approval for this loss of existing behavior.

No production merge, code deployment or entitlement activation should occur until ETF-IR-001 is corrected and retested, and ETF-IR-002 is either corrected or explicitly approved by the owner with its user-facing behavior tested. The production migration and selective-record packages were not present in the local review source and remain independently unreviewed.

## 2. Provenance, authority and constraints

- The local worktree was verified on branch `etfService` at candidate commit `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`.
- Local `main` and recorded `origin/main` resolved to `904fc714f6cdb87f566bd3be5e8324656d98175f`. Local and recorded `origin/etfService` resolved to the candidate. The merge base was the stated `main` commit.
- Git reported the branch as `+0/-0` relative to the recorded origin ref. No fetch or live GitHub refresh was performed; origin refs are recorded local state only.
- The only worktree items outside the candidate commit before this report were the expected untracked review instructions and the separate Claude review. No unexpected uncommitted source change was found.
- The review used local files and Git objects read-only. No provider request, real credential, environment secret, live database query/write, Render action, GitHub/Drive action, branch change, commit, merge or deployment was performed.
- The sole project write was this owner-authorized report: `review/WA_etfService_Independent_Engineering_Review_2026-12-22.md`.

## 3. Governing material reviewed

The review consulted the root `README.md`, including Section 0; Core Standards v1.0 (owner-approved November 12, 2026 despite the historical `DRAFT` filename); Detailed Technical Standards v0.4.1 (owner-approved November 12, 2026 despite the historical filename); Decision Register v1.0 and D01–D14; `WA_File_Development_and_Delivery_Process.md` v1.2, especially Section B.1; applicable `CLAUDE.md` and `TechSummary.md` architecture, subscription, authentication, credential, transaction, frontend, environment and cache provisions; the independent-review instructions; current candidate source; Git history; `install/INSTALL.md`; and the five specified change-evidence directories.

Principal applicable requirements were CS-01–CS-12, WA-PRESERVE-001, WA-FORMAT-001, WA-CORE-001, WA-API-001/002, WA-AUTH-001, WA-SESSION-001, WA-ERROR-001, WA-DATA-001, WA-FRONT-001, WA-SHARED-001, WA-LOG-001, WA-CACHE-001, WA-ENV-001, WA-ABUSE-001 and WA-REVIEW-001.

Approved standards, source implementation and test evidence are distinct. Owner acceptance of completed local/staging testing is preserved within its stated bounds; it does not resolve the newly identified failure-path defect.

## 4. Findings summary

| ID | Severity | Release effect | Finding |
|---|---|---|---|
| ETF-IR-001 | High | **Blocker** | Provider rejection can deadlock the bounded database pool and stall unrelated WA database work. |
| ETF-IR-002 | High functional regression | **Blocker unless corrected or explicitly approved** | A single provider 403/429 aborts whole Compare/Inventory results and suppresses existing fallback/partial behavior. |
| ETF-IR-003 | Low | Fix with ETF-IR-002 | Compare discards the safe backend error message and displays only `API error: <status>`. |
| ETF-IR-004 | Low | Deferrable, owner disposition | A user cannot remove a saved credential after its provider is made inactive. |
| ETF-IR-005 | Low/release sequencing | Condition | Subscription UI advertises Premium ETF access before the unchanged production entitlement row is activated. |
| ETF-IR-006 | Informational | Exclude from release candidate | `.vscode/settings.json` is unrelated and enables Python terminals to load an env file. |
| ETF-IR-007 | Low documentation drift | Follow-up | `CLAUDE.md` and `TechSummary.md` still describe ETF as Diamond/development-unavailable rather than the planned Premium model. |
| ETF-IR-008 | Coverage gap | Release evidence incomplete | Production migration and selective-record ZIPs/scripts were unavailable locally and could not be independently examined. |

## 5. Detailed findings

### ETF-IR-001 — Bounded-pool deadlock on rejected provider credential

**Evidence.** `routes/etf.js` performs provider calls inside `withTransaction()` for symbol creation, Compare and Inventory (`routes/etf.js:267`, `routes/etf.js:451`, `routes/etf.js:931`). `withTransaction()` obtains and retains a pool connection until its callback completes (`utils.js:38`). On a definitive upstream rejection, `services/etfCredentials.js:232` and `:239` await `markRejected()`, which performs an independent `pool.query()` at `services/etfCredentials.js:215`. Hosted configuration allows only one through five connections, waits for connections and has an unbounded waiter queue (`dbConnection.js:30-32`, `:47-49`).

**Independent synthetic reproduction.** An isolated scratch fixture outside both worktrees used the exact candidate `services/etfCredentials.js`, a bounded five-connection pool model and a fixed synthetic 401 provider response. Four concurrent requests completed. Five concurrent requests occupied all five transaction connections and did not complete within the bounded observation interval because each awaited a sixth connection. Releasing a held connection allowed completion. No real database, provider, secret or user data was used.

**Impact.** A revoked/expired personal key plus ordinary concurrency can make all pool connections wait on themselves. Other applications use the same pool, so the effect is not limited to ETF. The credential remains eligible to trigger the path until its status update succeeds. A pool size of one makes one affected request sufficient; the actual Render value was not inspected.

**Required correction.** Do not acquire another pool connection while an ETF route holds a transaction connection. Prefer moving external provider work outside database transactions and using short, explicit database transactions only for database state. A narrower alternative is to defer rejection-state update until after the route connection is released, with race-safe credential revision matching retained.

**Targeted retest.** With synthetic provider 401 responses and pool limits 1 and 5, run at least 20 concurrent requests for symbol creation, Compare and Inventory. Every request must terminate within a defined bound; the applicable credential must become `REAUTH_REQUIRED` without overwriting a newer replacement; and a simultaneous/following unrelated pool query must complete. Repeat transient 403/429/5xx cases to prove no connection leak or deadlock.

### ETF-IR-002 — Whole-operation failure replaces existing partial/fallback behavior

**Evidence.** `credentialFailure()` classifies `PROVIDER_LIMIT` and `PROVIDER_PLAN` as fatal (`routes/etf.js:16-18`). Per-symbol Compare handling rethrows those failures at `routes/etf.js:517` and `:568`; Inventory rethrows them at `routes/etf.js:972` and `:993`. The baseline caught provider errors at those locations, retained missing-price/partial data and, for Inventory, continued from Finnhub to Tiingo. The candidate consequently returns HTTP 424 or 429 with no report when one symbol/provider encounters a plan or quota condition.

The Phase 2 verification report calls this intentional, but the approved-scope record supplied for this review does not identify owner approval to remove the prior partial-result and fallback behavior. This fails CS-01, WA-PRESERVE-001 and B.1 level 3 unless separately authorized.

**Impact.** Personal free plans and their limits are central to the feature. One unsupported symbol or exhausted provider allowance can remove an otherwise usable multi-symbol report. Compare failure is not cached, so repeated attempts can consume additional quota.

**Required correction or decision.** Preserve baseline fallback/partial behavior for plan and quota responses, avoid caching incomplete data, and provide a bounded incomplete-data notice; or obtain explicit owner approval for fail-whole behavior with a documented rationale and targeted browser/API acceptance.

**Targeted retest.** Use at least two synthetic symbols. For Finnhub and Tiingo 403, 429 and ordinary 5xx responses, compare baseline and corrected candidate outputs. Verify symbol-level fallback/partial results, safe notice text, no cache of incomplete output, no secret/provider detail disclosure and no repeated provider storm.

### ETF-IR-003 — Safe failure explanation is lost in Compare

`httpdocs/etfCompare.html:275-280` throws `API error: <status>` without parsing the candidate's safe `message`. New 409/422/424/429/503 ETF responses therefore lose the intended guidance. This helper was pre-existing, but the new backend semantics make the compatibility gap user-visible.

Retest the documented safe error shapes using text-only rendering. Do not insert server text as HTML.

### ETF-IR-004 — Inactive provider credentials cannot be removed

The credential lookup query returns active providers only (`services/etfCredentials.js:158-162`), and `manage()` rejects a provider absent from those rows (`:253-255`). After an administrator deactivates a provider, its encrypted row remains but is not shown or removable by its user. This is not an immediate release blocker while all three providers remain active, but it is a data-lifecycle defect for the database-driven registry.

Allow a narrowly scoped remove operation to locate and delete the authenticated user's credential for an inactive known provider without allowing use, test or replacement. Retest cross-user denial and inactive/unknown provider distinctions.

### ETF-IR-005 — Subscription display/activation sequencing

`httpdocs/subscription.html` moves ETF from Diamond to Premium in the release candidate, while the owner reports the production `AppT` row intentionally remains `(8, etf_investing, 4, D, 1, 0)` until separate activation. Deploying UI/code without prompt guarded activation creates a temporary advertised-versus-enforced mismatch. This is manageable through release sequencing, not a reason to activate early.

Deploy and verify corrected code first. Activate with the separately approved guarded entitlement script only after deployment verification and explicit owner authorization. On rollback, restore the entitlement row before or with restoration of `main` so Premium users are not left accessing the baseline shared-key implementation.

### ETF-IR-006 — Unrelated editor setting

The candidate changes `.vscode/settings.json` only to add `"python.terminal.useEnvFile": true`. It is unrelated to ETF functionality and could place `.env` values into Python terminal processes. It has no supplied ETF verification manifest entry. Exclude it through a separately authorized, fully evidenced correction; do not amend the current commit during this review.

### ETF-IR-007 — Architecture documentation drift

`CLAUDE.md:279` and `TechSummary.md:427` still describe `etf_investing` as Diamond and unavailable during development. The candidate implements a personal encrypted credential service and planned Premium availability. Current executable code remains authoritative, but the project guidance is stale. Reconcile these documents in a separate documentation-only A→B→C→D package after the release design is final; no runtime regression retest is warranted for that documentation-only change.

### ETF-IR-008 — Separate migration packages unavailable

Neither `WA_etfService_Production_Migration_2026-12-22.zip` nor `WA_etfService_eg_Records_2026-12-22.zip`, nor the named production schema/entitlement scripts, was present in the local workspace. Their supplied SHA-256 values and owner-reported post-checks are preserved as owner evidence, not independently verified content.

Before release, independently review the exact guarded entitlement script and any still-relevant production package. The selective record package additionally requires exact private tuple provenance, ownership, collision guards, referential integrity, transaction finalization, rollback and a live read-only preflight before separate owner execution approval. Do not import credential rows or wholesale test data.

## 6. Positive security and implementation results

| Check | Evidence and result |
|---|---|
| Authentication and entitlement | `server.js:204-216` mounts `authenticateToken` and `requireAppAccess('etf_investing')` before both ETF routers. `authenticateToken` restricts this path to web clients. PASS by inspection; prior accepted 401/403 evidence preserved. |
| Per-user ownership | Service queries derive user identity from `req.user.userId`; token selection/join, update and delete include `UserID`. No request-supplied user ID is trusted. PASS by inspection and independently rerun synthetic isolation fixture. |
| Encryption | AES-256-GCM uses 12-byte random IV, 16-byte tag and AAD containing purpose, user, provider and version. Wrong user/provider/version, tamper and wrong key fail closed. PASS in isolated synthetic tests. |
| Key versions | Active version and per-row version are validated and bounded; missing/wrong key configuration yields a generic 503. PASS by inspection and fixture. Key retirement/bulk re-encryption remains intentionally unimplemented. |
| Raw-key disclosure | Status returns metadata only; credential responses return booleans/status messages; logger/Morgan omit bodies, URLs and exception details. Frontend fields are masked, cleared and not stored. No raw saved token output path was found. PASS by source review and synthetic marker fixtures. JavaScript request memory necessarily contains a submitted key transiently. |
| Provider destination/redirect control | Only Tiingo, Finnhub and Massive fixed HTTPS origins are defined; constructed URL origin is rechecked; `//` paths are rejected; redirects are refused. No shared environment-provider-key fallback remains in ETF routes. PASS. |
| Dynamic provider rules | Active required providers are database-driven. A required unsupported provider prevents readiness. PASS. Optional supported verified credentials may be loaded for their adapter. |
| Origin and request shape | Credential mutations require the canonical Origin, JSON body, exact allowed action, bounded provider code and exact key/no-key body shape. In-process per-user/in-flight bounds exist. PASS within single-process scope. |
| Cache | Compare key includes user, credential revision, category, rows, date and symbol-set digest; TTL is 60 minutes; global entries are capped at 1,000; transient failures are not cached; save/remove/test-rejection invalidation is present. PASS by inspection and rerun fixtures. Multi-instance invalidation is not coordinated, but revisioned lookup prevents reuse after changed credentials on a subsequent request. |
| Inventory highlighting | `/activity/inventory-symbols` is authenticated, user-filtered and database-only; the Compare page uses it. PASS by independent rerun of ownership, holdings and zero-provider-call fixtures. |
| Manual records without provider keys | Category, symbol reads/updates/deletes, activity mutations, transactions and sales report remain outside provider-readiness middleware; creation of a symbol, Compare, Inventory and provider test/proxies require readiness as intended. PASS by route inventory. |
| Safe rendering/cache | New service UI uses `textContent` and fixed links. Authenticated requests carry Authorization and are bypassed by the service worker; `/etf` receives `no-store`, including early protected-prefix errors. PASS by inspection. |
| SQL design | Test SQL is additive, parameterized application SQL scopes token rows by user/provider, provider code is unique, and user deletion cascades while provider deletion restricts. Owner-reported production definitions align with the intended design, but the production script itself was unavailable. |

## 7. Independent offline test evidence

All new execution used synthetic values in a temporary directory outside both WA worktrees. No provider/network request, live database, `.env`, real identifier, financial record or credential was used.

| Test | Stimulus / expected | Actual |
|---|---|---|
| Phase 2 security/route fixture | Exact candidate source; encryption misuse, user isolation, adapter routing, credential lifecycle, readiness, status, origin, request shape, rate bound, ETF route registration, cache separation and entitlement fixtures | 11 backend tests passed. The older Phase 2 UI fixture failed one assertion because it predates the final UI correction; its backend results remain valid and it was superseded by the final UI suite below. |
| Final UI correction fixture | Exact final `etfService.js`; all three provider cards/actions, failures, session reset, focus/dialog behavior and original/final request equivalence | 6/6 passed. |
| Inventory-symbol correction fixture | Exact final route/page; positive/zero/negative/fractional holdings, cross-user isolation, DB failure, no provider call, rendering and structural equivalence | 6/6 passed. |
| Deadlock check | Candidate credential service, five-slot bounded pool, concurrent synthetic provider 401 | Four concurrent operations completed; five at the pool limit did not complete until a held connection was externally released. ETF-IR-001 reproduced. |

Previously accepted live/browser/staging results listed in the review brief were not repeated. The lower-membership live test remains deferred because the accepted snapshot lacked a suitable membership. No broad baseline, provider-account, real-browser, Render or database test was run.

## 8. Standard #1 B.1 consolidated disposition

### Level 1 — Complete source comparison

The complete `main..etfService` Git name/status and operational diffs were examined. The candidate contains the following operational differences:

- Revised: `.vscode/settings.json`, `server.js`, `routes/etf.js`, `httpdocs/etf.html`, `httpdocs/etfCompare.html`, `httpdocs/home.html`, `httpdocs/subscription.html`, `install/INSTALL.md`.
- New relative to `main`: `routes/etfService.js`, `services/etfCredentials.js`, `httpdocs/etfService.html`, `httpdocs/js/etfAccess.js`, `httpdocs/js/etfService.js`, `sql/etfServicePhase2_test.sql`.
- New evidence: the five specified `change/WA_etfService_*` directories.

Phase 1 and the D04 correction are superseded by Phase 2; Phase 2 UI hashes are superseded for the service page/script by the UI correction; Phase 2 `routes/etf.js` and `etfCompare.html` are superseded by the inventory-symbol correction. The exact final worktree hashes match the latest applicable manifests:

| Final operational file | Exact delivered SHA-256 |
|---|---|
| `server.js` | `c22b5a486760b2446292a67d48a7e4a8c9a8905189c4d7cf1a2be7dd8b1893ea` |
| `routes/etf.js` | `6064abd5d0679ad90ba1d70cebbf9563d265268c2c87eed8f1813cc77a565200` |
| `routes/etfService.js` | `3239c7d197faf0089940439f3421a82afadd3ec910fe0fa03c1005825dd5294f` |
| `services/etfCredentials.js` | `030201426a02bd6a0c86f784eb580c9e6024878478a26d7199478095c4f21d9d` |
| `httpdocs/etf.html` | `cdd55b1c8d81cf23c65f102d5a34bfd61bcb1807d22c8ec620bc6d8206923184` |
| `httpdocs/etfCompare.html` | `47f3181e31f5ea2f50fb709c2a2eba442595a0aa64e991c7982b9c5802a6074e` |
| `httpdocs/etfService.html` | `ccb9ffe24c9dd58f889c6a8ff0b0e6ebb39e2f3dd01a363ed18d9835db046962` |
| `httpdocs/home.html` | `2e835ab848f5511e8bac27fbd1e87a689a698e5db42339aff7cc0744315dca52` |
| `httpdocs/subscription.html` | `a2aca7e4dccefe7bb352b89d05db45deda07f4541b158cfb6cadd5be8d754c78` |
| `httpdocs/js/etfAccess.js` | `4931f83baa5a24b84f5ce5dc631e54ae9dd2ed6e71daf67f02b21089feb51eba` |
| `httpdocs/js/etfService.js` | `8608d73e31f9f97490c9b2ccbe23e877bb9b8cd818dab23f810260ac69c7216f` |
| `sql/etfServicePhase2_test.sql` | `3b5cf6395b8485aa321d55b638ac205c862eff036a6fda5a51dbe755f4c1016b` |
| `install/INSTALL.md` | `c1659ad4fa07847cce3238e33c1b319c29c1aaaa8e0a04de40cbfb98167c7310` |
| `.vscode/settings.json` | `0b6125cfdc7657bad30fe7bfff142d115c30e41a9eae32958e8fca7c040dc46c` |

The latest manifest chain accounts for the operational ETF files. `.vscode/settings.json` is an unrelated, unmanifested difference. No unexplained source difference was found beyond that unrelated setting; however, “explained” does not mean functionally acceptable or owner-approved.

### Level 2 — Structural comparison

- `server.js` adds the credential router before ordinary ETF usage tracking and retains authentication, entitlement, no-store, existing ETF mount and central middleware order.
- `routes/etf.js` retains manual CRUD/activity handlers, replaces shared provider keys with the credential adapter, adds readiness to provider-dependent handlers, adds revisioned cache handling, retires `/config`, and adds the DB-only inventory-symbol route.
- New credential modules contain registry selection, encryption/keyring, provider verification/request adapters, status/readiness, lifecycle management, safe error output and mutation rate/concurrency controls.
- ETF/home pages retain existing navigation and add approved service/readiness choices. The new service page retains light-mode declarations, fixed provider instruction links, masked inputs, accessible dialogs and text-only dynamic rendering. The final correction fixtures verified request equivalence across save, compare, test, replace and remove.
- Subscription text moves ETF from Diamond to Premium. The test SQL adds the provider/credential tables and changes only the guarded test `AppT` row.

No removed baseline handler, page control or data route was identified without either a retained equivalent or an intended ETF-scope change. ETF-IR-002 is the material behavioral preservation failure within otherwise accounted-for source changes.

### Level 3 — Functional impact examination

**Not satisfied.** ETF-IR-001 introduces cross-application availability risk through transaction/pool interaction. ETF-IR-002 changes baseline partial/fallback semantics without a demonstrated explicit approval reference. ETF-IR-006 is unrelated to the approved task. These prevent a Standard #1 preservation disposition.

### Level 4 — Independent functional testing

Bounded synthetic security, UI, cache, ownership and inventory tests passed as recorded above, while the new concurrency test failed as ETF-IR-001. Accepted local/browser/staging results remain valid only for their tested scenarios and do not cover pool saturation. No visual browser rerun was justified after owner acceptance because no new visual concern was identified.

### Level 5 — Final deliverable verification

HEAD, recorded origin identity, clean tracked worktree state and exact final worktree hashes were verified. The reviewed operational files are the committed candidate files. The production migration ZIP and private selective-record ZIP are separate, unavailable artifacts and are not covered by this final-file verification.

**Consolidated B.1 result: FAIL.** Source extent and final identity are established, but functional preservation and independent failure-path testing do not pass.

## 9. Release, migration and rollback disposition

The additive two-table schema and separate encryption key support a non-destructive code rollback. Owner evidence reports production at 76 tables, three seeded required/active providers, zero credential rows, old ETF entitlement unchanged and a distinct production key. Those facts were not independently queried and no secret was inspected.

Required release order after corrected independent review:

1. Correct ETF-IR-001 and resolve ETF-IR-002 through the owner-controlled A→B→C→D process.
2. Rerun only the targeted concurrency, failure/fallback, safe-message and regression checks listed here.
3. Independently verify the exact production entitlement/migration artifacts still intended for use.
4. Deploy corrected code while the old production entitlement remains unchanged.
5. Verify exact deployed commit, startup identity, production database identity and corrected behavior.
6. Only then, with separate owner authorization, execute the guarded entitlement activation and verify exactly one expected row.

Rollback after activation must restore the prior ETF entitlement row before or together with deployment of `main`; otherwise Premium users could reach the baseline shared-provider-key implementation. Preserve the new tables and production encryption key through the rollback/recovery window. No wholesale database replacement or destructive table drop is required. Selective user-record import remains a separately approved database action with its own preflight and rollback.

## 10. Preserved evidence, deferrals and residual risk

- Preserved: accepted Phase 1 token verification; D01–D05; Phase 2 navigation, credential and workflow acceptance; inventory-symbol correction acceptance; D06 security checks; D07-A and controlled D07-B evidence; ST-01–ST-03; exact staging candidate Live/startup identity; owner-reported production schema post-checks.
- Not executed and not reclassified: lower-membership live denial test.
- Preserved deferrals: ServicePlanT/ServicePlanResourceT tracking project and One Tree findings.
- Provider account terms, licensing and quota policy remain provider/user residual risks, not implementation certification.
- The GET Compare endpoint permits `nocache=true` and `rows=all` without its own request limiter. Because calls consume only the authenticated user's credentials, this is primarily self-quota/resource risk, but it should be included in operational monitoring and the ETF-IR-002 failure/caching retest rather than expanded into a provider redesign.
- Existing browser `localStorage` token use remains governed by the separately deferred D08 modernization and was not introduced by this feature.

## 11. Final conclusion

The personal-credential architecture is materially stronger than shared provider keys and most security boundaries are implemented correctly. The candidate is not production-ready because the rejected-credential path can deadlock the shared database pool, and because provider plan/quota handling has not met the strengthened functional-preservation approval requirement.

**Final recommendation: FAIL / HOLD.** Prepare a narrowly scoped correction, preserve the accepted test record, run the specified synthetic concurrency and fallback regressions, review the separate migration artifacts, and return the corrected exact candidate for independent release review. A future PASS would still require owner acceptance and separate authorization for merge, deployment, entitlement activation and any data migration.

---

**Restriction confirmation:** No source file, pre-existing document, Git metadata, GitHub item, Google Drive item, database, provider account, credential, Render service or branch was modified. No commit, merge or deployment was performed. This report is the only authorized project write.
