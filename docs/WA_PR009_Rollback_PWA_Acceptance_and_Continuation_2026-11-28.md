# WA-PR-009 / D05-B — Rollback PWA correction acceptance and continuation

**Date:** November 28, 2026  
**Status:** Targeted correction acceptance PASS; production release pending.  
**Scope:** Owner-approved reduced Step A scope: adopt applicable v12 service-worker logic in a separate v9 rollback baseline; one targeted real-browser reverse cache-preservation test. Preserve all original evidence. No production, main, candidate or database changes authorized.

## 1. Authority and evidence

Read-only references: root `README.md` §0; Core Standards v1.0; Detailed Standards v0.4.1 (WA-CACHE-001, WA-PRESERVE-001, WA-REVIEW-001); Decision Register D07/D13/D14; `standard/WA_File_Development_and_Delivery_Process.md` v1.1; `docs/WA_PR009_D05B_Final_Rehearsal_Report_2026-11-28.md`; `docs/WA_PR009_Rollback_PWA_Defect_2026-11-28.md`; `docs/WA_PR009_Continuation_Handoff_2026-11-28.md`; `docs/PR009/rehearsal-acceptance.md` and `docs/PR009/m02-approved-scope.md`. Original detailed M02 specification is referenced by the latter, but was not independently reopened for this addendum. Applicable Core Standards CS-01/02/03/07/08/09/10/11/12; no server/API/DB changes (CS-04/05/06). This addendum does not replace the original reports or imply global compliance.

The confirmed defect is original v9 activation's deletion of all other origin caches. The approved correction incorporates applicable v12 code, including numbered WA-only deletion, scoped cache reads, fresh precaching, revalidation and fallback, preserving v9's exact resource inventory (41 entries) and bypass rules; no v12-only auth module is added. Original v9 Git commit `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e`, blob `0e668142a52341d20d9fc0aab838bce7df2d6b20`; v12 commit `927bb3330218f4a5c763e827796e331ef4cfe1db`, blob `a1e8b62fa925345f99e2595217fd837acd020cdc`. Only `httpdocs/sw.js` replaced in separate rollback copy. No source changes to WA's current operational tree.

## 2. Exact artifact identity and custody

- Original correction ZIP: `WA_PR009_Rollback_PWA_Correction_2026-11-28.zip`; SHA-256 `b5118dfb4e3ee27475a9487a0c1c66ee759f61406342c4489c1739b4b701fb7a`.
- Corrected worker SHA-256 `5479f5febfc3a4965b9ef75083564085788761f25bea2701731c30efff6c1cbb`, verified by owner on package copy and installed disposable `test-v9/httpdocs/sw.js`.
- Pinned v9 original LF SHA-256 `ecc8e71d8bc68de4fb8620160e812a3cc887379c19b2e27b02fd6b31ae4eacab`.
- Authoritative v12 LF SHA-256 `1a1799e2edda8a0199e8b35406793517c6ffb657205280cb113451cf1ee550a5`; owner test copy SHA-256 `2d715b49cd16058eb2f777d0e28166cd21ca28064e9df2fe328a5d2f65279f45` exactly matches independently calculated CRLF conversion of that authoritative file. The actual local file bytes were not independently retrieved.
- Owner workspace `C:\WA_Rehearsal\PR009_Rollback_PWA`; `test-v9/httpdocs` and `test-v12/httpdocs` are disposable copies; original PR009 remains stopped and preserved. The test copy is not a complete deployable application baseline. Retain original pinned full v9 snapshot and original correction ZIP for reconstruction. Archive the unchanged original ZIP as supporting evidence under `change/PR009_Rollback_PWA/` (not an operational source installation). Original ZIP contains full source, unified diff, per-file verification, original Step B evidence, checksums and instructions. Do not extract its httpdocs into active WA. Production release artifact assembly and exact full baseline verification remain a separate future release prerequisite; ensure v13 is not allocated to another release before use.
- Step B recorded PASS for pinned blob identity, exact v9 resource inventory, syntax (isolated Node 22.16.0), diff apply byte identity and mocked activation. These are not browser tests. No additional broad regression tests were authorized or conducted.

## 3. Executed real-browser evidence

Chrome Incognito, same origin `http://localhost:8081/`, Python static server bound to 127.0.0.1, no MariaDB or Express backend. V12 page loaded; HTTP 501 for POST refresh-session and offline-session notice were expected in static fixture, not authentication acceptance. Owner confirmed v12 activated, controlled page, 41 entries, unrelated cache and exact sentinel. Normal F5 after switching server to corrected v9; no manual cache clearing/unregistering requested. Owner supplied following final Console output:

```json
{
  "workerState": "activated",
  "controlled": true,
  "cacheNames": [
    "wa-pr009-unrelated-test",
    "wonderful-apps-cache-v13"
  ],
  "v12Removed": true,
  "v13Present": true,
  "unrelatedCachePreserved": true,
  "unrelatedMarker": "PR009 unrelated cache marker"
}
```

| Assertion | Result |
|---|---|
| Worker activated | PASS |
| Page controlled | PASS |
| Obsolete v12 cache removed | PASS |
| Corrected v13 cache present | PASS |
| Unrelated cache preserved | PASS |
| Exact marker preserved | PASS |

**6/6 PASS, bounded.** The two formerly failed cache-preservation assertions now pass in the corrected fixture. The original v9 reverse transition remains recorded as FAIL for unrelated cache preservation. No full corrected-v9 backend, auth, offline, cache collision, cross-browser or other broader regression acceptance was performed; preserve all original accepted evidence. Static server exited following Ctrl+C, per owner output; final port listener check and Chrome closure not independently confirmed. No PR009 database restart or write requested.

## 4. Formal requirement reconciliation — M03–M15

The installed `docs/PR009/rehearsal-acceptance.md` enumerates M03–M15 (not just M01–M09 as earlier handoff shorthand suggested). The following is evidence triage, not a new test or unconditional sign-off. Preserve accepted prior assertions; do not repeat them. D05-A/N01–N08 preserved as directed.

| ID | Recorded evidence / disposition | Outstanding evidence or boundary |
|---|---|---|
| M03 | Prior package, snapshot and isolated schema preparation accepted | Preserve; no rerun |
| M04 | Prior v9 baseline login, weights 170/171/172, second tab and exclusion of other user's 180 accepted; cache activation/41 entries accepted | Private-response cache inspection not explicitly substantiated in consolidated report; seek earlier evidence first |
| M05 | Bounded migration PASS; source fingerprints, mapping, subscriptions, sole administrator row, security initialization | Preserve accepted results |
| M06 | 74-table target and declared FK checks, bounded mapping/identity/privacy evidence PASS | Matching-token runtime expiration checks not executed; full index/logical relationship and genuine data validation not certified |
| M07 | Old web JWT rejected, fresh user 40 login, TNNA legacy refresh rejected; sole admin identity DB checked | Separate legacy web challenge and revoked web access-token replay not executed; separate fresh admin authentication/ordinary access distinction evidence to locate; password reset not established |
| M08 | Subscription fixture 5 unchanged/10 updated/2 inserted accepted | Full approved entitlement reconciliation including ID61, IDs63/64 exclusion and genuine staging-only ID mapping not independently evidenced in consolidated report; check existing plan/evidence first |
| M09 | TNNA backend refresh rejection, login, me, rotation/replay, logout and legacy verification PASS within scope | Not full Android-device acceptance or immediate old access token invalidation |
| M10 | Forward PWA, unrelated marker, unsaved form retention and rejected write PASS | Preserve original results |
| M11 | Fresh candidate login and protected data, stale read/write 401, no unintended insert PASS | Verify prior CSP/CDN/Console and private-cache URL examination evidence, second-tab exact assertions before considering additional tests |
| M12 | Controlled synthetic update/delete/insert and sequence advancement PASS | Preserve; not UI CRUD; verify other-user row 1004 from existing evidence if needed |
| M13 | Bounded recovery, source preservation, recovered data and fresh v9 login PASS | Reverse live v12 credential rejection not exercised; old TNNA refresh rejection in rollback not established; unsupported-table behavior and full genuine-data recovery not blanket certified |
| M14 | Original v9 activation and fresh rollback login PASS, unrelated cache preservation FAIL; separately corrected v9 cache-only test 6/6 PASS | Corrected baseline not full backend deployment; original FAIL retained |
| M15 | Original rehearsal shutdown and retained documents; this addendum records correction | Final listener precheck, remaining evidence reconciliation, production maintenance, consistent fresh backup/restore, ingress and independent release review pending |

## 5. Next action

Resume at the first unresolved *evidence* item in the formal matrix, M04 private-response Cache Storage inspection, together with the related M11 evidence check. Retrieve previous D05-A/PR009 cache URL evidence before proposing a new runtime test; do not restart stopped PR009 or infer that static fixture validates protected requests. In parallel with the next appropriate environment precheck, confirm no listeners on 8080, 8081, 3308. Then proceed one outstanding requirement at a time, combining related tests where safe. Original M02 scope and approved subscription matrix control future exact entitlement validation; consult before live queries. Preserve all deferred One Tree findings, SVG single-record issue, CDN trust, backup-file and hosted-release limitations. No planning-budget reconciliation. No source change, database operation, merge or deployment authorized by this addendum. Owner installation of this documentation and final release decision remain separate.
