# httpdocs/FTPerson.html — Standard #1 verification

Approved RM-FT-04, December 11, 2026. REPLACE.

Baseline: authoritative Drive copy retrieved in preceding examination; mounted file `FTPerson.html`. Matches exact entry in accepted RM-FT-02/03 ZIP. 
Original SHA-256: `84ed02e73d872c448e3a45c0ad34e0f7c9dce81f1e03423a0f7e5fe3361c9697`
Final SHA-256: `1eca56b2f647d4393a12abb1768c7d88a3960cc240c0107e7775e5abcdfc0580`

## Every difference
Two script URL query strings changed to 20261211-pets1 (FTPets.js and FTPerson.js) to avoid stale script versions. All markup, IDs, styles, script order, remaining script URLs and text are byte-identical.

Unified diff: 2 added and 2 deleted lines (replacement lines counted both ways). All hunks examined. No unrelated changes. CRLF preserved. Forward and reverse patch reconstruction byte-for-byte PASS. Zero unexplained differences.

## Structural and functional verification
HTML tag/attribute inventory: 782 entries identical except two expressly approved script version values.
See test.cjs and test_results.txt for executed isolated integration/handler tests. Privacy helper, backend and database are unchanged. Actual browser authorization, backend persistence and R2 image operations not exercised here; owner acceptance required.
