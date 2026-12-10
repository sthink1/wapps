# Wonderful Apps — RM-FT-01 combined metadata and cross-platform picture menu follow-up

**Step B — December 10, 2026.** Approved findings F01, F02 and F03. Active branch `reviseMore`, commit `e764307`, with the earlier Complete Picture Standardization candidate already installed and accepted through D06-A. This is an incremental follow-up to that installed candidate, not a package against pristine Git and not a replacement for historical test evidence. No other RM-FT-01 ZIP should be installed now.

## Operational destination manifest and exact checksums

| WA-relative destination | Disposition | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `httpdocs/FTPersonNew.html` | REPLACE | `5B507806D5B9DC3CEEBE885FF254C50B63EE2F534E16DF43DE0547FB29BF4378` | `FDB3A760D3FD56B3847A2337472F26E1FA478D7A0588485235BC1420EF5C2214` |
| `httpdocs/FTPerson.html` | REPLACE | `B6309A7028531767124B9BCCCC4E7F7EDAC518D5CE69F622BA4808D8091F1657` | `931B434684C086BE9FEEA985FB222205B94316C0FCA17190DDF71D2FAB210241` |
| `httpdocs/js/FTPersonNew.js` | REPLACE | `6963432F3080BA5BCFF5DEA892659D13D23DBEC6148A350C45E3D13E592C1801` | `75505F707A66437D486959CF10CF3A44DD92A3540694E0406E700F1250DE7EB4` |
| `httpdocs/js/FTPerson.js` | REPLACE | `4C3282804C663FE432F69421EA3EE13325E67513FD15644E02A779F3B3C109FB` | `4F55EF5AA1567DCBB3B0D557381CA41141B7F1E3A36F4617A166290ADF8ADDC0` |
| `routes/familyTree.js` | REPLACE | `C17744FB34EE9681519B93CC6D199AF4D4B5DEAF87C0A9E95ECB00896F538B3B` | `27B0F0AB1CB1053730AAD52395E00F5A157FD0D9B8FADDB39CA9671F3D4A4065` |
| `httpdocs/js/FTPictures.js` | NEW | `N/A — new file` | `E7CB3476A63849972B0BB99A391D0CF08CB21203ED12B7BC69B2D0DDDEA6CB68` |

All other files in this ZIP are new evidence or installation records at their exact relative paths under `change/RM-FT-01_F01-F03_2026-12-10/` and `install/RM-FT-01_F01-F03_2026-12-10/`. Keep the prior installed evidence directories. No backups or root artifacts delivered. `SHA256SUMS.txt` lists all package files except itself, including documentation and test harness.

## Step C — installation

1. Review changes and decisions below. Stop the local server. Extract to scratch outside WA; verify original checksums with `Get-FileHash -Algorithm SHA256 <path>` and candidate checksums. The new helper must not overwrite an existing file; stop if any baseline mismatch or unexpected helper exists. Retain exact backups of all five originals outside the operational tree. Do not reset Git or overwrite unrelated edits.
2. Owner manually installs all six operational files together at their specified paths, then copies evidence and installation records to their exact directories. Do not apply .diff files on top of replacements. Verify installed checksums and `git status --short`. New helper must be present even though it is initially untracked.
3. Owner synchronizes the active WonderfulAppsRender copy to authoritative Google Drive. Keep production, main, GitHub, hosting and databases unchanged. No npm reinstall. No commit/push/deployment. Confirm installation and checksum results in chat.
4. Before testing, run `node --check` for all four JS files and `node --test tests/stage6.r16.familytree-upload-error.offline.test.js`. Verify environment still `local`, `wapps_test_v2`, localhost:8080, TLS test host, Node 24.22.1; no secrets displayed. Restart only the local server. Reopen pages with DevTools Disable cache if necessary; both page script query versions and shared helper query version are updated to 20261210-picture2 to avoid stale assets; no broad cache clearing or SW changes.

## Behavior decisions for owner review

- Both pages mount the same four entry fields via `FTPictures.js`, submit via its shared `/pictures` multipart function, and use one text-only metadata renderer. Existing Step 2 remains inline; existing-person Add Picture stays in its modal. No redesign of the two surrounding layouts. Age, date, caption are optional.
- Existing backend previously ignored metadata in explicit profile mode and preserved old metadata on replacement. Now both modes store metadata. Confirmed replacement applies provided fields, explicitly blank fields clear values, and omitted fields preserve prior values (backward compatibility for API callers). Browser sends all three fields; blank fields therefore clear metadata on confirmed replacement. The new picture's information should not silently inherit old data. The profile record ID is retained. No metadata-only editing feature added.
- Age is whole number 0–130 (existing UI bounds and numeric step), valid ISO calendar date if supplied (year at least 1000), caption at most 500 characters (existing UI bound). Malformed metadata rejected before transaction/storage write; authorization/privacy still run before the upload handler. This is an intentional server validation change. No database schema modifications.
- Profile display uses same caption and formatted age/date as life picture. Metadata is rendered through textContent, not interpreted as HTML. No metadata fabricated for old records with NULL values. Existing data omitted by old uploads cannot be recovered automatically.
- Existing GET/DELETE/Make Profile routes, SQL for promotion, privacy, membership, R2 names, collision checks and image limits unchanged. No legacy endpoint reintroduction. Existing cross-store operations are not atomic; shared bucket precautions remain essential.

- F03: one shared picture interaction controller for real FTPerson images. Left click/tap/right-click/550 ms hold (touch or pen), Enter/Space and keyboard context-menu keys open the existing menu; movement beyond 10 px, cancellation, extra nonprimary pointer or departure before hold cancel it. Native image callout and selection suppressed only on bound images. Pointer event handlers do not cancel default pan/pinch. Existing scroll/resize dismissal retained. The menu is clamped using measured dimensions and keyboard opening focuses Zoom; Escape returns focus when closing. Handler disposal and clearing stale menu/zoom selection occur before reload, including denied reads. Placeholder images do not get options. On unsupported older browsers a tap/click is the fallback; native iPhone hold behavior still requires real-device testing. No browser sniffing, backend changes beyond F01/F02, dependencies or SW changes.

## Step D — acceptance sequencing (pending)

Preserve D01–D06-A results, including confirmed original authorization fix and successful picture swaps. PersonID 235 and its three test pictures remain in place. Revalidate exact object ownership before mutation; do not use production pictures. New temporary Person is needed for FTPersonNew Step 2: after Step 1, confirm all five keys absent in R2 (`<id>.jpg`, `<id>_1.jpg`–`<id>_4.jpg`). Use newly created non-sensitive test pictures only; verify correct metadata immediately and after FINISHED/refresh. On 235 verify existing promoted profile metadata displays and follows image on a targeted promotion if appropriate. Test direct replacement cancellation and confirmation only on verified test-owned objects, check updated metadata, unchanged count and expected keys. Complete D07 (limit/authorization with safe ordinary non-admin fixtures) and D08 (delete only verified test-created photos and temporary persons; check exact keys, no bulk removal). Do not start live image mutations until agreed in chat. Check rejected requests produce no storage change. No real-world result claimed by offline tests.

F03 targeted acceptance: on Person 235, using verified test-only pictures, verify desktop click and right-click, keyboard Enter/Space and Escape, Zoom on profile and life pictures, correct disabled Make Profile for the current profile, options for a life picture, no double popup, outside/scroll dismissal, and placeholder nonactivation. On Android and iPhone verify tap and hold open the same menu, release does not immediately close/reopen/activate it, scrolling/pinch and cancellation do not trigger unwanted options, and popup fits the screen. Do not mutate just to test opening a menu. Test only an approved test environment: PC localhost is not accessible as localhost from a phone; if hosted staging is needed, arrange separately authorized test deployment, verify test DB identity and shared R2 precautions, no production or unapproved deploy. If iPhone unavailable record F03 as pending, not passed.

Independent harnesses: `node --test change/RM-FT-01_F01-F03_2026-12-10/test_picture_interactions.cjs` runs deterministic event/timer doubles. Optional `python change/RM-FT-01_F01-F03_2026-12-10/test_picture_interactions_chromium.py` requires already installed Python Playwright and Chromium (CHROMIUM_PATH override); no dependencies added to WA. The metadata mock harness takes seven paths as documented in its header: historical originals (reconstruct in scratch by reversing the prior Complete ZIP diffs and verifying hashes in its reports), final server/new-person/existing-person JS, unchanged ftPrivacy.js, final shared JS. No live access. Do not repeat already accepted tests without a relevant regression reason.

## Rollback

Stop server. Restore all five exact original files from owner backups and verify original SHA-256. Remove only newly installed `httpdocs/js/FTPictures.js` after restoring dependent pages. Synchronize restored active copy manually, preserve prior evidence. Source rollback does not undo real database/R2 changes: retain and safely clean up only verified temporary data under agreed precautions, no broad storage deletion. Restart only against verified test environment.

## New supporting files (exact paths)

- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPerson.html.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPerson.html.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPerson.js.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPerson.js.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPersonNew.html.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPersonNew.html.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPersonNew.js.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPersonNew.js.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPictures.js.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/FTPictures.js.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/familyTree.js.diff`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/familyTree.js.verification.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/test_evidence.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/test_picture_metadata_mock.cjs`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/test_picture_interactions.cjs`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/test_picture_interactions_chromium.py`
- NEW `install/RM-FT-01_F01-F03_2026-12-10/INSTALL.md`
- NEW `change/RM-FT-01_F01-F03_2026-12-10/SHA256SUMS.txt`
