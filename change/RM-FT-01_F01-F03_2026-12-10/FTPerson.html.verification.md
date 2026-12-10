# FTPerson.html — original-to-final verification

- Exact WA-relative destination: `httpdocs/FTPerson.html`
- Disposition: REPLACE
- Baseline: authoritative Drive originals retrieved in the current F01/F02 investigation; three installed consolidation sources byte-identical to the Complete Picture Standardization ZIP. Original HTML files match the prior authoritative retrieval hashes. No change to authority by assistant.
- Original SHA-256: `B6309A7028531767124B9BCCCC4E7F7EDAC518D5CE69F622BA4808D8091F1657`
- Final SHA-256: `931B434684C086BE9FEEA985FB222205B94316C0FCA17190DDF71D2FAB210241`
- Original bytes: 32956; final bytes: 32918.

## Scope

F01/F02: common entry field host and profile metadata display. F03: scoped image interaction CSS (touch callout, selection, touch-action, visible keyboard focus), popup size/overflow constraints, updated interaction instructions and script version queries.

## Verification

Exact full-file comparison, unified diff, forward patch reconstruction and reverse reconstruction: PASS. HTML structural inspection: PASS; no duplicate IDs, shared module precedes page controller. See test_evidence.md for executed checks and limits.

## Rollback

Restore the exact pre-install file from owner backup and verify original SHA-256. For the new helper, remove only after restoring both dependent pages. Roll back all six files together; source rollback does not undo DB or R2 changes.
