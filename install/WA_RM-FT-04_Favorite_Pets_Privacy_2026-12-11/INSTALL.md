# RM-FT-04 — installation and rollback

Approved scope: Favorite Pets initialization after successful Person authorization. Active branch reviseMore; prerequisite owner-accepted RM-FT-02/03 installed locally and synced to Drive. No commit/deployment/database change authorized. Install only in WonderfulAppsRender.

## Replacement manifest

| WA-relative path | Original SHA-256 | Final SHA-256 |
|---|---|---|
| `httpdocs/js/FTPerson.js` | `7b7a195a7b816ab141b0a282cbe5b2c0a795ed4d5b1f60ea54a36223140de440` | `d4571d92bfb4d25291f6a40ae56f8ae2f6161207c10ed8436e8366fadb9fef69` |
| `httpdocs/js/FTPets.js` | `47d4a38c8c64c8fdf17db625b3b6999248b9c54f5131361b47ac00086d0fdede` | `5e4f3c4f7eec688a9f17a2294e0b62a4e805dd171920c3d26f22c3c3334de435` |
| `httpdocs/FTPerson.html` | `84ed02e73d872c448e3a45c0ad34e0f7c9dce81f1e03423a0f7e5fe3361c9697` | `1eca56b2f647d4393a12abb1768c7d88a3960cc240c0107e7775e5abcdfc0580` |

All three are REPLACE. Preserve backups outside public httpdocs. Verify original hashes before replacing; stop on mismatch. Copy only three operational files to corresponding paths and synchronize to active Drive. Preserve evidence folders as appropriate.

Verify final hashes with PowerShell Get-FileHash -Algorithm SHA256. From extracted package root run `node change/RM-FT-04/test.cjs` (expected 15/15 PASS); syntax checks `node --check httpdocs/js/FTPerson.js` and `node --check httpdocs/js/FTPets.js`.

## Acceptance
Use local server with verified test DB. Refresh browser. Ordinary user, Person 237 private: cancel key, confirm no pet request; reopen and enter correct key, verify empty state/no error and four controls. Add a synthetic pet, edit and delete it; use non-email test data only. Check public temporary Person 235 and administrator access; return from Contact to same private Person. Test pet picture only after verifying exact proposed R2 key is absent, and remove only newly created test object; shared R2 means never modify existing production objects. Preserve prior accepted picture and navigation results; targeted check only. No live tests performed by assistant.

## Rollback
Restore all three pre-change backups together, verify original hashes, synchronize active Drive and refresh browser. No schema changes. Any test-created rows/images require separate controlled cleanup. No commit, push, merge or deployment until explicit authorization.
