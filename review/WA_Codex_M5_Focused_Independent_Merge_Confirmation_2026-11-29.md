# Wonderful Apps - Codex M5 Focused Independent Merge Confirmation

**Date:** November 29, 2026  
**Reviewer:** Codex, acting as independent design engineer  
**Scope:** Non-deploying `reviseLogIn` -> `main` merge confirmation only

## Standards and evidence reviewed

The following governing and project documents were reviewed:

- `README.md`, including mandatory Section 0
- `standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` - owner-approved Core v1.0
- `standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` - owner-approved Detailed v0.4.1
- `standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md`
- `standard/WA_File_Development_and_Delivery_Process.md`
- `CLAUDE.md`
- `TechSummary.md`
- `review/WA_M5_Focused_Independent_Merge_Confirmation_Request_2026-11-29.md`
- `review/WA_Codex_Final_Independent_Production_Readiness_Review_2026-11-29.md`
- `review/WA_Claude_Final_Independent_Production_Readiness_Review_2026-11-28.md`
- `review/WA_Final_Independent_Review_Comparison_and_Merge_Path_2026-11-29.md`
- `docs/WA_Post_Final_Review_Merge_Handoff_2026-11-29.md`

This was not a repeat comprehensive implementation review. Historical bounded Stage 6 and PR009 results were preserved within their documented limits.

## Verdict

**CONDITIONALLY READY**

M6 may proceed to owner authorization only after the two explicit merge-preparation prerequisites below are completed and reverified. There is no newly identified material source, privacy, security, or branch blocker to the code-only merge beyond the known three-way database-connection conflict and the uncommitted release-artifact deletion.

Production release remains unready and separate. This verdict grants no merge, deployment, database, credential, or migration authorization.

## Exact checks performed

The local repository was checked read-only:

- Current branch: `reviseLogIn`
- HEAD: `d219233a0f4b52f3c50dc60463c9a7fce72e72b3`
- `origin/reviseLogIn`: the same SHA
- `origin/main`: `d92ef54428f3d6cea6e4b28eaa5237a53c3b913e`
- Merge base: `6fa3078c0db7b26306f4e187d0b038f451b36721`
- Working status:
  - deleted `httpdocs/downloads/tnna/TownNotification-v1.0-development.apk`
  - untracked `docs/WA_Post_Final_Review_Merge_Handoff_2026-11-29.md`
  - untracked `review/WA_M5_Focused_Independent_Merge_Confirmation_Request_2026-11-29.md`
- No staged changes were present.
- No public backup JS files were found in the current branch tree.
- `httpdocs/etfAPItest.html` remains in both tips and remains linked by existing ETF navigation.
- `httpdocs/downloads/tnna/TownNotification-v1.1-development.apk` remains in both tips.
- `httpdocs/TownNotice.html` links to the v1.1 APK.
- The retained recovery archive exists at `change/PR009_Rollback_PWA/WA_PR009_Rollback_PWA_Correction_2026-11-28.zip`; it is outside `httpdocs/` and is 7,806 bytes.

A read-only merge preview was also performed. It reports:

```text
CONFLICT (content): Merge conflict in dbConnection.js
```

The exact conflicting blob identities are:

- Merge-base `dbConnection.js`: `9a5a01257712d396af1b85d3c466511ab72344d4`
- `main` blob: `aaba155c00d318456e1daf3e4833ee8008f548c4`
- `reviseLogIn` approved blob: `4725e6a85930fdc9ff7dd0efc89f09dc4f8ad98f`

The previously recorded owner-approved `main`/development file-specific resolution remains applicable: retain the exact development `dbConnection.js` blob, preserve the main intent, and do not introduce a third implementation.

The exact branch blob check also confirmed:

- `.node-version` is identical on the two tips: blob `aec62a6cc64e39659334d1b0ff5ca11f078f5c6d`
- `httpdocs/js/FTPerson.js` is identical on both tips: blob `7b5c3429900bc0d140ff1446bcf5f5462fdd4de0`
- `httpdocs/js/FTPets.js` is identical on both tips: blob `01cfebc37a83672b0842f3fdd1bbf1d035985fb1`

No direct production, database, Render, GitHub mutation, test-data mutation, staging start, or deployment was performed.

## Finding status

### M5-MEDIUM-01 - Database-connection conflict must be resolved exactly

**Evidence:** Read-only merge preview reports a content conflict in `dbConnection.js`.

**Disposition:** This is a known, approved file-specific merge conflict, not a newly discovered defect. The development-side source is the owner-approved blob `4725e6a85930fdc9ff7dd0efc89f09dc4f8ad98f`, with port/pool validation, certificate-validated TLS, UTC handling, startup readiness, and staged hosted safeguards.

**Merge prerequisite:** Resolve the conflict by selecting and reviewing that exact approved blob as the integrated `dbConnection.js`. No third implementation or blanket branch preference is needed.

**Severity:** Medium merge-preparation condition; not a production defect finding.

### M5-MEDIUM-02 - v1.0 APK deletion is not committed

**Evidence:** The v1.0 APK is deleted only in the working tree. HEAD remains `d219233` and the deletion is not represented in that commit.

**Disposition:** The v1.0 deletion and v1.1 retention are the approved artifact decision. The untracked M5 handoff/request and this response file must not be treated as merge release artifacts.

**Merge prerequisite:** Owner commits the approved v1.0 deletion to `reviseLogIn` before M6, or explicitly determines that the APK is to remain and revises the approved artifact decision.

**Severity:** Medium release-artifact condition; not an application runtime defect.

## M1-M4 disposition

### M1 - Deployment isolation

**Confirmed / limited:** Production `wapps` is reported to be linked to `main`, Auto-Deploy Off, and on the existing pinned SHA `d92ef54`. No deploy workflow entry is present in the complete inspected branch trees, and no external trigger is categorically excluded.

**Finding:** This remains reasonable isolation, not a guarantee. The merge does not itself change the production branch, service, hook, database, or deployed SHA. Final production verification remains a separate gate.

### M2 - Branch comparison and release artifacts

**Confirmed:** The two current tips and merge base match the pinned M2 identities. The exact development `dbConnection.js` resolution remains supported by the owner-approved blob. The stale public backup JS files are absent.

**Confirmed artifacts:** v1.1 remains retained and linked; v1.0 is locally deleted but uncommitted; `etfAPItest.html` remains and v1.0 returns no deployment assertion. The recovery ZIP remains outside `httpdocs/` and no archive content was extracted or changed.

**Disagreement / limitation:** There is not yet an actual integrated commit or integrated exact tree. The read-only preview confirms the known `dbConnection.js` conflict and therefore M6 cannot establish exact-result equality until the approved resolution is applied.

### M3 - FR-01 closure

**Confirmed:** FR-01 remains closed under the owner-approved Family Tree access policy: valid Family Tree subscription eligibility grants access to authorized trees and there is no separate per-user tree membership admission gate for ordinary discovery. Existing privacy rules, subscription access, and One Tree suspension remain required.

**Not reopened:** The closure does not certify any implementation, and it does not authorize bypassing privacy or entitlement checks. No concrete evidence in this focused check shows that the exact owner-approved access policy is violated.

### M4 - Bounded integrated staging evidence

**Confirmed within limits:** M4 evidence was a staged protected-read smoke against the reported `d219233` source, with startup, database identity, UTC, and weight-read/logout confirmation. It is not a merge result, database edit test, full browser suite, or production readiness certification.

**Sufficient for merge only:** It is sufficient as supporting M4 evidence only after the exact conflict and artifact prerequisites are resolved. It does not supply a replay of the exact integrated tree.

## Separately documented findings

The following remain production or later-release gates rather than merge blockers:

- FR-02/FR-03 account lockout and registration abuse: preserve accepted dispositions and monitoring.
- D09 consumed-refresh replay containment: remains a separate exception/fix decision.
- Native TNNA eight-hour access JWT after logout: preserve D10; a production invalidation decision remains separate.
- Administrator-transfer restrictions: no real transfer authorization or test is implied.
- IP throttling and production ingress trust: remain unresolved/disabled unless separately approved.
- Safari coverage: unproved or require an explicit temporary support restriction.
- Rollback: the corrected PWA worker/recovery evidence is not fully deployable rollback certification.
- Production database migration, genuine-data recovery, and cutover remain separately authorized.

No one of these findings, by itself, becomes a blocker to a code-only merge unless owner-selected scope or concrete evidence proves an unresolved issue that would affect the merge artifact itself.

## Minimal remaining actions

1. Owner commits the approved v1.0 APK deletion to `reviseLogIn`, if that release artifact is to be part of M6.
2. At merge execution, resolve `dbConnection.js` with the exact approved development blob `4725e6a85930fdc9ff7dd0efc89f09dc4f8ad98f`.
3. Owner verifies the resulting merge commit/tree is exactly the development operational tree plus the approved main-only resolutions, the v1.0 deletion, and no unintended documentation or backup additions.
4. Reconfirm production `wapps` still runs `d92ef54` after merge; no deploy follows from merge.

No database query, staging rebuild, source edit, test, merge, commit, push, deployment, or production action is authorized by this report.

## Read-only compliance

The review used read-only repository and file inspections and read-only Git merge preview. It did not edit application source, branches, Git configuration, index, databases, staging, or production. The one exception used for this task was creating this response file:

`review/WA_Codex_M5_Focused_Independent_Merge_Confirmation_2026-11-29.md`
