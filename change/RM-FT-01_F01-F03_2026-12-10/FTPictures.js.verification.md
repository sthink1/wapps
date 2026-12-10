# FTPictures.js — original-to-final verification

- Exact WA-relative destination: `httpdocs/js/FTPictures.js`
- Disposition: NEW
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `N/A — new file`
- Final SHA-256: `E7CB3476A63849972B0BB99A391D0CF08CB21203ED12B7BC69B2D0DDDEA6CB68`
- Original bytes: 0; final bytes: 7695.

## Scope

New shared module: entry fields, metadata, upload and rendering from F01/F02, plus F03 common pointer/long-press, contextmenu, click/tap and keyboard interaction controller, with disposable bindings, 550 ms timer, 10 px movement cancellation, duplicate suppression, accessible focus/label and detached-element check.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. Node.js syntax check: PASS (22.16.0). See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
