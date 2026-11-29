# WA-PR-009 / D05-B — Continuation handoff

**Checkpoint:** November 28, 2026, after normal MariaDB shutdown at 11:40:45 AM local time.  
**Operational state:** stopped; do not restart automatically.  
**Decision state:** documentation prepared for owner review; formal requirement reconciliation and release disposition pending.

## 1. Resume instructions

Start by reading authoritative Google Drive My Drive/wonderfulApp root README.md, approved WA standards and `standard/WA_File_Development_and_Delivery_Process.md`, the original M02 migration specification and formal D05-B acceptance matrix, and these companion reports. Reconcile exact requirement IDs against recorded evidence without reopening accepted tests. Do not reconcile remaining 40-hour planning budget. Do not reopen deferred One Tree development/security findings. No direct changes to authoritative local/Drive/GitHub files; no production, main, merge or deployment without separate approval.

## 2. Accepted results to preserve

M03 and comprehensive snapshot correction previously accepted; M04–M08 bounded migration and integrity passed; source 66 tables, candidate 74, recovery 66; 17 synthetic users; subscriptions 5 unchanged/10 updated/2 inserted; candidate 62 and recovery 63 declared FKs. Fresh v12 and rollback v9 login passed for user 40, Diamond through 2030-12-31. Legacy web read/write rejected 401; unsaved entry preserved and no unintended insert. TNNA backend legacy rejection, fresh login, protected account access, rotation, superseded-token rejection, logout/revoked refresh and obsolete verification rejection passed. Web logout revoked session 227, no usable refresh tokens. Forward PWA v12 activated with 41 entries and unrelated cache retained. Bounded recovery and browser verification passed; original source unchanged. Final weight values: source 170/171/172 (Nov 20/21/22), candidate and recovery 173/171/174 (Nov 20/21/23); sequence source 3, candidate/recovery 4.

## 3. Open findings and next action

1. Review and accept/correct the three documentation files. Exact formal acceptance matrix has not been independently reopened; reconcile before declaring D05-B unconditionally complete.
2. Decide disposition of confirmed v9 rollback unrelated-cache deletion. See defect report. Recommend separate Step A scope discussion, not immediate implementation. Keep original failure recorded.
3. Reconcile evidence gaps: actual expired matching-token Family Tree endpoint tests unavailable in fixture; separate web legacy challenge and revoked access-token replay not executed; password-reset endpoint not established; no full Android-device acceptance; comprehensive unique-index and explicit staging-only ID mapping reconciliation not established; reverse live v12 credential rejection not tested. Decide whether formal criteria require targeted tests, separate scope or documented acceptance. Do not silently mark them PASS.
4. Only after approved disposition, plan further production migration/cutover and release decisions separately. Do not execute production SQL, commit, merge or deploy based on this rehearsal alone.

## 4. Stopped environment

PR009: `C:\WA_Rehearsal\PR009`; dedicated runtime `C:\WA_Rehearsal\runtime\node.exe` v24.22.1; MariaDB 12.3.4 at 127.0.0.1:3308, app localhost:8080. Source `wa_pr009_source`, candidate `sql5838929` (local), recovery `wa_pr009_recovery`. Recovery runner reported success; expected phase `recovered` (not independently reread after shutdown). Both listeners absent, normal shutdown confirmed. Chrome Incognito and Workbench were closed per shutdown instructions. No new browser state should be assumed preserved. Keep firewall rules, logs, snapshots, databases, phase.json, migration-state.json and restricted local-settings.json intact. Do not distribute credentials or reset the environment.

If later authorized to resume: first verify phase and environment read-only, then agree targeted test scope; do not run prepare/migrate/exercise/recover again automatically. Existing launcher supports rollback only in recovered phase; original v9 source profile requires prepared phase. New transition tests may require a separate isolated fixture rather than disturbing preserved evidence. Provide operational instructions directly in conversation one step at a time; combine related tests where practical.

## 5. Companion documents

- `docs/WA_PR009_D05B_Final_Rehearsal_Report_2026-11-28.md`
- `docs/WA_PR009_Rollback_PWA_Defect_2026-11-28.md`

This handoff is not a release approval. No source changes were made; preserve the existing read-only restrictions and A→B→C→D process. No planning-budget reconciliation performed.
