# FTPersonNew.html — original-to-final verification

- Exact WA-relative destination: `httpdocs/FTPersonNew.html`
- Disposition: REPLACE
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `5B507806D5B9DC3CEEBE885FF254C50B63EE2F534E16DF43DE0547FB29BF4378`
- Final SHA-256: `FDB3A760D3FD56B3847A2337472F26E1FA478D7A0588485235BC1420EF5C2214`
- Original bytes: 11472; final bytes: 11596.

## Scope

F01/F02: common picture field host and metadata display. F03 package: version query updated for shared helper and page controller; no new-person menu or other UI change.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. HTML structural inspection: PASS; no duplicate IDs, shared module precedes page controller. See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
