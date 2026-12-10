# familyTree.js — original-to-final verification

- Exact WA-relative destination: `routes/familyTree.js`
- Disposition: REPLACE
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `C17744FB34EE9681519B93CC6D199AF4D4B5DEAF87C0A9E95ECB00896F538B3B`
- Final SHA-256: `27B0F0AB1CB1053730AAD52395E00F5A157FD0D9B8FADDB39CA9671F3D4A4065`
- Original bytes: 307987; final bytes: 310165.

## Scope

F01/F02: common validated profile metadata storage including replacement, blanks and omitted fields. Byte-identical to pending F01/F02 candidate; no additional F03 backend, DB or R2 changes.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. Node.js syntax check: PASS (22.16.0). See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
