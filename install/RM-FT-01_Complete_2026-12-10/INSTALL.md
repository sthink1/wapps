# Wonderful Apps — RM-FT-01 complete Person picture management

**Step B delivery:** December 10, 2026. Active local root `C:\AppProjectwDB\WonderfulAppsRender`, branch `reviseMore`, accepted commit `e764307d24c8b46fe23555066692578c19c13422`. Owner-approved scope: full Person picture management, not unrelated refactoring. Both earlier RM-FT-01 downloads are superseded; do not install them. This package is a complete three-file replacement candidate against the original baseline, not an incremental patch to either prior download.

## Gate before installation — read-only

Legacy `/profile-image` and `/life-images` GET/POST registrations are intentionally removed; no backward-compatible adapters remain. Source inspection confirms the two active browser clients are migrated, but complete repo/client retirement has not been independently established. From WonderfulAppsRender, before replacing any files, run the following PowerShell commands (read-only):

```powershell
git branch --show-current
git rev-parse HEAD
git status --short --branch
git grep -n -I -E 'profile-image|life-images' -- ':!docs/**' ':!change/**' ':!install/**' ':!review/**'
```

Expect baseline branch/commit, no conflicting edits, and old endpoint code references in `routes/familyTree.js`, `httpdocs/js/FTPerson.js`, `httpdocs/js/FTPersonNew.js`. Historical documentation may still mention old names; review rather than edit historical records. If any other **active executable caller, supported test requiring an old contract, or older supported client** depends on either legacy route, stop and report before installation. Check active browser/client inventory and hosted release compatibility; do not break an existing supported client. The repository grep covers tracked files, not external clients; check any untracked active code if present. Do not push while hosted auto-deploy remains unverified.

## Destination manifest

| Exact WA-relative destination | Disposition |
|---|---|
| `httpdocs/js/FTPersonNew.js` | REPLACE |
| `httpdocs/js/FTPerson.js` | REPLACE |
| `routes/familyTree.js` | REPLACE |
| `change/RM-FT-01_Complete_2026-12-10/FTPerson.js.diff` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/FTPerson.js.verification.md` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/FTPersonNew.js.diff` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/FTPersonNew.js.verification.md` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/familyTree.js.diff` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/familyTree.js.verification.md` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/test_evidence.md` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/test_picture_mock.cjs` | NEW evidence |
| `change/RM-FT-01_Complete_2026-12-10/SHA256SUMS.txt` | NEW evidence |
| `install/RM-FT-01_Complete_2026-12-10/INSTALL.md` | NEW installation record |

No project-root artifacts, no .original files, no .env, dependencies, DB changes, images, or unrelated operational files.

## Original and candidate checksums

| File | Original SHA-256 | Candidate SHA-256 |
|---|---|---|
| `httpdocs/js/FTPersonNew.js` | `EC8101FBEEF3B0DC99DD98FAD24F63138B9733C19472E7B575F81035DD9E5304` | `6963432F3080BA5BCFF5DEA892659D13D23DBEC6148A350C45E3D13E592C1801` |
| `httpdocs/js/FTPerson.js` | `140037A02AA6231092F711B219E56B4B9AC4094141812CEF93AA86E1350EF2DE` | `4C3282804C663FE432F69421EA3EE13325E67513FD15644E02A779F3B3C109FB` |
| `routes/familyTree.js` | `45E72A6C018B6CDC9DA52F1689F67D4D2961CA000A33B37A3B1513A023A31A18` | `C17744FB34EE9681519B93CC6D199AF4D4B5DEAF87C0A9E95ECB00896F538B3B` |

## Step C — owner installation

1. Complete the read-only retirement gate above. Stop local server. Extract outside WA. Confirm original checksums (`Get-FileHash -Algorithm SHA256 <path>`), expected baseline, and all three candidate checksums. Stop on mismatch. Retain protected backups of all three originals outside the project.
2. Review per-file reports and `.diff` files. Install all three complete replacement files together at their exact operational paths. Do not apply the diffs on top of replacements. Copy new evidence/installation files to the corresponding folders, not the root. Verify installed hashes and review `git diff -- httpdocs/js/FTPersonNew.js httpdocs/js/FTPerson.js routes/familyTree.js`. `SHA256SUMS.txt` covers every other file in the ZIP, excludes itself.
3. Owner manually synchronizes active WonderfulAppsRender only to authoritative Drive. No changes to WonderfulAppsProduction, GitHub, main, hosting or DB. No npm reinstall needed. Report successful gate and installed checksum verification.
4. Before runtime testing verify local `.env` is test-only (`WA_ENV=local`, intended test DB `wapps_test_v2`, approved test host/TLS, localhost:8080), Node 24.22.1, one server. Do not expose secrets. Confirm revised source served with normal revalidation and DevTools cache disabled during controlled test; no service-worker or broad cache deletion. Do not start live picture operations until R2 preflight agreed in chat.

## Standard API and behavior

All Person picture management uses `/familytree/persons/:id/pictures`. GET returns `{images:[...]}`, optional `imageType=Profile|Life`; no picture returns `[]`. POST multipart `picture`, URL/body matching `familyTreeCode`, optional `pictureMode=add|profile|life` (default add); explicit `replaceProfile=1` only for legitimate existing profile replacement. DELETE uses existing selected imageIDs; promotion retains `/pictures/:imageID/make-profile`. JSON writes use scalar body code and reject mismatching optional query code. GET uses scalar query code. Outer authentication, subscription and privacy checks unchanged; common Tree/Person membership helper. Internal GET storage metadata not returned except signed URL. Existing UI preserved except failed read clears stale pictures and nonreplaceable 409 does not prompt.

Intentional safeguards for review: no overwrite of unrepresented occupied R2 target on add, profile replacement or promotion; one profile/four life/five total limit; matching Tree context; explicit server confirmation signal. No atomic cross-store or concurrency redesign. Legacy routes deliberately retired conditionally, and a new life-only POST mode preserves the former explicit capability.

## Step D — controlled acceptance (not run yet)

Preserve prior DEP-03 and accepted Stage 6 results as historical evidence; relevant picture regression tests justified by the consolidated source. Use unique temporary test person/Tree and non-sensitive newly created test images only. R2 is shared with production (`wonderfulapps-familytree-images`). Verify exact intended keys `<PersonID>.jpg` and `<PersonID>_1.jpg` through `<PersonID>_4.jpg` (plus relevant swap destinations) absent before first creation, and establish ownership of each object before later operations. If existing key, unknown provenance, unexpected conflict, or concurrent activity, stop. Never replace, copy over, or delete pre-existing production objects; no bulk cleanup. HEAD/PUT/COPY are not atomic. Record sanitized evidence only, not credentials or signed URLs.

| Test | Acceptance |
|---|---|
| T01 | Create unique temporary person in Step 1, preflight key, upload profile directly in Step 2 through POST `/pictures` with matching Tree codes; verify 201 and preview. |
| T02 | Finish, verify a single GET `/pictures` returns profile and life list, profile displayed after refresh. Add one new life picture after key preflight, verify slot and age/date/caption plus reload. Verify no-profile/empty placeholders as safely achievable. |
| T03 | If all involved files are newly created and provenance independently verified, verify Make Profile swaps display/IDs/slot and preserves both images; verify only test-created temporary objects cleaned. Replacement cancellation and confirmed replacement are already mocked; perform live confirmation only after safe scope agreed. |
| T04 | Under ordinary non-admin synthetic identities, verify cross-tree/Person and private-lock denial for read and writes; no signed URL or mutation; verify query/body mismatch denied. Do not exercise existing production records. If safe negative fixture unavailable, stop and reassess. |
| T05 | Delete only test-created pictures/person, verify only known new DB/R2 artifacts removed. Confirm empty display and absence of test-created keys; no bulk cleanup. |

Combine related checks where practical; one step at a time in chat. Real browser and Node 24.22.1 acceptance pending. No commit, push, merge, deployment or production work until explicit approvals.

## Rollback

Stop local server; restore all three exact originals from owner backups together, verify original SHA-256 and baseline diff. Resynchronize only matching active Drive if previously synchronized. Remove/archive only this package's new evidence if necessary, retaining unrelated documents. Never restore either superseded candidate as baseline. Source rollback does not undo DB/R2 effects: clean up only verified test-created objects/rows under agreed precautions; stop if storage provenance unclear. Restart only against verified test environment.
