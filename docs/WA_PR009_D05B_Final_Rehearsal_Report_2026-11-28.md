# WA-PR-009 / D05-B — Final rehearsal report

**Date:** November 28, 2026  
**Disposition:** Operational rehearsal concluded; bounded database migration and recovery PASS; reverse PWA cache preservation FAIL; formal release acceptance pending.

## 1. Scope and authority

Combined database migration and PWA transition rehearsal resumed from the November 27 suspension checkpoint. Preserve the accepted M03, comprehensive snapshot correction, production v9 authentication, protected functionality and service worker results. This report records the conversation's executed evidence and supplied rehearsal source, not a new production authorization. The authoritative root README, standards and complete formal M01–M09 acceptance matrix were not independently reopened for this report; exact requirement-by-requirement sign-off remains pending. No planning-budget reconciliation was performed.

The owner executed operations in the isolated synthetic environment only. No authoritative WA files, GitHub, production database, Render service, main or deployment were changed by the assistant. All source inspections were read-only. The installed rehearsal runner intentionally wrote only to disposable candidate/recovery databases and rehearsal state.

## 2. Environment and checkpoint

| Item | Value |
|---|---|
| Rehearsal root | `C:\WA_Rehearsal\PR009` |
| Runtime | `C:\WA_Rehearsal\runtime\node.exe`, v24.22.1 |
| MariaDB | 12.3.4, loopback 127.0.0.1:3308 |
| Data directory | `C:\WA_Rehearsal\PR009\db-data` |
| Application origin | `http://localhost:8080` |
| Source | `wa_pr009_source` (66 tables) |
| Candidate | `sql5838929` (74 tables, local only) |
| Recovery | `wa_pr009_recovery` (66 tables) |
| v9 snapshot commit specified by controller | `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e` |
| v12 snapshot commit specified by controller | `927bb3330218f4a5c763e827796e331ef4cfe1db` |

Snapshot verification and M03 were previously accepted; not rerun. The launcher verified firewall rules, dedicated runtime, synthetic accounts and database identity on each startup. The candidate and rollback profiles use separate credentials and JWT secrets. Actual secret values are intentionally excluded.

## 3. Executed results and evidence

| Area | Result | Evidence |
|---|---|---|
| Resume MariaDB/v9 | PASS | Startup ready on 3308; v9 at 8080; firewall and DB identity verified |
| Browser state recreation | PASS | User confirmed login, unsaved 173.0 dated Nov 23, second Activities window; v9 and unrelated caches present |
| v9 stop / pre-migration | PASS | No listener on 8080; user confirmed no newly created unsaved record |
| M04–M08 bounded migration | PASS | `run-rehearsal.ps1 -Action migrate`; 17 subscriptions: 5 unchanged, 10 updated, 2 inserted; 62 candidate and 63 recovery declared foreign keys checked |
| Mapping reconciliation | PASS within supplied plan | 66 source, 74 target, 63 direct copy mappings; 3 source exclusions and 11 target exclusions accounted for |
| Source preservation | PASS | Runner compared source row fingerprints and auto-increment floors before commit; later recovery rechecked source |
| Identity uniqueness | PASS | 17 users, 17 distinct IDs, usernames and emails; sole administrator ID 1 |
| Privacy state | PASS | One private person in each DB; pending contact/network/privacy requests retained, zero still valid; zero candidate legacy unlocks |
| Candidate startup | PASS | Firewall-isolated v12, verified database identity |
| Legacy web protected reads/writes | PASS | Activities, session-status and refresh HTTP 401; stale Weights POST HTTP 401; TOKEN_INVALID_OR_EXPIRED |
| Rejected write integrity | PASS | Candidate retained exactly the three original user 40 weight records |
| Forward PWA | PASS | v12 activated; v9 cache removed; 41 entries in v12; unrelated marker unchanged |
| Unsaved form | PASS | Existing v9 dialog retained date and 173.0 through forward transition and rejected save |
| Fresh v12 login and protected data | PASS | User 40, Diamond through 2030-12-31, three weights and Synthetic walk association |
| Browser session | PASS | SecurityVersion 1, non-remembered session 227, created 15:15:40 UTC, expires 23:15:40 UTC |
| TNNA legacy refresh | PASS | Zero unrevoked legacy tokens before fresh TNNA login; actual legacy refresh returned 401 |
| TNNA fresh login / access | PASS | User 40; access and refresh issued; /tnna/me succeeded; opt-in false |
| TNNA refresh rotation / replay | PASS | Replacement token issued; superseded token 401 |
| TNNA logout | PASS | Logged out; revoked refresh returned 401 |
| Legacy TNNA verification | PASS | Original synthetic challenge returned 401 invalid verification request |
| Family Tree expiration enforcement | Source inspection PASS; runtime limitation | Contact, privacy and network handlers reject expired matching requests before updates |
| Web logout | PASS within scope | Home Not Logged In; session 227 revoked 15:47:08 UTC; no usable refresh tokens; Login Required dialog |
| Post-cutover exercise | PASS | Transaction committed representative update, delete, insert and sequence advancement |
| Bounded recovery | PASS | 63 declared FKs checked; no unsupported changed tables; recovery replay and original source checks passed |
| Rollback startup/authentication | PASS | Verified rollback profile and recovered database; fresh v9 login; Diamond shown |
| Reverse PWA | PARTIAL PASS / FAIL | v9 activated, v12 cache removed, unrelated cache and marker deleted |
| Recovered application data | PASS | v9 shows 173.0, 171.0, 174.0; IDs 1,2,4; Synthetic walk retained; chart and deltas correct |
| Final DB comparison | PASS | See section 5 |
| Shutdown | PASS | Logged out; Chrome/Workbench closed per procedure; ports 8080 and 3308 no longer listening; normal MariaDB shutdown |

The direct-copy exclusions are AdminSubscriptionGrantT (retained in recovery, candidate entitlements reconciled), LoginVerificationT and FTPrivacyUnlockT (not copied). Nine target tables are initialized empty: LoginVerificationT, FTPrivacyUnlockT, AdminTransferAuditT, LoginIpRateT, LoginRateT, PasswordResetRateT, PasswordResetT, WebRefreshTokenT, WebSessionT. UserSecurityT and AdminTransferStateT are explicitly initialized. The runner asserts 17 security records, one control record, 12 recovery legacy grant rows, ownership, sequence floors and auto-increment safety. Preliminary floor DDL occurs outside the migration transaction; never automatically retry a failure.

## 4. Synthetic identities and recovery scope

Verified user IDs: 1, 40, 42, 43, 44, 45, 48, 49, 51, 52, 53, 54, 55, 56, 57, 58, 61. All use the wa_m02_NNN alias pattern. Exact installed subscription fixture was validated by the runner; the pasted JSON tail was malformed, so the full approved production entitlement mapping and staging-ID exclusion list were not independently reconciled.

Recovery detected changed candidate tables: LoginRateT, LoginVerificationT, NotificationConsentHistoryT, TNNADeviceT, TNNARefreshTokenT, TNNAUserT, TrackUsageT, UserSequenceT, UserUsageT, WebSessionT, WeightsT. The runner classifies allowed changes and either replays compatible data or excludes authentication state; this is not a claim that all 11 tables were copied. Recovery is bounded to approved fixture tables, not arbitrary production writes.

## 5. Final record evidence (UserID 40)

| WeightID | Date | Original source | Candidate | Recovery | UserWeightID |
|---|---|---:|---:|---:|---:|
| 1001 | 2026-11-20 | 170.0 | 173.0 | 173.0 | 1 |
| 1002 | 2026-11-21 | 171.0 | 171.0 | 171.0 | 2 |
| 1003 | 2026-11-22 | 172.0 | absent | absent | 3 (source only) |
| 1005 | 2026-11-23 | absent | 174.0 | 174.0 | 4 (candidate/recovery) |

UserSequenceT NextID for WeightsT: source 3, candidate 4, recovery 4. The post-cutover exercise was executed by the approved runner, not UI CRUD. The earlier rejected stale save of 173.0 on Nov 23 did not insert a record; the later deliberate 174.0 insert is distinct.

## 6. Defect and limitations

Reverse cache preservation FAILED. See companion defect report. The existing v9 activation deletes all same-origin Cache Storage entries except its own; v12 limits cleanup to numbered WA caches. No corrections were made.

Open evidence limitations (not executed PASS):

- Expired matching-token contact/network/privacy endpoint rejection: fixture stores placeholder hashes without retained matching raw tokens. Database checks and source inspection passed; no fixture mutation performed.
- Direct replay of revoked v12 web access token and separate web legacy verification endpoint were not executed. Password-reset endpoint testing not established. Logout showed zero usable refresh tokens, but also zero historical token rows; issuance/deletion history not proven for this non-remembered session.
- TNNA backend tested directly; no full Android-device acceptance or immediate invalidation of already-issued TNNA access token after logout was demonstrated.
- Account uniqueness checked; no comprehensive independent unique-index audit. Full production-data/staging-only identity mapping reconciliation not established.
- Reverse rejection of a still-live v12 credential was not exercised: normal v12 logout preceded rollback. Fresh rollback authentication passed.
- No comprehensive One Tree development/security work reopened; deferred findings retained. No release or migration authorization inferred.

## 7. Shutdown and preservation

MariaDB normal shutdown November 28 at 11:40:45 local time; final LSN 21264574, transaction ID 6998. Six aborted-connection warnings at 09:18:17, 10:54:42 and 11:39:05 (two each) align with stopping the source, target and recovery app profiles. Consistent with open connection pools at termination; no independent proof of corruption, and integrity checks passed. Record as shutdown observation, not a new blocking defect.

Preserve PR009 directory, three databases, snapshots, logs, phase.json, migration-state.json, local-settings.json (restricted; never distribute), firewall rules and existing evidence. No cleanup/reset/re-execution authorized. Both application and database stopped; Incognito closed per shutdown procedure.

## 8. Evidence locator and disposition

Evidence is in November 27–28 conversation and owner-held rehearsal environment. Source excerpts uploaded Nov 28: 142912 (rehearse.cjs), 143642 (plan.json), 152302 (TNNA routes), 152522 (users login), 154559 (Family Tree handlers), 160517 (v9/v12 sw.js). Key screenshots: 145553 (legacy read rejection), 150737 (unsaved form), 151201 (POST 401), 151638/151757 (v12 login/weights), 154802/155036 (logout/gate), 163158/163342 (rollback login/weights), 163744 (final logout). Console/SQL outputs recorded in conversation. This report is a synthesis, not an independently collected raw evidence archive; source uploads are not duplicated in this package.

**Recommended disposition:** accept bounded migration/recovery evidence; retain reverse PWA defect as unresolved release consideration; formally reconcile authoritative requirements and decide targeted follow-up or explicit risk acceptance before production cutover. No unconditional production release recommendation. Owner approval pending; budget not reconciled.
