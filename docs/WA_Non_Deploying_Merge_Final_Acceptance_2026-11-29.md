# Wonderful Apps — Non-deploying merge final acceptance

**Date:** November 29, 2026  
**Status:** M1–M6 complete; code integration accepted. Production release is NOT authorized.  
**Destination:** `docs/WA_Non_Deploying_Merge_Final_Acceptance_2026-11-29.md` (new).

## 1. Exact accepted baseline

| Reference | Commit / tree |
|---|---|
| Common ancestor | `6fa3078c0db7b26306f4e187d0b038f451b36721` |
| Previous main / still-live production | `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e` |
| M4 staging acceptance source | `d219233a0f4b52f3c50dc60463c9a7fce72e72b3` |
| Final reviseLogIn / staging | `416b59914fc6ab6b86521e9a714c8c917ca227cb` |
| Integrated main | `2bc3def9d4ab9459dfe9cce26accce3f273279aa` |
| Integrated and final development tree | `4aca6a44a3a6c1ca2f9a5c751c465e698ec225ea` |
| Approved dbConnection.js blob | `4725e6a85930fdc9ff7dd0efc89f09dc4f8ad98f` |

## 2. Accepted milestones and evidence

| Milestone | Result and evidence |
|---|---|
| M1 — Deployment isolation | Owner confirmed production branch main, Live d92ef54 and Auto-Deploy Off. Complete inspected Git trees contained no .github/workflows entries. Deploy hook exists; external callers cannot be categorically excluded. Repository-level Actions inventory was unavailable. |
| M2 — Comparison | Complete three-way Git tree inspection at final tips: 191 unchanged paths, 972 development-only changed paths, 3 identical changes, no unmatched main-only changes, one divergent file (dbConnection.js). Exact development blob approved; Node version and FTPerson/FTPets picture fixes identical. |
| M3 — FR-01 | Owner approved closure: no independent Tree membership admission requirement. Valid Family Tree subscription permits access to any Tree; cross-Tree discovery, code entry, first-Tree selection and modifications of non-protected records are intended. Existing privacy rules, entitlement and One Tree suspension must apply without bypass. Closure is not a fresh certification of these controls. |
| M4 — Integrated acceptance | Owner approved staging instead of a new local rehearsal. Nov 29 Render build/deploy d219233: Node 24.22.1, successful startup, database identity and UTC confirmed in logs, port 10000, Live; login, existing Weights read, logout owner-confirmed. TLS certificate validation and hosted pool limits inferred from enforcing source and successful startup, not independently measured. No record edits requested. |
| M5 — Independent confirmation | Codex conditional verdict accepted by owner; only known dbConnection.js conflict and uncommitted APK deletion identified as prerequisites. No new material merge blocker. See exact review file below. |
| M5 final candidate | GitHub comparison d219233..416b599 confirmed exactly four changes: v1.0 APK removal and three new handoff/review documents. No active source changes; staging deployment of 416b599 owner screenshot confirmed. |
| M6 — Merge | Owner expressly approved non-deploying merge. Clean main worktree, no-commit/no-ff merge reported only dbConnection.js conflict. Staged and development tree hashes matched; owner committed, pushed main; assistant independently verified GitHub SHA, both parents and exact tree. Owner subsequently confirmed production Live remains d92ef54. |

## 3. Artifact dispositions

- Retain exact development dbConnection.js, .node-version (24.22.1), FTPerson.js, FTPets.js.
- Retain ETF test page (intentional linked functionality with protected APIs); existing validation/quota residuals are not newly certified.
- Remove TNNA v1.0 APK from current tracked tree (completed); retain v1.1 APK (43,449,317 bytes), its link and functionality. No history rewrite; binary content/signature not independently examined.
- Public backup JS files removed before merge; no repeat correction.
- Retain PR009 rollback correction ZIP in change/PR009_Rollback_PWA/ (outside httpdocs; 7,806 bytes; archive contents not independently inspected by ChatGPT).
- Preserve all independent review reports and approved decisions.

## 4. Worktrees and release separation

| Local worktree | Branch / checkpoint |
|---|---|
| C:\AppProjectwDB\WonderfulAppsRender | reviseLogIn / 416b599 — primary development |
| C:\AppProjectwDB\WonderfulAppsProduction | main / 2bc3def — controlled integration |
| C:\AppProjectwDB\WA-Helio-Production | helio-production-migration / d92ef54 — preserve |

Retain worktrees. Do not delete reviseLogIn until production acceptance/stability, staging reconfiguration and explicit owner approval. Tracked trees of main and reviseLogIn match; local ignored/untracked files need not match. Leave .env.test and three dump files in development, not production worktree. Authoritative Drive retains applicable database reference material securely.

Render staging wapps-stage6-test remains on reviseLogIn/416b599 as last confirmed. Production wapps / wonderfulappscompany.com remains d92ef54, with existing database and Auto-Deploy Off. New main is not publicly deployed. No database or configuration changes were authorized by M6.

## 5. Controlling records and limitations

Read `review/WA_Codex_M5_Focused_Independent_Merge_Confirmation_2026-11-29.md`, `review/WA_M5_Focused_Independent_Merge_Confirmation_Request_2026-11-29.md`, `review/WA_Final_Independent_Review_Comparison_and_Merge_Path_2026-11-29.md`, both final independent reports and prior `docs/WA_Post_Final_Review_Merge_Handoff_2026-11-29.md`. This acceptance supersedes their earlier merge stopping points and FR-01 admission-policy proposal, not their separate production gates.

Acceptance evidence comprises owner PowerShell output, dashboard screenshots/confirmations, assistant GitHub read-only checks and Codex independent review. No new live checks were performed in preparing this record. The exact merged source tree matches the accepted candidate except for the verified later artifact/documentation delta. This is not a comprehensive production security certification. Production migration, recovery, release exceptions and deployment remain separate. No authoritative file was modified by the assistant.
