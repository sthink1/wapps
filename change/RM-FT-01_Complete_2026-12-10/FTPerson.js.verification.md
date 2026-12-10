# FTPerson.js — original-to-final verification

**Disposition:** REPLACE `httpdocs/js/FTPerson.js`.

**Original Git commit:** `e764307d24c8b46fe23555066692578c19c13422`; normalized Git blob `7b5c3429900bc0d140ff1446bcf5f5462fdd4de0`.

| Evidence | SHA-256 (exact bytes) |
|---|---|
| Authoritative Drive original | `140037A02AA6231092F711B219E56B4B9AC4094141812CEF93AA86E1350EF2DE` |
| Complete replacement | `4C3282804C663FE432F69421EA3EE13325E67513FD15644E02A779F3B3C109FB` |

Authority: Google Drive My Drive/WonderfulAppsRender, folder `1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9`; exact Drive-original bytes reconciled to the pinned Git blob using LF normalization (not using normalized bytes for installation). Approved root README, Core/Detailed Standards, D01–D14 register, CLAUDE.md, TechSummary.md, and WA_File_Development_and_Delivery_Process.md were examined during Step A. Scope: RM-FT-01, owner-approved full Person picture management. Preserve accepted tests and unrelated deferred findings. This is not a project-wide compliance certification.

Exact unified diff: `FTPerson.js.diff`. Verified by applying the diff to a detached copy of the exact Drive original with `git apply` and comparing the resulting bytes to the final delivered file. PASS; Node syntax check PASS; original CRLF line endings preserved. No original copies are distributed.

## Changes

Only the beginning of `loadImages()` changed; the entire prefix and the four-slot rendering loop plus suffix are byte-identical. The two prior GET requests (`/profile-image`, `/life-images`) are replaced by one GET `/pictures?familyTreeCode=...`. The returned `images` array is split by ImageType into the existing `currentProfile` and `currentLifeImages`. Existing profile placeholder, image ID/context menu, four life slots, image metadata/caption/date and refresh after upload, delete or promotion remain. The default add, delete and make-profile handlers are unchanged byte-for-byte. If retrieval fails, is denied, or the response lacks an array, clear stale profile and life picture displays and propagate the error rather than showing previously loaded pictures. This is an intentional fail-closed display change. No HTML/CSS or service worker changes. New client and backend must be installed together. Actual `loadImages()` exercised with mock DOM/fetch; not a real browser.

Rollback: restore the exact original with the other two files.
