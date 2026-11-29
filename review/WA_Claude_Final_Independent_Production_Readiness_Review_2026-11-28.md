# Wonderful Apps — Final Independent Production-Readiness Review (Claude)

**Reviewer:** Claude (Anthropic), independent design engineer
**Date:** November 28, 2026
**Responds to:** `WA_Final_Independent_Design_Engineer_Review_Request_2026-11-28.md`
**Status:** REVIEW ONLY. Not an approval, merge/deploy/migration authorization, or test authorization. I changed nothing in Drive, GitHub, Render, databases or devices, and executed no WA code. I copied Drive text into a private scratch area only to search it.

---

## 0. Scope, evidence classes and limitations

**Evidence classes used below:** **[S]** source I read firsthand in the Drive copy · **[R]** executed results reported in WA records (not witnessed by me) · **[D]** aggregate facts from the Nov 27 production dump (counts and settings only; no personal values recorded here) · **[U]** unverified.

**Read:** root `README.md`; the review request; my Nov 23 review; `WA_PR009_M15_Consolidated_Acceptance`; `WA_Release_Gates_After_PR009`; Decision Register v1.0 (D01–D14); `change/M03-C01_M04_familyTree.js_verification.md`; `server.js`; `services/stage6Environment.js`, `clientIp.js`, `loginIpLimiter.js`, `loginLimiter.js`, `browserSession.js`; `routes/users.js`, `routes/tnna.js`, `routes/ftPrivacy.js`; `routes/familyTree.js` (full text extracted and searched; routes, helpers and guards read in detail); production dump `wappsHelioProductionDump.sql` (Nov 27 export).

**README §0 acknowledgement:** I did **not** read Core v1.0, Detailed v0.4.1, Delivery Process v1.1, `CLAUDE.md` or `TechSummary.md` in this session. This report assesses security and production risk, **not** conformance to the programming standards.

**Not read (deliberately or unavailable):** the Codex reports (independence); PR009/PR010 detail records, Stage 6 hosted-evidence files, `sw.js`, `subscriptionService.js`, `loginVerification.js`, `administratorAccess.js`. **GitHub and Render are not accessible to me**, so branch HEAD, deployed bytes, auto-deploy setting and production health are **[U]**. I computed no hashes.

**Version evidence (corroboration only):** Drive modified times — `routes/familyTree.js` and `routes/ftPrivacy.js` Nov 24 19:34 UTC (matches the C01/M04 package date); `users.js`, `tnna.js`, limiter services Nov 25–26; `server.js` Nov 26 23:34; `stage6Environment.js` unchanged since Nov 23. `package.json`/`package-lock.json` (Sep 13) and `.node-version` (Oct 23) are unchanged, so **no dependency change since my Nov 23 review** by Drive timestamps. Line references below are approximate (from my text extraction); route and function names are authoritative.

---

## 1. Executive opinion

| Decision | Opinion | Confidence |
|---|---|---|
| **`reviseLogIn` → `main` integration** | **CONDITIONALLY READY** | Moderate-high for source-level claims; none for hosted/GitHub state |
| **Production deployment / DB cutover** | **NOT YET READY** (conditions in §4; none requires redesign) | Moderate |

**Merge conditions (all cheap):** (1) Render `wapps` auto-deploy from `main` verified OFF, or merge to a non-deploying holding branch, with later deploys by pinned commit SHA; (2) release manifest verified on the exact merge commit (§3, E1); (3) the owner records a disposition of **FR-01** below. FR-01 is pre-existing, so it does not worsen with the merge; it must be decided before the code is made reachable to new users.

**Why not "ready" for production:** FR-01 needs an owner decision; the genuine-data conversion script and its first real-shape dry run do not yet exist; the rollback bundle is not assembled; the environment/ingress checklist is not completed; one native 401 path and one Apple-browser path are unproven.

**Bottom line on prior blockers:** the three release-blocking Family Tree defects from Nov 23 (IR-01/02/03) are **corrected or effectively contained in the current source**, and IR-05, IR-06 and most of IR-10 are corrected. The remaining work is mostly release preparation, plus **one new material finding (FR-01) that the cross-tree containment does not touch.**

---

## 2. Prior findings disposition and new findings

### 2.1 My November 23 findings

| ID | Disposition | Basis | Condition / residual |
|---|---|---|---|
| **IR-01** cross-tree review/merge | **Contained with condition** | [S] `ONE_TREE_CROSS_TREE_ENABLED = false` is a **source constant** in `ftPrivacy.js` (not an environment switch — better than I proposed: configuration cannot re-enable it). `requireCrossTreeOneTreeEnabled()` is called from `resolveOneTreeTarget` (used by `GET /one-tree/review`, `POST /one-tree/merge`, `POST /use-existing-person`) and from `POST /privacy/one-tree/unlock/:personID`. Source-Tree membership is checked before the global target lookup. [R] 52/52 loopback checks, 8/8 DB checks. | Release gate: constant must be `false` in the release commit (E1). Containment of *merge* is not containment of *cross-tree access* — see FR-01. |
| **IR-02** relationship routes self-grant membership | **Corrected and evidenced** | [S] `POST /relationships` calls `requireRelationshipPersonInTree` (exact `FamilyTreeID`+`PersonID`, `FOR UPDATE`, sorted lock order) for **both** Persons before any write; the old membership `INSERT` is gone. `POST /related-person` validates the focal Person the same way; its only membership insert is for the newly created Person. The three shared-parent/sibling routes operate only on tree-scoped relationship rows. [R] 100/100 loopback, 17/17 DB. | None blocking. |
| **IR-03** extra `same` decisions | **Corrected** (moot while merge is suspended) | [S] `/one-tree/merge` builds the allowed set from the freshly generated review and rejects unknown, duplicate, outdated or non-candidate entries. [R] 47/47, 15/15 DB. | Re-verify before any re-enablement in `oneTreeM`. |
| **IR-04** privacy-state race | **Contained** | Merge unreachable while suspended. | Reopening trigger: any re-enablement. |
| **IR-05** login/second-factor attempts | **Corrected and evidenced** | [S] `users.js` `/login`: input type checks; per-account fence + DB-backed counters (`loginLimiter.js`: 5 password failures, 3 email issuances / 15 min, HMAC-keyed by user ID); challenge carries `FailedAttempts`; shared verifier used by web and TNNA. [R] 46/46 plus owner acceptance. | Residuals: FR-02 (account lockout), FR-03 (`/register`). |
| **IR-06** HTTP cache vs network-first | **Corrected** | [S] `server.js`: `Cache-Control: no-cache` for `.html/.js/.mjs/.css` and `manifest.json`; `no-store` on all authenticated API prefixes including early errors. [R] 27/27 offline; D05-A/B. The candidate's own `no-cache` also protects the *rollback* direction for resources already cached from the candidate. | Verify headers once on the hosted candidate (S1). |
| **IR-07** production guard / deploy hazard | **Guard sound; operational gate still open** | [S] `stage6Environment.js` unchanged and fail-closed (release gate, DB host/port, name/user pattern and blocklist, TLS, pool 1–5, one exact HTTPS origin). The blocklist **rejects `wapps_production`** as the new DB name/user, which is correct and means the cutover needs a *new* name. It compares configuration to configuration; it cannot detect a wrong-but-consistent DB. [U] Render auto-deploy, actual origin, actual DB identity. | Gates G-ENV and E2 (§4). |
| **IR-08** administrator transfer | **Accepted residual, with runbook text** | Design strong in my Nov 23 read; no hosted transfer evidence. | Acceptable only as break-glass **prohibited until a separately authorized staging round trip**; runbook must state manual recovery (restore `IsAdministrator` in DB and `ADMIN_USERNAME` in Render). Legacy production `UsersT` has **no `IsAdministrator` column** [D], so conversion must initialize it (M07 shows sole admin ID1 [R]). |
| **IR-09** reset/login IP provenance | **Accepted residual / deferred** | [S] `clientIp.js` trusts `CF-Connecting-IP` only when `WA_TRUST_RENDER_CF_IP=1` **and** (production) release gate **and** `WA_PRODUCTION_CF_INGRESS_VERIFIED=1` **and** origin match; one occurrence of the header only. `loginIpLimiter.allow` returns `true` when the flag is off or provenance is unverified — no shared-proxy bucket. | **Recommendation: launch with `WA_LOGIN_IP_LIMIT_ENABLED` and `WA_PRODUCTION_CF_INGRESS_VERIFIED` both unset.** Account/challenge/email quotas still apply; for ~17 users the per-IP quota adds little. Enable only after every ingress path is proven (reopening trigger: observed distributed abuse). |
| **IR-10** security headers | **Mostly corrected** | [S] `nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy`, HSTS (canonical host only, no `includeSubDomains`). CSP absent (D08 deferral). | HSTS max-age is one year and cannot be recalled; acceptable with Render-managed TLS. Rollback must keep HTTPS. |
| **IR-11** input hygiene | **Login part corrected; wider scan insufficient evidence** | [S] `/login` type-checked; Family Tree routes I read coerce IDs with `Number()`. | Non-blocking: one 1–2 h static scan of `.query(` calls receiving raw `req.body`/`req.query` objects (look for `SET ?` / `WHERE ?` patterns). Defer. |
| **IR-12** refresh reuse | **Accepted residual — note D09 deviation** | [S] `browserSession.rotate`: a consumed token returns 401 but the session is not revoked. D09 says to contain *confirmed* replay by revoking the affected session. | Owner records either "deviation accepted for release" (my recommendation; hostile replay and cross-tab races are not distinguishable yet, D09 says details are open) or a post-release fix. |
| **IR-13** DB conversion | **Partly addressed; production-specific gates remain** | [R] M03–M14 bounded synthetic rehearsal (66/74/66 tables, 17/17 entitlements, recovery of nine tables). [D] Production snapshot (Nov 27): 17 users, 15 subscription rows, 6 Trees (2 Active, 4 Merged), 158 Persons, 136 images, 10 contacts, 4 tree-merge records, 546 legacy login-challenge rows, 3 TNNA users / 29 refresh rows. | Gates G1–G5 (§4). |
| **IR-14** pool headroom | **Accepted residual** | Guard caps pool at 5; ~17 users. | Watch for pool errors in the first 72 h. |
| **IR-15** hygiene | **Partially open** | [S] `httpdocs/etfAPItest.html` is still present (Nov 9). No `_COPY`, SQL, `.env`, `.bak`, `.zip` or `.md` files found under `httpdocs`. | Decide in E1: exclude it from the release or confirm it is authenticated and harmless. Run the one-time `git ls-files` checks for dumps and `_COPY`. |
| **IR-16** one-tree unlock, plaintext keys, dump custody | **Contained / accepted by D06 / custody open** | Unlock suspended [S]. Plaintext, recoverable codes are an explicit owner acceptance (D06). Currently **0 Persons are flagged private** in production [D], so the privacy-code machinery protects nothing today. | Dumps hold live codes, hashes and personal data: keep them gitignored (pattern `*Dump.sql` matches the current names) and out of any deployable artifact. |
| **IR-17** public email/geocode | **Deferred (D11)** | No change. | Monitor cost and spam. |
| **First-Tree enrollment path** (from C01/M04 report) | **Effective authorization is NOT sufficient** | See FR-01. | Owner decision required. |

### 2.2 New findings (material only)

| ID | Sev | Finding and evidence | Impact | Disposition |
|---|---|---|---|---|
| **FR-01** | **High** (privacy; pre-existing; not addressed by C01/H02) | **Family Tree membership and read access are effectively open to every Family Tree-entitled account.** [S] `GET /familytree/tree-search` returns names, birth data and the **`FamilyTreeCode` of any Person in any Tree**, with no membership check. `GET /familytree/persons/search` returns names, gender, birth/death/place data, current city/state and `OldestFamilyTreeCode` for any Person. `POST /familytree/enter-code` gives the caller full membership of any Tree from the code alone (no approval, no invitation). `POST /familytree/use-existing-person` with no source Tree inserts the caller into the Tree of **any** `personID` (this is the "preserved first-Tree enrollment path"). The privacy response filter's `redactPerson` keeps names and Tree codes for private Persons. Per-Person routes then authorize by membership, so a new member can read, edit and delete non-private Persons, contacts, events and images. [D] Production settings `DevelopmentMode=1`, `AllowNewDevelopmentTrials=1`, `DevelopmentTrialDays=30`; Family Tree requires plan 3 and development trials are plan 3 [D]; `/users/register` is open [S]. Chain derived from source, **not executed**. | Any registrant who can receive email can obtain Family Tree access within minutes and read living relatives' data across all Trees. IR-02 and C01 fixes stop *non-members* acting across Trees but this makes membership itself non-exclusive. | **Owner decision (§5).** Not a merge blocker (pre-existing; the merge reduces exposure). **Blocker for any launch with open registration/trials.** Acceptable for an invited-user launch **only** with trials off and a recorded risk acceptance. |
| **FR-02** | Medium (availability) | Per-account limiter (5 failures/15 min) means anyone who knows a username, including the administrator's, can keep that login locked. Password reset is a separate path [S]. | Break-glass access could be denied during cutover or rollback. | Accept; runbook note: use password reset or a DB-level recovery; monitor. |
| **FR-03** | Low–Medium | `POST /users/register` is unauthenticated, unthrottled, and reports whether a username/email exists. With trials on it is also the entry point for FR-01. | Account spam, enumeration. | Accept for a ~17-user beta; with trials off the impact is mostly row growth. |
| **FR-04** | Low | TNNA logout revokes the refresh token, not the already-issued 8 h JWT (no session ID in it); web logout is immediate. | Stolen native JWT usable up to 8 h. Password change/reset revokes all. | Accept (D10 preserves native design). Reopening trigger: a lost-device report. |

---

## 3. Further testing recommendations

**Explicit conclusion:** no further *development* test of the authentication, Family Tree authorization, PWA forward path, ingress limiter, or PR009 recovery logic is justified. Accept and do not repeat: R10/R14/R15; T12 90/90; T06 3/3; environment 40/40; auth 46/46; H02 100/100 and 17/17 DB; H03 47/47; C01/M04 52/52; FP03 40/40; PR006 26/26 and 40-request DB check; PR010 27/27; PR009 M03–M14 and the corrected worker 6/6. My source reading corroborates the corrections they describe. Their remaining limits (native loopback adapter, synthetic data, static fixture) are documented and do not justify repetition.

**Executed results vs suggestions:** nothing below has been run by me; all rows are suggestions.

| ID | Requirement / gap | Why prior evidence is insufficient | Stimulus / environment | Expected | When | Effort |
|---|---|---|---|---|---|---|
| **E1** (retrieval, not a test) | Exact candidate identity and release manifest | Brief says deployed bytes and HEAD are not asserted | Owner, read-only: `git rev-parse` of branch and candidate; `git diff --stat` against `927bb33`; blob hashes of `familyTree.js`/`ftPrivacy.js` vs the C01/M04 final SHA-256 in the verification report; `grep ONE_TREE_CROSS_TREE_ENABLED`; `git ls-files` for `*dump*`, `_COPY`, `.env`, `.bak`, `etfAPItest.html`; confirm `package-lock.json` unchanged | Cross-tree constant `false`; no private artifacts tracked; only expected files differ | Pre-merge | 0.5–1 h |
| **E2** (retrieval) | Render `wapps` and environment facts | IR-07 unverified | Owner, read-only dashboard: auto-deploy setting, current deploy commit, instance type, health-check path, custom domains, **names** (not values) of env vars; privately snapshot current values for rollback | Auto-deploy OFF (or switched OFF before merge); origin and alias list known | Pre-merge | 0.5 h |
| **G1** | **Genuine-data conversion** (WA-PR-009 / IR-13) | PR009 proved the method on 17 synthetic accounts; it cannot show real-data defects (unique keys, merged-Tree history, 546 legacy challenge rows, FK/logical relationships, reference tables, R2 key consistency) | Once the **production-specific** migration script is written and reviewed: restore a fresh production dump into an **isolated, offline** local MariaDB (never an internet-connected rehearsal), run the script once, run the validation queries | Row counts and mappings reconcile; 17 users all have `UserSecurityT`; 17 entitlements per M02; admin flag set; all FKs/uniques pass; zero legacy challenge/unlock/refresh usable | Pre-cutover (the same script and queries are then used at cutover) | 4–6 h (script authoring is separate development) |
| **S1** | Hosted candidate: headers, cache, 401 matrix, session smoke | Hosted evidence predates the final PR006/PR010 server changes; M15 lists this as an open gate. **Skip if staging already runs the candidate commit and records exist.** | One staging session at the exact candidate commit: (a) `Cache-Control` of `/js/waPlatform.js`, `/manifest.json`, `/sw.js`, `/home.html`; security headers; (b) unauthenticated requests to each protected prefix return 401; missing/foreign `Origin` on `/users/refresh-session` and `/users/logout` returns 403; (c) web login/logout, remembered login with one rotation, replay of the old refresh value returns 401 | As designed | Pre-cutover | 1.5–2 h |
| **NS1** | Native 401-on-refresh and login smoke (R18 gap) | Cutover invalidates **all** TNNA refresh tokens (3 users). R18 accepted before the auth-message changes and 429 response were added; the "401 → login screen" path is not device-proven | Staging APK, Android: log in; change that staging account's password via the web (revokes refresh); reopen the app; then log in again; once, deliberately wrong password | Clean return to login, no loop or crash; new login works; the new 429/401 messages display sensibly | Pre-cutover | 0.75–1 h |
| **SF1** | Apple Safari (D07 matrix, never tested) | Safari unavailable in earlier rounds | One Apple device on staging at candidate commit: login, remember-me, one refresh, logout | Same as Chrome | Pre-cutover **or** owner records acceptance and the first post-cutover validation login is done on an Apple device | 0.5 h |
| **RB1** (retrieval) | Rollback bundle identity | M15: "full deployable rollback artifact assembly pending" | Assemble from commit `d92ef54` plus the corrected worker (SHA-256 `5479f5fe…`, generation v13); verify checksums and that the deployed `sw.js` is the corrected one. No new browser test | Hashes match records | Pre-cutover | 0.5 h |
| **Optional** | Wider `.query(` static scan (IR-11) | Not performed | Static scan only | List of any raw-object queries | Deferred | 1–2 h |

If the owner chooses to **fix FR-01 in code** (see §5): requires A→B→C→D, targeted HTTP negative tests (non-member cannot learn a Tree code; join requires code or invitation; legitimate join still works; no writes on rejection) and one regression of the first-Tree onboarding flow; estimate 4–8 h. That would be a new critical-blocker reassessment under the 40-hour rule, not a quiet addition.

---

## 4. Path forward

**Phase 0 — evidence and decisions (no code, ≈1–2 h owner time).**
1. E2 (Render facts) and E1 (identity/manifest).
2. Owner decides FR-01 (§5). If an invited-user launch is chosen, also decide whether to set `AllowNewDevelopmentTrials=0` on the **current** production `SystemSettingsT` now as interim protection. It is a one-row, reversible, owner-run change; I could not check `main`'s code, so confirm `main` reads that key before relying on it. It changes onboarding (new users get no trial), so it is the owner's call. I do not consider existing production exposure an emergency (17 users, zero private Persons, requires an authenticated entitled account), but this is the cheapest control available.

**Phase 1 — development acceptance / merge.** No new tests. Merge to `main` only after E1, E2 and the FR-01 recording. If auto-deploy cannot be switched off, merge to a holding branch instead. Afterwards deploy only by **pinned commit SHA**. Note that if auto-deploy were on, the fail-closed guard would normally stop the new build from starting rather than corrupt data, and Render normally keeps the last healthy deploy; do not rely on either.

**Phase 2 — production preflight (parallelizable).**
- **G-ENV:** non-secret checklist, owner-approved: new DB name and user (pattern `wapps_[a-z0-9_]+`, **not** on the blocklist, so not `wapps_production`); DB host/port 3306; `DB_SSL=required`; session time zone `+00:00`; `DB_CONNECTION_LIMIT` 1–5; one canonical HTTPS origin equal in `APP_PUBLIC_ORIGIN`, `PUBLIC_BASE_URL`, `WA_PRODUCTION_ORIGIN`, `WA_ALLOWED_ORIGINS`; decision on aliases (`wapps.helioho.st` and the Render hostname are in the legacy CORS list but are **not credentialed**, so users arriving on an alias will fail session calls — redirect or retire them, and confirm which origin the production TNNA APK uses); fresh independent `JWT_SECRET`; mail and R2 variables; `WA_PRODUCTION_RELEASE_GATE` set **last**; IP-limit flags unset (§2.1, IR-09).
- **G-DB (G1):** production migration script (not the synthetic runner) reviewed, then the offline dry run. Initialization list: `UserSecurityT` for all accounts; `UsersT.IsAdministrator` plus matching `ADMIN_USERNAME`; all new tables including `LoginRateT`/`LoginIpRateT` and reference data (`AppT`, `SubscriptionPlanT`, `SystemSettingsT`, `PromoCodeT`, `TNNAVersionT`); legacy grants and promo history preserved; **deliberate** production values for the three trial settings; no staging identities or data.
- **G-ROLL:** RB1; allocate cache generation numbers deliberately (candidate v12, rollback worker v13, so any *second* forward attempt needs **v14 or higher**); written rollback window policy (§5).
- **S1, NS1, SF1** from §3.
- **Runbook, not another plan:** the owner-reviewed cutover/rollback document with exact commands, owners, timings, user notifications, and the stop triggers below. It must state that administrator transfer remains prohibited and cross-tree features remain suspended.

**Phase 3 — restricted cutover (maintenance window, separately authorized).**
1. Notify users; **suspend the Render `wapps` service** (the simplest absolute way to stop web, TNNA and in-app jobs; check for any other writer such as direct DB sessions).
2. Fresh consistent backup; verify checksum, custody and an isolated restore.
3. Run the reviewed script into the new DB; run the G1 validation queries (counts, mappings, FK/unique, entitlements, admin, no usable legacy secrets).
4. Set env (gate last); deploy the pinned SHA; confirm the startup log shows verified identity, UTC and pool.
5. Owner validation **before notifying users**: administrator login, one ordinary login, one TNNA login, one Family Tree read, header probes, error-log review. If a true pre-exposure check is wanted, a second Render service on a different approved origin pointed at the new DB can serve as a validation twin; I treat it as optional because it adds configuration risk.
6. Separate owner decision to reopen; notify.

**Phase 4 — monitoring (72 h).** Startup/identity log, 5xx on `/users/*`, pool errors, mail delivery of codes, lockouts, TNNA refresh failures; a daily DB-level sanity query.

**Stop / no-go triggers (before reopening).** Any mismatch in user, security-row or entitlement counts; admin not recognized; FK or unique failure; unverified backup restore or custody; unexplained guard refusal; wrong headers or non-HTTPS origin; rollback bundle hashes not matching; any open critical blocker (stop and reassess, per README).

**Rollback triggers and model (after reopening).**
- *Before the first non-owner write:* simple rollback — keep the original DB untouched, redeploy `d92ef54` with the saved environment and the corrected worker, restore old DB credentials, keep HTTPS, issue a fresh secret and scrub credentials as rehearsed.
- *After real writes:* **stop the line**, freeze writes, replay only the nine supported tables, and treat any change in another table as an owner decision. Do not claim universal reverse migration, and do not resume writes if safe recovery is not possible.
- Triggers: sustained 5xx on login, failed administrator login, data anomalies, pool exhaustion, or codes not being delivered because of something other than a mail-provider outage.

**Deferred (record, do not reopen):** `oneTreeM` redesign, key hashing (D06), CSP and token storage (D08), geocode/email controls (D11), IP limiter enablement, `.query(` scan, refresh-reuse containment (D09), administrator-transfer hardening, TNNA JWT revocation on logout.

---

## 5. Owner decisions needed

1. **FR-01 disposition.** *Recommended:* launch as an **invited-user beta** — set trials off (interim now, and deliberately in the new DB), grant access by admin, **record explicit acceptance** that every Family Tree-entitled account can find and join any Tree, with the trigger "before any public registration or opening of trials, replace code-discovery and join-by-code with an approval or invitation model" (early in `oneTreeM`). *Alternative:* fix before launch (4–8 h, reassessment). If the owner intends open registration with trials at launch, I rate FR-01 a **release blocker**.
2. **Merge mechanics:** auto-deploy OFF vs holding branch; deploy by pinned SHA.
3. **Production identity:** new DB name/user, canonical origin, alias redirect, and the origin the production TNNA APK uses.
4. **IP limiter:** leave disabled at launch (recommended).
5. **Rollback window policy:** accept that after the first non-owner write only nine tables are replayable; define the maximum time or event for simple rollback.
6. **Residual acceptances with triggers:** D09 refresh-reuse deviation (IR-12); TNNA JWT valid up to 8 h after logout (FR-04); administrator lockout (FR-02); open registration enumeration (FR-03); Safari — test (SF1) or accept; `etfAPItest.html` — exclude or confirm.
7. **Confirm the critical-blocker rule:** if FR-01 is deemed a blocker, or G1 exposes a data defect that cannot be fixed within the ceiling, stop and reassess rather than waive.

**Disagreements with the team's working conclusions:** (a) I do not accept "effective authorization is sufficient": the containment is real for cross-tree *merge*, but FR-01 shows the Tree boundary itself can be crossed by any entitled account. (b) The brief treats the first-Tree enrollment path as a policy; the policy may be intended, but the code-discovery routes undermine the premise that a Tree code is a shared secret. (c) I would **not** add further synthetic PR009 rehearsal; the one justified new rehearsal is the first dry run of the *production-specific* script on a restored real-shape copy. (d) I recommend leaving the IP limiter off rather than certifying ingress paths now.

*This report is not authorization to merge, deploy, migrate, change configuration, or run any test.*
