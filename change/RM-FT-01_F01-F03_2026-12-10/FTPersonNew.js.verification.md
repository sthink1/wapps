# FTPersonNew.js — original-to-final verification

- Exact WA-relative destination: `httpdocs/js/FTPersonNew.js`
- Disposition: REPLACE
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `6963432F3080BA5BCFF5DEA892659D13D23DBEC6148A350C45E3D13E592C1801`
- Final SHA-256: `75505F707A66437D486959CF10CF3A44DD92A3540694E0406E700F1250DE7EB4`
- Original bytes: 16214; final bytes: 15844.

## Scope

F01/F02: common entry fields, shared upload and metadata display. Byte-identical to pending F01/F02 candidate; no F03 logic changes.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. Node.js syntax check: PASS (22.16.0). See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
