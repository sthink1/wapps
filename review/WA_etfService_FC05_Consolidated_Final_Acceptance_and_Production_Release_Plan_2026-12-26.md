# Wonderful Apps — etfService FC-05
## Consolidated final acceptance and production release plan

**Date:** December 26, 2026  
**Status:** Final corrected candidate accepted in staging by owner; recommend approval of FC-05. Production release remains on hold until the separately authorized release gates below.  
**Suggested manual installation:** WonderfulAppsRender/review/ (local and authoritative Google Drive); review record, not an application change. No new Git commit is needed solely for this report.

## 1. Authority and evidence

Active development authority: My Drive/WonderfulAppsRender; local C:\AppProjectwDB\WonderfulAppsRender, branch etfService. Repository sthink1/wapps. Production worktree C:\AppProjectwDB\WonderfulAppsProduction on main is protected until owner authorizes release.

Apply root README §0, approved Core v1.0, Detailed v0.4.1, Decision Register v1.0, File Development and Delivery Process v1.2 §B.1 and applicable CLAUDE.md/TechSummary.md guidance. Preserve the owner-controlled A→B→C→D process and previously accepted results. This is an acceptance and planning record only, not a new correction package.

Evidence consulted in the project and conversation:
- WA_etfService_CD07_Consolidated_Acceptance_and_Verification_2026-12-24.md.
- December 22 independent engineering reviews, December 22/23 addenda and December 24 final independent engineering reviews (Claude and Codex); retain their original historical findings.
- WA_etfService_FC03_Targeted_Independent_Review_Instructions_2026-12-25.md and each reviewer's FC03 Targeted Independent Engineering Review dated December 25.
- WA_etfService_FC03_Inventory_Supplement_Independent_Review_Instructions_2026-12-25.md and each reviewer's FC03 Inventory Supplement Independent Engineering Review dated December 25.
- December 25 Inventory Reconciliation package evidence and owner-provided localhost PDF (INV-A–C).
- Owner terminal results, independent read-only GitHub comparisons and Render screenshots, December 26; owner reports of ST-F01–F04 and cleanup.
- December 22 test and production dump snapshots, previously reviewed by independent reviewers; the Drive listings still identify those dated copies. They are not proof of present production data or complete release preflight.

## 2. Exact accepted candidate

| Item | Evidence |
|---|---|
| Original branch baseline/main | 904fc714f6cdb87f566bd3be5e8324656d98175f |
| Previous staging acceptance | fc3b2ce |
| December 24 correction commit | a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40 |
| Final candidate | ef40d8e8595ca149f89357e77110d4e961378452 |
| GitHub etfService | independently verified same final candidate |
| GitHub main | independently verified still 904fc71 at FC-04 |
| Staging service | wapps-stage6-test, My Workspace, https://wapps-stage6-test.onrender.com |
| Deployment | Render screenshot: ef40d8e Live, December 26, 8:50 AM |
| Environment | startup logs 8:50:07 AM: WA_ENV=staging; database identity verified |
| Expected database | wapps_test_v2, previously verified configuration; logs confirm identity guard not literal database name |
| Production configuration | separately configured encryption key, owner confirmed earlier; current production identity and backup to be checked before release |

FC-04-A verified the correct worktree, four tracked replacements, no staged files, and six exact local SHA-256 values against both reviewers. FC-04-B independently checked GitHub branch identity, complete 35-path incremental change list and source agreement with synchronized Drive: six files match after explicit CRLF-to-LF normalization. Git blob bytes differ from Windows raw hashes by line ending conversion; exact local raw evidence remains separate.

| File | Raw installed SHA-256 |
|---|---|
| routes/etf.js | 5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1 |
| httpdocs/etfCompare.html | a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084 |
| httpdocs/etfActivity.html | ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5 |
| install/INSTALL.md | 7e0bb915dadf0731470131322c464f881f2c3a907b3cb33954e475b86afc0a4e |
| utils.js | cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556 |
| dbConnection.js | 461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60 |

Commit ef40d8e includes four modified paths, 23 correction evidence files and eight review documents (35 rather than proposed 27). No unexpected operational path or backup was included in that incremental commit. Owner had previously accepted publishing review and test-data evidence; repository visibility remains deferred. Do not rewrite Git history or make a corrective commit solely for this difference. Full cumulative release path review remains a preflight gate; the incremental check is not a secret scan of all Git history.

## 3. Consolidated acceptance

| Evidence | Disposition |
|---|---|
| Phase 1 Tiingo trial, negative-token and no-store checks | Accepted; historical scope preserved |
| Phase 2 per-user encrypted provider credentials, database required-provider registry, account setup, credential compare/replace/remove, Premium design and manual-record access | Accepted; activation separately authorized |
| D01–D07, UI-03, inventory-symbol endpoint and earlier ST-01–ST-03 | Accepted at tested versions; do not repeat generally |
| CD-01 | Actual test DB allocator at pool 1 and 5, 20 unique IDs per pool, rollback and cleanup accepted |
| CD-02 | Concurrent sales/oversale and 3-record cleanup accepted |
| CD-03 | Final Weights/Activities/Budget concurrency and update verification accepted; 14 test records deleted and zero remaining |
| CD-04/INV01 | Historical evidence retained; partial aggregate policy explicitly superseded by December 25 Option A |
| CD-05 | Compare cache control and session checks accepted |
| CD-06 A–F | Inactive provider removal/security and restoration accepted |
| CD-07 | Consolidated accepted evidence and later independent closure retained |
| FC-01 | PASS-BOUNDED: actual MariaDB 12.3.4, pool 1/5, 148 successes, 12 deliberate negative outcomes, zero unexpected failures, 48 actual retries in pool-5 A–C; IDs/holdings/rollback reconciled. Reduced schema caveat retained |
| FC-02 | PASS-BOUNDED: owner browser cache/partial handling and detected-session cleanup; 25/25 synthetic Compare cases, no blanket browser/account-switch/TTL verification |
| INV-A/B/C | Accepted: complete category arithmetic, incomplete China/grand values N/A with full cost, displayed/printed content; complete grand totals covered in fixtures. Additional footer/header-only PDF page deferred |
| FC-03 | Both independent reviewers: FR-01, FR-02, Inventory Option A CLOSED; PASS WITH CONDITIONS, no new material blocker |
| FC-04-A/B/C | Exact precommit, GitHub sync and final Live staging environment verified as above |
| FC-04-D ST-F01 | Owner confirmed deployed purchase and sale successful; both test transactions deleted |
| FC-04-D ST-F02 | Owner confirmed expected actual comparison and cache behavior |
| FC-04-D ST-F03 | Owner confirmed expected session invalidation values |
| FC-04-D ST-F04 | Owner confirmed Inventory reconciliation and print verification |

ST-F01–F04 are owner-reported actual staging acceptance, not separately executed by the coordinator. No new raw console transcript or PDF was supplied for those four cases; do not invent detailed measurements. Previous actual and simulated results remain distinguished.

### Independent review and strengthened Standard #1

Both reviewers closed the authorized corrections. Claude independently reproduced original simultaneous sale failures and ran corrected sales on MariaDB 10.11.14 in addition to Codex's MariaDB 12.3.4 evidence. Both independently reran the 18-case Inventory fixture; Claude's own 1,500 randomized datasets/4,511 aggregate rows had zero reported reconciliation/availability/styling violations. All four FC-03 reports are retained. The exact package-level tests and structural reports remain in the change evidence directories.

| B.1 level | Disposition |
|---|---|
| Complete original/final source comparison | PASS, independent line/hunk explanations and exact patch reconstruction, zero unexplained differences within reviewed correction scope |
| HTML/CSS/JS structural comparison | PASS, relevant controls/dependencies and unrelated appearance preserved |
| Functional impact examination | PASS; authorized sale retry, session cleanup, Option A accounting; unrelated functionality preserved |
| Independent functional/regression tests | PASS-BOUNDED; actual engine runs, models, owner local browser and staged owner testing distinguished |
| Installed deliverable/manifest verification | PASS for available files and manifests; delivery ZIPs unavailable to reviewers, historical developer archive evidence retained |

Limitations: reduced FC-01 fixture unique constraint differs from actual production schema; bounded retry exhaustion and unrelated DB errors remain possible. Some connection failure paths modeled, not actual engine tests. Detected session transitions are covered; idle undetected changes and prior print/copy artifacts cannot be withdrawn. Quota and browser/elapsed TTL limitations retained. Claude did not reread all standards in the supplemental review; Codex consulted applicable documents. No fresh provider pricing/legal review, broad security certification or production execution claimed.

## 4. Release prerequisites and non-goals

Retain completed production schema preparation: 76 tables, three provider rows, no credential rows at time of prior preparation, existing Diamond entitlement unchanged (historical owner evidence). Do not rerun schema creation. Test and production have distinct encryption keys. Do not copy test credentials or whole test dump. Keep One Tree, tracking plans, native apps, broad standards corrections, repository privacy and deferred lower-membership live-denial checks separate. No new programming correction recommended.

The production SQL scripts were reviewed and rehearsed independently in disposable MariaDB. Preserve original files and guards:

| Script (sql/) | Reviewed raw SHA-256 |
|---|---|
| etfServicePhase2_production_schema.sql (completed preparation; do not rerun) | 257d7de0e66c1621a8afebcbae2e15b90f99b6e1e4199a73e5bb429c9a548dea |
| etfServicePhase2_production_entitlement.sql | 5c2273f4f4655af8f366c83ad1912227f57a6b344ef1a17d5f8a89c16b9ff2f1 |
| etfService_eg_production_records.sql | 7574422fcc0d153801ff921d11f48d06b35f88517f2174de48a7e3eb9bf15a97 |
| etfService_eg_production_records_rollback.sql | acb12b899b15d853e0155fdc8bf09d2c3f374311b41c944210ee6e4972571ff7 |
| etfService_production_entitlement_rollback.sql | 93dd762e345446defc881eded016628d605d5151b81dcd7f038a49dd86c625e6 |

The import rehearsal committed 1 category, 5 symbols, 5 activities (11 business records), plus one sequence row with value 5; next allocation was 6 in the fixture. Wrong identity/database, collisions, existing sequence, duplicate import and injected failure refused or rolled back without partial writes. Guarded reversals refused modified rows, advanced sequence, or additional dependencies. Activation and reversal affected one row in the fixture. No production execution is authorized by this evidence. phpMyAdmin client behavior was not tested; use a compatible one-session stop-on-error client and stop on any uncertain outcome.

## 5. Proposed production release gates (owner executes)

### PR-01 — Readiness and verified backup
- Identify current production Render service actually serving wonderfulappscompany.com; confirm production origin, current Live baseline, main identity, auto-deploy behavior, production database and separately generated production encryption-key variables without revealing values. Confirm earlier baseline and staging remain unchanged; do not assume the service name from historical notes.
- Create fresh, dated, verified production DB backup (schema and data) before merge/deploy; retain privately and verify database identity, readable complete export, expected table structure and recovery capability. Existing December 22 snapshots are historical; ask owner to confirm fresh dump authoritative and inspect it first before requesting narrow read-only live checks for post-dump/current-state information.
- Verify completed schema and required provider registry, current Diamond entitlement and current credentials state without disclosing secret values. Verify reviewed SQL hashes and rollback availability as needed. Check cumulative main-to-candidate path inventory, unexpected operational files or public backup/secret risks; keep known owner-approved review/test evidence distinction. No full historical secret audit implied.
- Identify production rollback target (current verified Live commit) and understand synchronization/import/activation order. Stop for drift, missing backup, wrong environment, missing production key, schema mismatch or unresolved release blocker.

### PR-02 — Owner merge and code deployment (separate approval)
- With approved PR-01, owner merges exactly accepted etfService ef40d8e into main from production worktree, preserving baseline and verifying ancestry and complete candidate tree. Prefer fast-forward only if ancestry and tree identity permit; do not improvise conflict resolution. Confirm production auto-deploy consequences before push. No change to staging branch until release accepted.
- Verify production Live commit, production environment/database guard and public origin. Perform narrowly targeted service health and existing Diamond manual/provider-readiness checks; avoid unnecessary new provider calls. Keep Diamond entitlement in force throughout code verification. Known temporary display/enforcement mismatch before activation is a documented sequencing condition.
- If code fails, stop and restore the approved production deployment/code through owner-controlled rollback; do not change entitlement or restore a whole DB unnecessarily.

### PR-03 — Selective eg test-record import (separate approval)
- Only the previously approved 11 test business records (1 category, 5 symbols, 5 activities) plus required sequence row. Exclude the later China/KCAI acceptance fixtures, other test users' new activity, encrypted tokens and unrelated tables.
- Fresh current database and user identity, fixed-ID collision, sequence and dependency preflight; coordinated quiescence of relevant writes; fresh backup/recovery checkpoint if data changed since PR-01. Validate exact reviewed script and guarded rollback, ensure one-session stop-on-error client.
- Execute approved import once; verify exact 1/5/5/1 state, sequence 5, no unrelated changes; if any outcome uncertain, inspect committed state before retry. A collision or guard refusal is a stop condition, not permission to edit IDs or overwrite records. Rollback only on separate authorization and matching guards; do not consume a real sequence just to verify rehearsal's next-ID result.
- If owner elects not to import, document explicit deferral before advancing; prior owner wish is to retain eg's approved records.

### PR-04 — Premium entitlement activation (separate approval)
- Only after corrected production code verified Live and PR-03 completed or explicitly deferred. Confirm correct production DB, expected old single entitlement row and fresh guarded change/rollback conditions.
- Owner executes exact reviewed entitlement script, one batch; verify affected row = 1 and exact Premium/B and development availability state as intended. Stop on guard refusal or uncertain outcome. Do not expose personal API keys.
- Verify targeted access with entitled Premium user, missing-key manual access versus provider-dependent gating, and appropriate denial where a suitable account exists. Lower-membership live denial remains deferred unless a suitable authorized account is available. Avoid repeated provider loads.
- If rollback needed after activation, restore Diamond entitlement before or together with restoration of old code; never leave expanded Premium access on old shared-key code. Coordinate any selective-import reversal separately, with quiesced writes and exact guards.

### PR-05 — Final production acceptance and project closure
- Record production Live identity, environment, backup references, each approved execution and exact postchecks, any deferrals, final production health and owner acceptance.
- Only after owner separately approves closure, reconcile local production worktree and authoritative Google Drive, preserve all reports, and decide whether to retire etfService worktree/branch. Do not delete a branch, remove staging service or begin WA plans project before owner decision.

## 6. FC-05 recommendation

FC-01 through FC-04 and the final Inventory correction have accepted outcomes. Both independent reviewers report closure with release conditions; no identified new implementation blocker. Recommend FC-05 acceptance and proceeding to PR-01 only. Production remains on HOLD until the gates and explicit authorizations are recorded. No changes to authoritative source, GitHub, Git state, Render, production or test databases were made by the coordinator in preparing this report.
