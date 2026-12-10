# familyTree.js — original-to-final verification

**Disposition:** REPLACE `routes/familyTree.js`.

**Original Git commit:** `e764307d24c8b46fe23555066692578c19c13422`; normalized Git blob `440a323df0861f43026d1cce7b7037de1c018508`.

| Evidence | SHA-256 (exact bytes) |
|---|---|
| Authoritative Drive original | `45E72A6C018B6CDC9DA52F1689F67D4D2961CA000A33B37A3B1513A023A31A18` |
| Complete replacement | `C17744FB34EE9681519B93CC6D199AF4D4B5DEAF87C0A9E95ECB00896F538B3B` |

Authority: Google Drive My Drive/WonderfulAppsRender, folder `1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9`; exact Drive-original bytes reconciled to the pinned Git blob using LF normalization (not using normalized bytes for installation). Approved root README, Core/Detailed Standards, D01–D14 register, CLAUDE.md, TechSummary.md, and WA_File_Development_and_Delivery_Process.md were examined during Step A. Scope: RM-FT-01, owner-approved full Person picture management. Preserve accepted tests and unrelated deferred findings. This is not a project-wide compliance certification.

Exact unified diff: `familyTree.js.diff`. Verified by applying the diff to a detached copy of the exact Drive original with `git apply` and comparing the resulting bytes to the final delivered file. PASS; Node syntax check PASS; original CRLF line endings preserved. No original copies are distributed.

## Changes

All source preceding the former PROFILE IMAGE section and all source beginning with `router.delete('/persons/:id', ...)` are byte-identical. Only the Person picture-management block changed. `auth`, Multer setup/file size/MIME filter, error marker helpers, actual `ftPrivacy.protection`, server route mount, central administrator verification and storage module are not changed. No changes to DB schema, storage keys, dependencies, public endpoint configuration, notifications or pet pictures.

| Item | Exact functional disposition |
|---|---|
| GET `/pictures` | New collection read, one FTImageT query after shared Tree and Person membership validation. `imageType=Profile` or `Life` optional, case-insensitive; invalid/repeated filter rejected. Always `{ images: [...] }`, empty array when no matching pictures. Returns ImageID, PersonID, ImageType, ApproxAge, ImageDate, Caption, SortOrder, signed url; omits internal StorageKey and OriginalFileName fields as not used by current client. Existing profile and life presentation maintained. |
| POST `/pictures` | One `savePersonPicture` transaction and multipart field `picture`. Default add chooses first profile or first free life position, explicit `profile` creates/replaces profile, explicit `life` adds only life even if no profile (retains former life-only capability). Existing metadata and storage naming retained. Profile replacement updates same ImageID/retains metadata; five total and four life maximum for new inserts. Existing profile replacement can occur at capacity. |
| POST confirmation | Marked expected 409 with `requiresConfirmation: true` only when actual profile row exists and target can be replaced. Reject occupied unrepresented storage key even when explicit flag supplied. Return generic 500 for unexpected error, no arbitrary exception details. |
| DELETE `/pictures` | Selected ID validation, transaction, audit and post-commit cleanup retained; uses common Tree-code and membership helpers. |
| POST `/pictures/:imageID/make-profile` | Existing authorized swap/metadata/temporary object cleanup retained, common Tree-code/member helpers. Added HEAD check before copying to destination not represented by either participating row; reject occupied target before copy. |
| Legacy GET/POST `/profile-image`, `/life-images` | All four registrations removed in candidate. No adapters or duplicated logic. Retirement conditional on pre-install consumer/older-client check; do not install if remaining active callers exist. |
| Shared validation | `requirePersonPictureTree` replaces duplicate membership checks for all four operations; includes requireTree/verified-admin rules and Person membership. `personPictureWriteCode` requires a scalar body code; multipart requires matching scalar URL code; JSON delete/promote require matching code only if query also supplied. Canonical trim/case comparison, no mismatch between outer and inner authorization. GET requires scalar URL code. Outer privacy middleware still executes before every Person picture handler. |

The new collision checks cannot prove global object provenance across the two databases, and HEAD followed by PUT/COPY is not atomic. Existing cross-store transaction/rollback limitations remain; test-only R2 provenance precautions mandatory. No concurrent requests or live shared storage operations were attempted. Existing promotion algorithm is not a new guarantee of cross-store atomicity.

All four operations, authorization, privacy response filtering and denial paths exercised with synthetic DB/R2/auth/Multer doubles in the included mock harness; actual DB queries and Express middleware integration are not verified by those doubles. Targeted pre-existing R16 upload-error suite passed on original and candidate. See test evidence.

Rollback: restore exact original together with both client files.
