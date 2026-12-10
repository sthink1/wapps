# FTPerson.js — original-to-final verification

- Exact WA-relative destination: `httpdocs/js/FTPerson.js`
- Disposition: REPLACE
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `4C3282804C663FE432F69421EA3EE13325E67513FD15644E02A779F3B3C109FB`
- Final SHA-256: `4F55EF5AA1567DCBB3B0D557381CA41141B7F1E3A36F4617A166290ADF8ADDC0`
- Original bytes: 59003; final bytes: 57513.

## Scope

F01/F02: shared entry/reset/upload and metadata formatting, clear metadata on failed read. F03: shared bind/unbind for real profile/life pictures only, cancel stale interactions before reload, close old popup and zoom, clear selected context, clamp popup to viewport, keyboard opening and Escape focus return. Existing Delete and Make Profile request logic unchanged.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. Node.js syntax check: PASS (22.16.0). See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
