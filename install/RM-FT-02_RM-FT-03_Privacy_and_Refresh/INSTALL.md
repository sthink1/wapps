# INSTALL — RM-FT-02 and RM-FT-03

**Date:** December 11, 2026  
**Target:** `C:/AppProjectwDB/WonderfulAppsRender` (`reviseMore`) and its single active Google Drive authority.  
**Last reported source/deployment checkpoint:** `f475aeb`; documentation may have changed since that commit. The authoritative original SHA-256 values below govern installation.  
**Approved scope:** Private Person continuity for Contact, Event, Networking and Search Networking; Person List REFRESH resets to initial blank-filter/Choose Letter/no-Person-rows state. The Networking search route has a targeted focal-Person privacy guard using existing checks. No schema, R2, DNS, Resend, One Tree or production changes.

## 1. Exact operational replacements (12 files)

All are complete replacements. No operational files are new. Install the twelve together; do not copy this package into `WonderfulAppsProduction`. Do not overwrite unrelated project files. The `install/` and `change/` contents are instructions/evidence, not runtime replacements. Retain them in the corresponding project evidence folders as appropriate. Back up originals outside `httpdocs/` and exclude backups from Git and public hosting.

| Destination | Classification | Original SHA-256 | Final SHA-256 |
|---|---|---|---|
| `httpdocs/js/FTPersonList.js` | REPLACE | `fa7e6ee386fafbddacae0f8bbe6c57e055598110b52457609585410f89243d4c` | `32be1cbac09e3a46740520186588303bd5157f0ddebc1c2fa8c55202d2dade55` |
| `httpdocs/js/FTPrivacy.js` | REPLACE | `6dd2db2a4a5fd8fa7cf5adee433901c0b129aaae8ea5fe5511802f31141f8824` | `afbb66c006564706ab3726a5175de0246a9bffaf436c04d65f578e813e4ab307` |
| `httpdocs/js/FTPerson.js` | REPLACE | `5defbb38f6bb5986aa86fe1581ad96a29c92ee444c9fb4885ecf77d3e71ba8db` | `7b7a195a7b816ab141b0a282cbe5b2c0a795ed4d5b1f60ea54a36223140de440` |
| `httpdocs/js/FTContact.js` | REPLACE | `65b91d6a5a432e89e0a791024ffab9e3a7599ad023723057650facff6ad05af3` | `42b6906e21ce7e0c270c8222b0efceff1bffa404563ef6737a495601df3eeac7` |
| `httpdocs/js/FTEvent.js` | REPLACE | `169c9a5b6a5aa86e5367702f99eb0c187e7238ea2d48a038a7e4bd3bcb8148a2` | `2e4f5d1e0e30d0d5129bccc8d9ab88908403a3f27423db6fe4cf6628be4737ba` |
| `httpdocs/js/FTNetwork.js` | REPLACE | `47e7498829cc8af49c919fca467b4744127a3f7c0c4b48e9a6a86acf636b25eb` | `c92b55e2067f4c4a6fcfd4a6f78f79031397620bb4b38346eec5837c39256769` |
| `httpdocs/FTContact.html` | REPLACE | `d11ff7c16bcb5248896cbf692989ca65708bd8d9415e75ba987cb8ab5e47b656` | `0526de7b7e839f0a16ab2c4e6f1f1ecaabb306f88e2c08c5fec73ee77629079d` |
| `httpdocs/FTEvent.html` | REPLACE | `f734330570dcb444d87eab8449402095ce2513c03790ea87e6ee8d7c0ef80a8c` | `7a0e667c94965605de141c65fffeb16281fd3179e3c7a2341f634ada8f8a9aed` |
| `httpdocs/FTNetwork.html` | REPLACE | `c593ef240b39df50189ac4c13eee7a51a02f935d862f8c2e5bf5b0b2588987ca` | `881cc7534cf109b714865313603bb5fa9f642d38cba753dc92b9f6a534c8ecaf` |
| `httpdocs/FTPerson.html` | REPLACE | `04365848417bb6c1aa0891338090141c7732d04de80482f14eb4b4d8b3b8f1e6` | `84ed02e73d872c448e3a45c0ad34e0f7c9dce81f1e03423a0f7e5fe3361c9697` |
| `httpdocs/FTPersonList.html` | REPLACE | `fc54c9441159a8a929c91cf8d538453b54ee129c8423f3bcf1a4e29e18471be3` | `40d365c261a20181be3d57abe4cd2d573e563c3fae7423ab24bb887adaa4884d` |
| `routes/ftPrivacy.js` | REPLACE | `fb94690813a3cf2bdb22e5ef77ded4d76062de68ea1dcd099f3b39fee1a7c466` | `0b273b73d259fea1b76f3baa2f376433e0999b849901d6afa83be035d5cfea98` |

## 2. Installation and checksum checks

1. Extract the ZIP into a separate directory. In the existing local development root, confirm `git branch --show-current` reports `reviseMore`; do not assume the last reported commit is still HEAD. Compare existing files to the original SHA-256 values above using `Get-FileHash -Algorithm SHA256 <path>`. Stop on a mismatch; reconcile the authoritative original first. Do not overwrite a newer version.
2. Keep owner-controlled `_COPY` backups outside served source. Copy all twelve exact operational paths to the development project. Copy the evidence folder under `change/` if desired, without replacing earlier evidence. Keep `INSTALL.md` in `install/`, never at project root. Synchronize installed files to the single active authoritative Google Drive folder per established Step C.
3. From project root, verify final file checksums against `change/RM-FT-02_RM-FT-03_2026-12-11/SHA256SUMS.txt` with the following PowerShell code (read-only):

```powershell
$manifest = "change/RM-FT-02_RM-FT-03_2026-12-11/SHA256SUMS.txt"
Get-Content $manifest | ForEach-Object {
    $expected, $relative = $_ -split "  ", 2
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $relative).Hash.ToLowerInvariant()
    if ($actual -ne $expected) { throw "Checksum mismatch: $relative" }
    Write-Output "PASS $relative"
}
```

4. Run Node syntax checks and the included isolated tests (optional owner reproduction; actual Step B execution is documented). Start/restart only the verified test-only local server with `node server.js` after confirming test database and origin. Hard refresh affected pages to load version `20261211-related1` scripts. Do not commit/push or trigger hosted Auto-Deploy before the applicable separate authorization.

```powershell
node --test change/RM-FT-02_RM-FT-03_2026-12-11/functional.test.cjs
```

## 3. Targeted Step D acceptance (local first)

Use synthetic Person 237 (private) and 235 or another known public test Person, ordinary eligible user, and known verified administrator. Ensure local `.env` is test-only (`wapps_test_v2`), never production. Do not send email, change privacy state, upload/delete pictures, or modify production-derived records merely to conduct these checks. No key, JWT or signed URL should appear in screenshots or shared output.

1. **Private normal flow:** open Person 237 through the Person List and enter its correct key once. Verify CONTACT and EVENT counts; open Contact, see existing entries, use BACK. Open Event, see entries/history, use BACK. Open NETWORKING modal and view profile, close without saving. Open SEARCH NETWORKING; choose a harmless existing criterion, run search, return with BACK. Valid access should continue for this same Person; existing privacy/consent/verified blood-line rules remain in force. Verify existing pictures and Add/Delete Picture dialogs, cancel without saving. Do not repeat already accepted picture CRUD.
2. **Privacy boundary:** reload a private related page or open it directly without a handoff; it must require a key. Cancel; no protected data loads. Confirm another private Person is not unlocked by the first Person. During a later targeted expiry check (without modifying DB or browser clock), verify an expired authorization requires re-verification; do not replay writes. Administrator and public flows remain accessible without a key. Direct unauthorized `/familytree/network/search` with private focal Person must return 423 and no results; valid unrelated Person/Tree should return 404. This check uses an ordinary account, correct Tree and no privacy header.
3. **Person List:** select All, enter a search filter, verify rows; click REFRESH. Text empty, dropdown Choose Letter, fresh total and current Tree code, no Person rows, instruction "Choose a letter or All to display persons." Test selecting a letter and typing a filter again.
4. **Return/caching:** use app BACK and normal browser Back while access remains valid; verify no stale sensitive content is displayed after expiry. If browser does not restore a document or no explicit handoff exists, requiring a key again is safe. Actual iPhone testing remains deferred.

Record deviations; stop on security or functional failure. Accept and authorize commit/sync only after successful relevant tests. Hosted and production deployment require separate authorization; staging Auto-Deploy can trigger from push.

## 4. Rollback

Stop the local test server if running. Restore all twelve owner-backed-up originals together using the original hashes above, remove only candidate evidence if desired, and synchronize the restored files to the active Drive authority. Restart local test server, hard refresh, verify original hashes. No schema/data migration to reverse. Never use production as a rollback source. No changes to GitHub, Render or database were performed by the assistant.

## 5. Evidence and limitations

`change/RM-FT-02_RM-FT-03_2026-12-11/` contains the complete twelve unified diffs and twelve separate per-file verification reports, the final SHA-256 manifest, executable isolated test harness and actual test results. 33/33 isolated functional/security/regression tests passed. Chromium managed-policy blockage prevented real-browser testing; Step D is required. Existing same-page Networking failure cause is not live-reproduced, and separate potential FTPets initialization-order issue is not in scope. See test evidence for details.
