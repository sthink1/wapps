# RM-BU-01 — Step B independent test evidence
December 19, 2026 | reviseMore | owner-reported checkpoint a5a6ca0

Authoritative source: seven current Drive files, metadata and SHA-256 independently confirmed and rechecked; routes/budget.js reviewed read-only (SHA-256 fe09d89b0c6b512849533358821b96c88cc6f9406a22025f6d09a02b716508c8). Approved process v1.2 B.1, Core v1.0 and Detailed v0.4.1; retain exact form, table and original message position per final owner clarification. All test fixtures synthetic, no external network, database, GitHub, local WA source or Drive writes.

## Executed source and structural verification
Commands: python change/test_structure.py ORIGINAL_DIR FINAL_DIR SEMANTIC_RECONSTRUCTION_DIR; node --expose-internals change/test_js_structure.cjs ORIGINAL_DIR SEMANTIC_RECONSTRUCTION_DIR FINAL_DIR. Python lxml, Node v24.24.0 internal Acorn v8.19.0. All full, behavior and format patch paths apply and reverse; compare complete HTML and CSS, AST and comments; validate approved functional transformations. All formatting hunks covered by separate format diffs.

```text
PASS BinForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BoutForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BsubscriptionForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BloanForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BleaseRentForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BestimateAllowanceForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BcardForm.html authoritative/final hashes, full/behavior/format diffs bidirectional, entire HTML tree with only in-place status wrapper, exact CSS rule segments
PASS BinForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BoutForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BsubscriptionForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BloanForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BleaseRentForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BestimateAllowanceForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
PASS BcardForm.html complete semantic/final JS AST + comments, unchanged top-level definitions/handlers, precise loader/reset/request/validation/catch parity
```

## Executed independent functional tests
Command: node change/test_function.cjs ORIGINAL_DIR FINAL_DIR. Actual page inline scripts run in isolated Node VM with mock DOM elements, fake authorization token, synthetic fetch response fixtures and recorded scrollIntoView calls. Compare exact original and final mutation requests (headers, path, body, method), create→row select→update→cancel/delete→New/navigation; negative cases include empty and rejected mutation, preserved selected/unsaved state, refresh failure with no retry, description refresh races. No real WA data or live requests.

```text
PASS BinForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BinForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry, delayed and fast description failure, table-only refresh failure
PASS BoutForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BoutForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry, delayed and fast description failure, table-only refresh failure
PASS BsubscriptionForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BsubscriptionForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry
PASS BloanForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BloanForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry
PASS BleaseRentForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BleaseRentForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry
PASS BestimateAllowanceForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BestimateAllowanceForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry, delayed and fast description failure, table-only refresh failure
PASS BcardForm.html create/update/delete, selection, cancel, New, Budget navigation, exact original/final mutation requests and save scroll
PASS BcardForm.html validation, rejected create/update/delete, unsaved state, confirmed-save refresh failure, no retry
```

## Browser limitation and outstanding findings
System Chromium wrapper cannot launch because /usr/lib/chromium/chromium is absent; Playwright launch with executablePath /usr/bin/chromium failed. No real rendered appearance, viewport scrolling, native focus, assistive technology, live DB, actual session/network or mobile acceptance claimed. Step D is targeted browser acceptance. Existing accepted tests, iPhone testing, temporary Person/R2 cleanup, Resend investigation, track changes and prior security findings remain preserved/deferred. No new unresolved source finding within approved changes; no unexplained differences.

## Package identity procedure
source_manifest.json and per-file reports record original/semantic/final SHA-256. SHA256SUMS.txt lists every member except itself. ZIP integrity, exact member set and hashes will be checked after extraction in scratch, and tests repeated against extracted operational pages, establishing exact packaged file identity. This is not a repetition of prior owner acceptance tests.
