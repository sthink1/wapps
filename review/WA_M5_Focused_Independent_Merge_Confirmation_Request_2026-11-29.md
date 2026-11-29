# Wonderful Apps — M5 focused independent merge confirmation

**Date:** November 29, 2026  
**Reviewer:** Codex, acting as independent design engineer  
**Decision requested:** Readiness for a non-deploying `reviseLogIn` → `main` merge, not production release.

## 1. Authority and scope

First consult the root `README.md`, approved WA standards, and `standard/WA_File_Development_and_Delivery_Process.md`. Read this request in `review/` and consult the following existing records:

- `review/WA_Codex_Final_Independent_Production_Readiness_Review_2026-11-29.md`
- `review/WA_Claude_Final_Independent_Production_Readiness_Review_2026-11-28.md`
- `review/WA_Final_Independent_Review_Comparison_and_Merge_Path_2026-11-29.md`
- `docs/WA_Post_Final_Review_Merge_Handoff_2026-11-29.md`

**Explicit owner-authorized exception to read-only project rules:** Codex may create exactly one new response file in the local WA project: `review/WA_Codex_M5_Focused_Independent_Merge_Confirmation_2026-11-29.md`. Do not overwrite an existing file; report a collision instead. All other access remains read-only. Do not edit source, other documentation, Git configuration, branches, index, GitHub, Google Drive, databases or Render. Do not commit, push, merge, deploy, restart services or run tests that mutate application data. Do not widen sandbox permissions. If the permitted response-file write is blocked, report that limitation and return the complete response in chat. The owner will synchronize the response manually.

This is a focused independent confirmation, not a repeat comprehensive audit. Preserve accepted Stage 6 and PR009 results, deferred One Tree findings, and the approved 40-hour planning ceiling. Do not reopen PR009 or `oneTreeM` development. Report genuinely material blockers rather than speculative new requirements.

## 2. M1–M4 evidence and owner decisions

### M1 — Deployment isolation

- Production `wapps`: linked branch `main`; owner confirmed Live commit `d92ef54` and Auto-Deploy Off. A deploy hook exists; no known automated caller was identified in the conversation history. Do not retrieve or disclose its secret URL.
- Complete, untruncated Git trees of both current branches contained no `.github/workflows/` entries. Direct repository Actions inventory was unavailable through the connector. External triggers cannot be categorically excluded. No direct Render access was granted.
- M1 was accepted as reasonable deployment isolation, not a guarantee. Verify production remains on its existing revision after any separately authorized merge. No production configuration change is requested.

### M2 — Branch comparison and release artifacts

Pinned GitHub references examined:

| Ref | Full SHA |
|---|---|
| Common ancestor | `6fa3078c0db7b26306f4e187d0b038f451b36721` |
| main | `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e` |
| reviseLogIn | `d219233a0f4b52f3c50dc60463c9a7fce72e72b3` |
| Previously reviewed development tip | `927bb3330218f4a5c763e827796e331ef4cfe1db` |

GitHub comparison: 84 development-only commits, 3 main-only commits. The three main-only commits change just `.node-version`, `dbConnection.js`, `httpdocs/js/FTPerson.js`, and `httpdocs/js/FTPets.js`. Complete three-way file-mode/blob comparison: 192 unchanged paths, 968 development-only changed paths, three identical changes on both branches, no unmatched main-only changes, one divergent file (`dbConnection.js`). The three identical files include Node 24.22.1 and both picture-upload fixes.

Owner approved retaining the exact development `dbConnection.js` (Git blob `4725e6a85930fdc9ff7dd0efc89f09dc4f8ad98f`). It preserves port/pool validation, certificate-validated TLS, UTC, release and sequence behavior, with Stage 6 hosted limits and readiness safeguards. `server.js` awaits `dbReady` and verifies database identity before listening. Confirm main's intent is preserved; do not introduce a third implementation or blanket branch preference.

The predicted integrated tracked tree equals the development tree, before the approved APK removal and documentation additions. This is a tree-level prediction, not an actual merge. Independently verify current references and any additional changes; report drift explicitly.

Approved dispositions:
- Preserve `.node-version`, both picture clients and exact development database connection source.
- Public backup JS files `httpdocs/js/FTPrivacy_COPY.js` and `httpdocs/sw_COPY.js` were removed in `d219233`; no repeat correction.
- Retain `httpdocs/etfAPItest.html`: linked by ETF menu, uses authenticated entitlement-protected APIs; retired credential endpoint returns 410. Existing quota/input validation residual risks are not newly certified.
- Retain TNNA v1.1 development APK: intentional download from TownNotice page. Remove v1.0 APK only (`httpdocs/downloads/tnna/TownNotification-v1.0-development.apk`). Owner verified local deletion, v1.1 retained at 43,449,317 bytes. Deletion not yet committed at last checkpoint; Git history is unchanged. APK binaries/signatures were not independently examined.
- Retain `change/PR009_Rollback_PWA/WA_PR009_Rollback_PWA_Correction_2026-11-28.zip` as recovery evidence outside `httpdocs/`; Git metadata confirmed 7,806 bytes, archive contents not retrieved by ChatGPT. Inspect locally if necessary and feasible without changes; do not extract into the project.
- Last reported local status: branch `reviseLogIn`, HEAD `d219233`, deleted v1.0 APK, untracked November 29 handoff in `docs/`. This request and reviewer response may add documentation paths. Confirm actual current status read-only. No unexpected operational changes were reported at that checkpoint.

### M3 — FR-01 closed by owner approval

The original finding assumed independent Tree-specific membership permission. The owner explicitly confirmed the actual design: a valid Family Tree subscription establishes eligibility and access to any Tree; there is no membership or separate permission from other users. Cross-Tree discovery, Person search, entering a Family Tree code, selecting an existing Person for initial access, and modification of non-protected records are intentional. Existing privacy rules must apply without exception, subscription requirements must not be bypassed, and One Tree suspension must remain enforced. Administrator privileges remain as approved.

Owner approved closing FR-01 as based on an incorrect admission-policy assumption, with no corrective implementation or additional FR-01 tests. Preserve the original reports and this disposition. Do not propose invitations, membership approvals or Tree-specific admission restrictions. This closure is not a fresh certification of privacy or entitlement enforcement and does not close separately documented findings. If concrete evidence shows a violation of the actual approved rules, identify the exact source and impact rather than reopening the rejected policy assumption.

### M4 — Focused integrated acceptance completed under revised approved approach

Because the predicted operational tree equals staging source except for the obsolete APK deletion, the owner approved existing Render staging instead of adapting isolated PR009 infrastructure. No actual merge or new rehearsal database was created.

Owner-supplied Render screenshots and functional confirmation (November 29):
- `wapps-stage6-test`, deployment succeeded/Live, source `d219233`, checkout full SHA as above, branch `reviseLogIn`.
- Build log 09:40:06 EST: `Using Node.js version 24.22.1 via /opt/render/project/src/.node-version`.
- 09:40:30: `node server.js`; 09:40:35 middleware initialized; 09:40:36 MySQL UTC session connected, staging database identity verified, server listening port 10000; 09:40:40 Live. Background cleanup and subsequent pool-active logs observed; no startup errors visible in supplied excerpt.
- TLS required with certificate validation and hosted pool limits were inferred from successful startup of examined enforcing source, not independently measured live TLS cipher or pool configuration. Database identity and UTC are explicit log confirmations.
- Owner confirmed staging login, existing Weights records displayed, logout; no record edits requested. This is a protected-read smoke test, not comprehensive retesting.
- Local v1.0 APK removal verified separately; staging still runs `d219233` with the prior APK. No staging redeployment requested.

M4 accepted within these evidence limits. Screenshots and owner statements are summarized here; do not claim you personally observed them unless independently available.

## 3. Independent review questions

1. Do the actual current branch refs, working-tree changes and three-way comparison support the proposed exact merge result? Is any main-only functionality lost by the approved file-specific resolution? Identify concrete conflicts or drift.
2. Are release-artifact dispositions consistent with existing functionality and security? Check the final proposed release file list for material risks, including the approved v1.0 deletion and retained archive. Do not initiate a broad cleanup or history rewrite.
3. Is FR-01 closure consistent with the owner-defined access policy? Distinguish design assumptions from evidenced privacy, entitlement or suspension defects.
4. Is the bounded M4 evidence sufficient for a non-deploying merge? Distinguish observed, owner-reported, source-inferred and unverified facts. Do not repeat accepted tests without a specific material regression reason.
5. Are any separately documented findings (including FR-02/03, D09 replay, native token lifetime, administrator transfer restrictions, IP throttling, Safari coverage or rollback requirements) genuinely blockers to this code-only merge, rather than later release gates? Preserve their existing dispositions and identify any unresolved material issue precisely.
6. State whether M6 may proceed to owner authorization. If not, give the minimum necessary corrective action and acceptance evidence. No merge or deployment authorization is granted by this request.

## 4. Response format

Create the single authorized response Markdown file specified in section 1. Include:
- Exact examined refs, working-tree status, evidence sources and checks actually performed.
- Concise verdict: **READY FOR OWNER AUTHORIZATION OF NON-DEPLOYING MERGE**, **CONDITIONALLY READY** (list explicit prerequisites), or **NOT READY** (list material blockers).
- Findings by severity with exact file/path and line or other reproducible evidence; distinguish merge blockers from production release gates.
- Confirmation or disagreement with each M1–M4 disposition, including evidence limitations.
- Minimal remaining actions, if any, and confirmation of read-only compliance except the one response file.

Production release remains separate: final production database creation/migration and genuine-data recovery validation, final hosted checks and rollback readiness require their own authorization. The corrected rollback worker is not a fully certified deployable rollback. Do not treat merge readiness as production readiness.
