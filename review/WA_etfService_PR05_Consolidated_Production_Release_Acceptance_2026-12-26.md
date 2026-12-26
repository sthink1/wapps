# Wonderful Apps — etfService Consolidated Production Release Acceptance

**Report ID:** WA-etfService-PR05  
**Date:** December 26, 2026 (America/New_York)  
**Disposition:** Production release accepted by the project owner on December 26, 2026 (PR-05-A). Administrative closeout and recovery-backup completion remain pending.  
**Repository:** sthink1/wapps  
**Accepted application commit:** `ef40d8e8595ca149f89357e77110d4e961378452`  
**Intended permanent path:** `review/WA_etfService_PR05_Consolidated_Production_Release_Acceptance_2026-12-26.md`

## 1. Scope, authority and evidence

This report consolidates previously accepted evidence; it does not repeat execution of accepted tests or certify all Wonderful Apps functionality or security. The owner carried out authorized installations, deployments, SQL operations, browser checks and Git operations. The assistant's access to WA remains read-only.

The approved Core Standards v1.0, Detailed Technical Standards v0.4.1, Decision Register v1.0, root README, CLAUDE.md, TechSummary.md and file-development/delivery process v1.2 (including strengthened Standard #1) governed the development and correction packages. The README, delivery process, December 9 two-worktree operating procedure, CD-07 report and FC-03 independent reports were reconsulted for PR-05. The established A→B→C→D process, exact-source comparisons, owner-controlled installation, separate release approvals and previously accepted evidence remain authoritative.

Evidence is distinguished as owner-reported live results, independently reviewed bounded test results, exact file checksums, and read-only repository verification. No fresh comprehensive application, database, backup-restore, security or local-to-Drive equality test was performed for this report.

## 2. Released functionality

- Encrypted per-user ETF service credentials for Tiingo, Finnhub and Massive; separate staging and production encryption keys.
- Database-driven active and required provider configuration, personal account setup instructions, credential verification/replacement, comparison, connection testing and removal as approved.
- ETF membership access at Premium and above, including during Development Mode. Provider-independent functions remain available when provider credentials are absent; dependent functions are gated.
- User-specific ETF category, symbol and investment records; scoped inventory-symbol endpoint; approved comparison cache with incomplete-result handling and detected session-transition invalidation.
- Transaction-safe sequence allocation and bounded MariaDB snapshot-conflict retry for the approved paths, including ETF sales; related limited corrections to Weights, Activities and Budget.
- Final Inventory Reconciliation Option A: maintain recorded costs and show N/A for incomplete category/grand-total valuation and performance, rather than publish inconsistent partial aggregates. Complete scopes reconcile displayed value minus displayed cost to displayed increase/decrease; percentage is computed from displayed cost, with appropriate N/A treatment for zero cost. Raw aggregate rounding can differ from the sum of independently rounded category displays.

## 3. Development, independent review and staging dispositions

| Checkpoint | Accepted disposition |
|---|---|
| Phase 1/2, UI-03, D01–D07 | Accepted targeted functionality and security outcomes, including separate provider accounts and inventory-symbol correction. |
| CD-01 | 20 concurrent allocations at each pool limit 1 and 5; 20 unique IDs each, rollback verified, temporary sequence removed. |
| CD-02 | Purchase and simultaneous sale checks accepted; competing oversale rejected; three unique transactions and remaining holding verified; test rows removed. |
| CD-03 | Initial ER_CHECKREAD snapshot-isolation failures investigated and corrected; five concurrent creations and weight/activity-link and budget recurrence checks accepted; 14 identified test records deleted, no matching primary test records remained. |
| CD-04, CD-05 | Inventory and Compare accepted, including print and cache coverage; CD-04 partial-aggregate policy superseded by final Inventory Option A. |
| CD-06 / CD-07 | Inactive provider removal and cross-user isolation, restored provider configuration and credentials, consolidated local correction evidence accepted. |
| FC-01 | PASS-BOUNDED: actual MariaDB 12.3.4, snapshot isolation ON and REPEATABLE-READ; pool sizes 1 and 5; 148 successful HTTP requests, 12 intentional unsuccessful requests across both suites. No duplicate committed transaction IDs in tested workloads; actual rollback and snapshot-retry evidence. |
| FC-02 | Accepted Compare partial-result retention, cache non-admission for incomplete data, complete-result reuse and session invalidation tests. |
| FC-03 | Targeted Claude and Codex independent reviews accepted; final sale retry and Compare correction closed within scope; Inventory supplement accepted. Review conditions retained and addressed through release gates. |
| FC-04 / FC-05 | Six installed-file SHA-256 checks matched, candidate committed and synchronized, staging acceptance and final release planning accepted. |
| ST-01–ST-03 | Earlier targeted staging checks accepted. |
| ST-F01–ST-F04 | Targeted final staging transaction, Compare/cache, session invalidation and Inventory reconciliation/print checks accepted; owner removed the two ST-F01 test transactions. |

Final corrections: December 25 FR-01/FR-02 and Inventory Reconciliation corrections are part of the accepted candidate. Exact comparison evidence and package manifests reside under the existing change directories; the earlier review reports remain preserved. The two December 25 targeted independent reports and the Codex Inventory supplement are retained under review/. Earlier independent findings are not presumed resolved simply because deployment occurred.

FC-01's reduced disposable schema used a fixture-specific unique key; tests establish bounded engine/allocator evidence, not full-schema exhaustive concurrency coverage. Simulated begin/rollback/uncertain-commit/retry-exhaustion conditions remain simulated. The existing browser, provider and elapsed-TTL limitations remain recorded in the independent reviews. Some reviewed ZIP archives were unavailable to independent reviewers; installed source and available manifests were checked.

## 4. Production release acceptance

| Gate | Evidence and outcome |
|---|---|
| PR-01-A | Owner verified production readiness including a separate production encryption key. PASS. |
| PR-01-B | Owner created `wapps_production_v2_Dump_2026-12-26_PreRelease.sql`; prior backup verification accepted. Preserve this exact dated backup separately. No new restore rehearsal is claimed. |
| PR-01-C/D | Production provider/credential tables present, InnoDB verified, merge ancestry exit code 0, production auto-deploy enabled. PASS. |
| PR-02 | Owner fast-forwarded main from 904fc71 to ef40d8e and pushed. Render wapps-production reported ef40d8e Live and WA_ENV=production, database identity verified. Targeted owner browser check passed. |
| PR-03 | Selective eg records migration committed via Render Shell using the reviewed file and a single database connection; independent database verification passed. Application-level checks completed in PR-04-D. |
| PR-04-A | Verified exact entitlement migration hash, production database identity, 76 tables, original AppT row, active Premium plan, and three required active providers. PASS. |
| PR-04-B | Exactly one AppT row affected, correct revised fields verified before commit; commit confirmed. PASS. |
| PR-04-C | Independent post-commit database verification, owner reported all expected results. PASS. |
| PR-04-D | Owner reported all targeted production browser checks performed as expected for eg (Diamond), egalvin (Platinum) and sthink (administrator), including migrated records, credential separation, entitlement and user isolation. PASS. |
| PR-05-A | Owner formally accepted the consolidated production release on December 26, 2026. Accepted. |

### Production database change evidence

Production schema preparation preceded deployment; 76 base tables were verified. Do not rerun schema preparation. No wholesale database replacement was performed.

The first phpMyAdmin selective import attempt reported Committed=0, all inserted-row counts zero; subsequent read-only checks showed no collisions. The local direct connection attempt reported ER_ACCESS_DENIED_ERROR. These attempts were not represented as successful imports. After the successful Render Shell identity and checksum checks, the owner enabled Maintenance Mode and executed the reviewed migration. Final preflight matched the intended user and found no collisions. Reported result: Committed=1; categories=1; symbols=5; transactions=5; sequence rows=1. Independent post-check: cost $9,350.71, sequence value 5, zero credential rows, old minimum plan 4. Maintenance Mode was then disabled.

The retained records were the eleven approved December 22 eg investment test records (one category, five symbols, five purchases), plus the sequence row. The owner identified these as test data to retain. Later China/KCAI reconciliation fixtures were intentionally not imported. No existing non-test-user records, API credentials or subscription assignments were copied by the selective migration.

The initial post-deployment non-admin disablement was explained by the existing AppT development-availability setting, not treated as a code regression. Before activation, the ETF row was (AppID=8, AppKey=etf_investing, MinimumPlanID=4, CostCategory=D, Active=1, DevelopmentAvailable=0). After guarded activation it is (8, etf_investing, 2, B, 1, 1). The production preflight and post-check confirmed these expected values; owner browser tests then confirmed access. Global Development Mode and individual memberships were not changed by this update.

### Production configuration at accepted release

| Setting | Confirmed disposition |
|---|---|
| Render | wapps-production, accepted commit ef40d8e Live |
| Environment | production |
| Database | wapps_production_v2; 76 tables |
| Encryption | separate production key, configured and owner verified; no key material recorded |
| Entitlement | Premium minimum, category B, active and development-available |
| Maintenance | disabled |
| Auto-deploy | On Commit enabled, as owner reported |
| Staging | wapps-stage6-test, accepted candidate tested against wapps_test_v2 |

## 5. Reviewed production migration and rollback identity

| SQL path | SHA-256 |
|---|---|
| sql/etfService_eg_production_records.sql | 7574422fcc0d153801ff921d11f48d06b35f88517f2174de48a7e3eb9bf15a97 |
| sql/etfServicePhase2_production_entitlement.sql | 5c2273f4f4655af8f366c83ad1912227f57a6b344ef1a17d5f8a89c16b9ff2f1 |
| sql/etfService_eg_production_records_rollback.sql | acb12b899b15d853e0155fdc8bf09d2c3f374311b41c944210ee6e4972571ff7 |
| sql/etfService_production_entitlement_rollback.sql | 93dd762e345446defc881eded016628d605d5151b81dcd7f038a49dd86c625e6 |

Forward file hashes were reported verified in Render Shell before execution. The rollback hashes match the final prepared correction artifacts; rehearsals are prior accepted evidence, not live production rollbacks. Retain the reviewed scripts and do not execute any now. Recovery requires a separately authorized, impact-aware rollback plan: current user writes may make the guarded rollback refuse, and restoring an old full backup can discard later legitimate changes. Code rollback and database/configuration rollback must be assessed together.

## 6. Repository and evidence retention

Fresh read-only GitHub comparison during PR-05-A returned identical main and etfService, ahead=0, behind=0, total commits=0, no file differences; main matched the full accepted commit. This establishes no unique committed branch history on the remote at that check. It does not establish clean local worktrees, preservation of ignored or untracked files, or current Drive equality.

Owner-approved public-repository posture is unchanged; no secret material, full database backups, encryption keys, environment file contents, or private records should be included in this documentation package.

Retain the existing pre-release backup, accepted reviewed source, correction manifests, independent review reports, guarded scripts, and separate protected recovery material. PR-05-B preparation does not assert that the post-release backup is already created or verified.

## 7. Boundaries and outstanding matters

Release acceptance is bounded to the agreed etfService scope. Carry forward the deferred direct live entitlement test for a Premium-only member and below-Premium member, actual elapsed cache expiration and provider-count limitations, free-account quotas/provider availability, browser/observable session transition limitations, the accepted header/footer-only print-page observation, and separately deferred unrelated WA findings. The decision to leave GitHub public remains deferred for reconsideration, not a security clearance.

No new application changes, migrations, deployments or repeated regression tests are warranted solely for this documentation report. Any materially changed evidence must be investigated separately.

## 8. Administrative closeout status and next steps

| Step | Status as of this report |
|---|---|
| PR-05-A | Formally accepted by owner. |
| PR-05-B | Documentation prepared; owner to preserve pre-release recovery copy, create post-release DB dump and record checksums, preserve important local-only material. |
| PR-05-C | Pending local worktree and ignored/untracked evidence reconciliation. |
| PR-05-D | Pending main/production Google Drive authority synchronization. |
| PR-05-E | Pending explicit authorization after recovery and dependency checks for worktree/local/remote temporary branch retirement. |
| PR-05-F | Pending verification of sole main development authority. |

Keep staging unused between projects under the existing procedure; do not repoint it to production/main or initiate a new deployment. Preserve development Drive as an inactive snapshot or separate archive by owner decision, without overwriting production or the historical archive. Complete the authority transition deliberately. No force removal/deletion. A later documentation-only commit, if desired, is a separate owner-controlled operation and may trigger auto-deployment.

**Conclusion:** The owner accepted the production etfService release at ef40d8e on December 26, 2026. The approved release objectives have been achieved within the documented evidence boundaries. Administrative closure is pending and does not imply any additional code change or production database operation.
