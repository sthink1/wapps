# httpdocs/js/FTPerson.js — Standard #1 verification

Approved RM-FT-04, December 11, 2026. REPLACE.

Baseline: authoritative Drive copy retrieved in preceding examination; mounted file `FTPerson.js`. Matches exact entry in accepted RM-FT-02/03 ZIP. 
Original SHA-256: `7b7a195a7b816ab141b0a282cbe5b2c0a795ed4d5b1f60ea54a36223140de440`
Final SHA-256: `d4571d92bfb4d25291f6a40ae56f8ae2f6161207c10ed8436e8366fadb9fef69`

## Every difference
One existing Promise.all item receives a trailing comma; one new item calls window.FTPets.init(). Both changes are necessary to load pets only after ensurePageAccess succeeds and loadPerson completes. All other source bytes, named functions, handlers, routes, picture controls and return-navigation code unchanged. The pet load catches its own API errors as before.

Unified diff: 2 added and 1 deleted lines (replacement lines counted both ways). All hunks examined. No unrelated changes. CRLF preserved. Forward and reverse patch reconstruction byte-for-byte PASS. Zero unexplained differences.

## Structural and functional verification
Named function declarations: 52/52, identical names/order. Syntax PASS (Node v22.16.0).
See test.cjs and test_results.txt for executed isolated integration/handler tests. Privacy helper, backend and database are unchanged. Actual browser authorization, backend persistence and R2 image operations not exercised here; owner acceptance required.
