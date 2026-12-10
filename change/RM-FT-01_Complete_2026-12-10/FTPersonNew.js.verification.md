# FTPersonNew.js — original-to-final verification

**Disposition:** REPLACE `httpdocs/js/FTPersonNew.js`.

**Original Git commit:** `e764307d24c8b46fe23555066692578c19c13422`; normalized Git blob `c59d0b9f00f019db22c708f9e52126f8af69a6ed`.

| Evidence | SHA-256 (exact bytes) |
|---|---|
| Authoritative Drive original | `EC8101FBEEF3B0DC99DD98FAD24F63138B9733C19472E7B575F81035DD9E5304` |
| Complete replacement | `6963432F3080BA5BCFF5DEA892659D13D23DBEC6148A350C45E3D13E592C1801` |

Authority: Google Drive My Drive/WonderfulAppsRender, folder `1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9`; exact Drive-original bytes reconciled to the pinned Git blob using LF normalization (not using normalized bytes for installation). Approved root README, Core/Detailed Standards, D01–D14 register, CLAUDE.md, TechSummary.md, and WA_File_Development_and_Delivery_Process.md were examined during Step A. Scope: RM-FT-01, owner-approved full Person picture management. Preserve accepted tests and unrelated deferred findings. This is not a project-wide compliance certification.

Exact unified diff: `FTPersonNew.js.diff`. Verified by applying the diff to a detached copy of the exact Drive original with `git apply` and comparing the resulting bytes to the final delivered file. PASS; Node syntax check PASS; original CRLF line endings preserved. No original copies are distributed.

## Changes

Only the `uploadProfileBtn.onclick` block changed; the entire prefix and suffix are byte-identical. The compact original handler is reformatted for readability. `POST /pictures` with encoded `familyTreeCode` in the URL, same scalar body code, multipart `picture` field, and `pictureMode=profile` replaces old POST `/profile-image`. Preserve bearer authentication, existing file input, preview and status, missing-file handling and one explicit confirmed retry. A 409 prompts replacement only if `requiresConfirmation` is explicitly true. An unexplained occupied key is not a replaceable picture, even when a caller supplies `replaceProfile=1`. That is a deliberate protective change, not an incidental formatting edit. Actual handler exercised in isolated VM with synthetic browser/fetch responses.

Rollback: restore exact original from protected owner backup with the other two files; see INSTALL.md. Real browser/DB/R2 acceptance pending.
