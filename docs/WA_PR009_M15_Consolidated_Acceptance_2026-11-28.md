# WA-PR-009 / D05-B — M15 consolidated acceptance
Date: November 28, 2026 | Version 1.0 | Owner dispositions recorded; document installation pending.

## Authority and scope
Owner approved M04/M11, M06, M07, M08, M09 and M13 sequentially in the November 28 continuation conversation; M10–M12 accepted results preserved. M14 targeted correction passed. Owner then authorized M15 documentation and release preparation. This is an additive record, not an authorization to merge, deploy, change a database, or waive a material release blocker. No source changes. Read-only authority: My Drive/wonderfulApp root README, Core v1.0, Detailed v0.4.1, D01–D14 register and WA_File_Development_and_Delivery_Process.md v1.1. Applicable documentation/evidence rules CS-01/02, WA-REVIEW-001, WA-DATA-001, WA-CACHE-001, WA-NATIVE-001. Preserve accepted evidence; do not restart PR009. Budget reconciliation not performed per owner direction; critical-blocker stop rule remains.

## Sources and custody
- `docs/PR009/rehearsal-acceptance.md` (Drive ID 1SlFG4lojQUkIN0efR6okgiE8L9OR98dy), formal M03–M15.
- `docs/PR010/WA_PR_009_M02_Migration_Specification_2026-11-27.md` (1H96hHl6CqFCqiN_rwy0-QR66kuVOWDJL), latest approved migration specification; supersedes historical November 18 subscription matrix for cutover.
- `docs/WA_PR009_D05B_Final_Rehearsal_Report_2026-11-28.md` (1elTlL2XhCr_pVYGR8GYsvhNtLh7MWuJR), original executed evidence synthesis.
- `docs/WA_PR009_Rollback_PWA_Defect_2026-11-28.md` and `docs/WA_PR009_Continuation_Handoff_2026-11-28.md`, original failure and stopping point.
- `docs/WA_PR009_Rollback_PWA_Acceptance_and_Continuation_2026-11-28.md` (1DUMtg_Mc32Kf0kYTuaulFuwUHFopxXXc), correction identity and 6/6 browser evidence; earlier evidence triage updated by this addendum, not overwritten.
- November 28 conversation: owner-provided `rehearse.cjs` transcript 142912, `plan.json` transcript 143642 and subsequent complete ID61 JSON; TNNA source 152302; users source 152522; Family Tree source 154559; worker source 160517. Earlier R14, R06/R10, Group 5G, PR010 offline TAP, and D05-A evidence as discussed in that continuation. Retain originals; no secrets or genuine data duplicated here. Prior D05-A exact historical cache URL output not recovered independently for PR009.

## Formal dispositions
| ID | Accepted evidence | Remaining limitation / treatment |
|---|---|---|
| M03 | Pinned snapshot, isolated DB/runtime, 66/74/66 inventories, 17 synthetic accounts | Preserve; actual production identity and fresh schema still to verify |
| M04 | v9 login, protected data and baseline worker; owner accepts combined prior cache evidence | Exact PR009 private-cache URL inspection not located; not an executed PASS |
| M05 | 63 copy mappings; 17 subscription operations; source fingerprints, 62 candidate/63 recovery declared FKs | Bounded synthetic data only |
| M06 | Defensive expiry, zero valid unanswered requests, zero legacy unlocks, privacy retained; owner accepted | Matching expired raw-token endpoint replay not executed; source checks verified; full unique-index/logical relationships and genuine data validation still required |
| M07 | Old browser read/write/refresh 401, fresh login user40, sole admin ID1, legacy TNNA challenge rejected, session227 revoked; owner accepted prior R06/R10/R14 and Group5G evidence | Separate legacy web challenge, revoked v12 JWT replay, migration-specific reset link rejection, migrated admin fresh login not executed |
| M08 | 17/17 fixture entries match approved M02; 5 preserve/10 update/2 insert; synthetic IDs63/64 absent; 12 legacy grants retained; promo history preserved | Genuine account-to-staging mapping and actual entitlement verification at cutover |
| M09 | Legacy refresh 401, fresh TNNA verification/access, rotation/replay 401, logout/revoked refresh 401, opt-in false | Backend only; R18 separate; ordinary logout does not explicitly invalidate already-issued access JWT, possible residual validity until expiration; review separately |
| M10 | v12 activated, 41 precache entries, v9 cache removed, unrelated marker preserved, unsaved 173.0 retained, stale write denied | Preserve accepted forward transition |
| M11 | Fresh candidate login, correct protected records, stale read/write 401, no unintended mutation | Exact cache URL inspection not located; historical CDN/console evidence limited; preserve known SVG/CDN limitations |
| M12 | Controlled synthetic update/delete/insert and sequence advancement | Not full UI CRUD or arbitrary transaction recovery |
| M13 | Source intact, recovery replay and fresh rollback login; credential scrubbing assertions passed; owner accepted | Direct reverse replay of still-live JWT and old TNNA refresh not executed; unsupported-table negative runtime path not executed in recovery; pre-write rollback not separately executed as complete transition; genuine arbitrary recovery not certified |
| M14 | Original v9 reverse activated but deleted unrelated cache (FAIL); separate corrected v9 worker v13 6/6 PASS | Static same-origin browser fixture only; no complete corrected-backend acceptance; original FAIL retained |
| M15 | Consolidated documentation prepared, historical evidence retained by reference | Owner manual installation and verification pending; production release gates remain open |

## M08 exact synthetic fixture reconciliation
All rows Active=1; PromoCodeID NULL except ID42 = 1. Plan 4 Diamond, 3 Platinum. A=ADMIN_GRANT, P=PROMO, T=DEVELOPMENT_TRIAL.

| ID | Plan | Access | Start | End | Operation |
|---|---|---|---|---|---|
| 1 | 4 | A | 2026-09-15 | 2200-01-01 | Update |
| 40 | 4 | A | 2026-09-15 | 2030-12-31 | Preserve |
| 42 | 3 | P | 2026-09-15 | 2026-12-31 | Preserve |
| 43 | 3 | A | 2026-11-19 | 2200-01-01 | Insert |
| 44 | 3 | A | 2026-09-20 | 2200-01-01 | Update |
| 45 | 3 | T | 2026-09-19 | 2026-10-19 | Preserve |
| 48 | 3 | T | 2026-09-16 | 2026-10-16 | Preserve |
| 49 | 3 | A | 2026-09-21 | 2200-01-01 | Update |
| 51 | 3 | A | 2026-09-22 | 2200-01-01 | Update |
| 52 | 3 | A | 2026-11-19 | 2200-01-01 | Insert |
| 53 | 3 | A | 2026-09-26 | 2200-01-01 | Update |
| 54 | 3 | A | 2026-09-29 | 2200-01-01 | Update |
| 55 | 3 | T | 2026-09-29 | 2026-10-29 | Preserve |
| 56 | 3 | A | 2026-10-02 | 2200-01-01 | Update |
| 57 | 3 | A | 2026-10-04 | 2200-01-01 | Update |
| 58 | 3 | A | 2026-10-10 | 2200-01-01 | Update |
| 61 | 3 | A | 2026-11-02 | 2200-01-01 | Update |

UserID61 complete fixture supplied directly by owner after truncated earlier transcript; matched every field. Runner validates identity, fields, existing subscription IDs and creation dates, identical preserved rows before commit. Do not copy staging ID64 into production. ID55 follows approved trial, not legacy grant. Dates are stored entitlement fields, not a new assertion about current effective runtime access. No new SQL requested or executed.

## Recovery evidence and limitations
Source weights 170/171/172; candidate/recovery 173/171/174, IDs1001/1002/1005, ID1003 deleted in candidate/recovery. Sequence source3, candidate/recovery4. Nine supported replay tables: ActivitiesT, WeightsT, WeightActivitiesT, UserSequenceT, UserUsageT, TrackUsageT; TNNAUserT/TNNADeviceT merge preserving ownership; NotificationConsentHistoryT append-only. Recovery code fails on unsupported changed tables; actual run had none. Auth state not replayed; separate JWT secrets A/B/C; legacy refresh revoked, zero unrevoked rows asserted, LoginVerificationT and FTPrivacyUnlockT empty before rollback startup, unanswered requests expired. Exact pinned v9 auth middleware verifies JWT secret; refresh endpoint requires unrevoked unexpired matching record. These are source and DB evidence, not executed reverse credential replay. M13 owner approval does not establish recovery for arbitrary production writes.

## Artifact identity and shutdown
Original v9 commit d92ef54428f3d6cea6e4b28eaa5237a53c3b913e; candidate v12 927bb3330218f4a5c763e827796e331ef4cfe1db. Original PR009 at C:\WA_Rehearsal\PR009, Node 24.22.1, MariaDB 12.3.4 loopback 3308, app localhost:8080. Preserve snapshots, databases, logs, state, firewall, restricted local-settings.json (never share). Normal original shutdown recorded Nov28 11:40:45; original listeners absent at that checkpoint. Separate correction static server localhost:8081 exited via Ctrl+C; combined final listener check and browser closure not supplied. Verify with next preflight without restarting. Correction package already delivered and archived separately per existing acceptance record; do not extract into active WA. Corrected worker SHA256 5479f5febfc3a4965b9ef75083564085788761f25bea2701731c30efff6c1cbb; correction ZIP SHA256 b5118dfb4e3ee27475a9487a0c1c66ee759f61406342c4489c1739b4b701fb7a (from earlier acceptance record). Browser v12→v13 6/6: activated, controlled, v12 removed, v13 present, unrelated cache and exact marker preserved. Preserve original v9 failure. Full deployable rollback artifact assembly pending; reserve cache generation before use.

## Conclusion
Owner accepted M03–M14 within recorded boundaries; no additional PR009 runtime tests recommended solely to repeat these assertions. M15 documentation portion ready for manual installation, operational release gates not closed. No global Stage 6 PASS, production go/no-go, or independent review signoff implied. See companion release-gate register.
