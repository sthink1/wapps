# BcardForm.html — Standard #1 functional preservation verification
December 19, 2026 | reviseMore | RM-BU-01 | Step B

## Authoritative baseline and scope
- Google Drive WonderfulAppsRender/httpdocs/BcardForm.html; file ID 1djbQmhwhXUJD-Exk6BsWFi5yE3eVCGVm; last modified 2026-12-08T22:52:20.908Z; metadata rechecked before packaging. Original SHA-256 matches Drive.
- Original: 15,392 bytes; SHA-256 `942179c275cbac3f88485c786ee2da63f7a8542453a39385f2a0e0f4666313db`.
- Semantic-only intermediate SHA-256: `2fbc9127b5cdb1d537635656671f3230dd510e200efdb64a28826a57b6f2241a` (reconstruct from behavior.diff; not delivered as operational source).
- Final: 26,644 bytes; SHA-256 `ebfc77e43e890584ddfaf55da2f3bd66f788ce8f7743c6d2e5d18710dac32a78`.
- Owner authorized Step A and amended it to require **no relocation** of message/form/table. Scope is typed confirmations on create/update/delete, durable success after resets, separate refresh failure, scroll to existing message, status announcements and formatting. Root README, Core v1.0, Detailed v0.4.1, Decision Register v1.0 and process v1.2 B.1 consulted in Step A; original source and route reviewed. No direct source, database or repository modification.

## Every source difference
Complete original→final unified diff: BcardForm.html.diff (1 hunks). It is decomposed without loss into BcardForm.html.behavior.diff (2 hunks) and BcardForm.html.format.diff (1 hunks). All three patches apply forward and reverse byte-for-byte, including original line endings and final newline state. No original source supplied.

| Behavior-only diff hunk | Justification |
|---|---|
| `@@ -28,7 +28,7 @@` | In-place live status wrapper; existing formMessage node, ID/class and position after actions retained. |
| `@@ -45,6 +45,38 @@` | Combined compact inline JS hunk: showMessage, loadRecords, finishRecordChange and main submit/delete paths. See symbol-by-symbol map below. |

### Structural and functional mapping (all changed code)
| Component | Authorized change, preservation and impact |
|---|---|
| HTML status | Wrap the existing formMessage in a persistent role=status, aria-live=polite, aria-atomic=true container, at exactly its original position within entryForm, directly after form-actions. No relocation or new visible element. Existing ID, class and clear/display behavior preserved. Table stays after form. Empty status wrapper has no intended visible box; real layout/assistive technology acceptance pending. |
| showMessage | Use existing ID, class and textContent, set class first then text, optional reveal=false. When coordinator explicitly requests reveal, invoke scrollIntoView with block:start and behavior:auto after visible text. No other message automatically scrolls. No HTML injection. Existing success/error styling unchanged. |
| loadRecords | Same API GET /budget/cards?status=all, same array and empty table rendering, row cell values, ordering, event handlers and DOM targets. Optional reportError defaults true; return true on success including empty table, false on catch; suppress only immediate display for coordinated refresh. |
| loadDescriptions | No loadDescriptions function on this page; no new description request. |
| resetForm | Unchanged (complete AST equality); no descriptions refresh. |
| finishRecordChange (new) | After acknowledged mutation, reset then reload. For description pages await the description and table read promises in parallel. Build typed message from known record type and confirmed action; include one or both fixed refresh warnings if required, and show/scroll once after completion. A caught exceptional refresh/reset produces explicit “Unable to refresh the page” while preserving the acknowledged mutation outcome. No automatic mutation retry. |
| Main submit | All pre-request code, validation, payload, selected-ID path, method and error catch are AST-identical. Actual request still executes once. After success use method captured before reset to choose “Credit Card record created” (POST) or “Credit Card record updated” (PUT); coordinate refresh and display after reset. No false success on rejected request. |
| Delete | Preserve selected-ID check, confirm/cancel, endpoint, request, catch; after successful DELETE show “Credit Card record deleted” and coordinate refresh. Scroll on successful delete as originally approved in Step A. |
| Remaining JS | Every other top-level statement/function and every external script reference unchanged under AST and parsed HTML comparison. This includes editRecord, record click handlers, new/budget navigation, payload construction, amount rounding, date-only inputs, recurrence preview/calculation controls where applicable, description modal and sanitizer hooks, auth, service worker and usage tracking. No new calls to backend, no changed route or request body. |
| CSS | Exact original selector/declaration segments compared (including value interiors); only boundary whitespace changed. Same display:none/show/success/error rules and responsive rules. All tags, attributes, text, section order, inputs, modal elements and dependencies match after unwrapping the approved live region and excluding embedded language content independently verified. |

### Formatting-only differences
All 1 hunks of BcardForm.html.format.diff are approved whole-file formatting. Each range is listed below, and the complete formatting patch is separately supplied. This stage uses whitespace-only HTML formatting at block, flex/grid, select and table boundaries; retains meaningful text and inline text; applies CSS indentation/line separation; and pretty-formats inline JS with token-aware whitespace around statements and blocks. Long template literals are intentionally not split internally to preserve byte-sensitive strings. Original newline convention retained. No changes to identifiers, strings, AST control flow or CSS selector/value interiors. Complete semantic/final AST and comment equality, normalized DOM equality and exact CSS segments independently passed. Formatting is not used to hide functional changes.
- `@@ -1,82 +1,696 @@` — whitespace/readability only (covered by complete structural comparison).

## Functional and regression evidence
- Actual original/final inline scripts executed with synthetic DOM objects and mocked fetch, with same credentials fixture, successful create, select saved row, update, cancel deletion, successful deletion, New and Budget Page navigation. Exact original/final mutation method, URL, headers and JSON payloads equal. Original In/Out disappearing-message bug reproduced when applicable. Final confirmations and target scroll observed in the simulated DOM.
- Rejected create/update/delete and invalid empty fields preserve unsaved state and issue no automatic retries. Table refresh rejection exercised. Existing minimum-payment alternative validation also exercised. No live backend or credentials used.
- Table refresh success (including empty), table refresh failure following acknowledged mutation, typed message and explicit separate failure warning verified. Scroll target and options recorded by mock, not rendered.
- Full original/final HTML, CSS, JS comparison and forward/reverse diff checks PASS. Method/path/body/validation/catch parity and unchanged top-level statements/functions checked by parsed JS AST. Semantic intermediate reconstructed by applying delivered diff. Exact tested source hash in manifest.
- Test scripts and detailed actual results: test_structure.py, test_js_structure.cjs, test_function.cjs, test_evidence.md.

## Limitations, risk, remaining work
No real rendered browser viewport, native focus/scroll positioning, screen-reader announcement, live backend/database/CRUD, physical devices or PWA acceptance. Chromium executable absent; Playwright launch failed. Simulated DOM and API are not native browser/server tests. Whitespace-only changes were checked structurally but actual visual appearance must be confirmed during Step D. Existing accepted tests preserved; no broad requalification. Historical transport/session, API error provenance/security and other deferred findings remain outside this authorized scope. Other description-modal behavior is unchanged (including pre-existing swallowed description reload errors in non-mutation paths); no claim of broad remediation. No unexplained differences remain. No newly identified unresolved defect in the scoped implementation. Owner performs local acceptance, backup/rollback, installation and commit per install/INSTALL.md.
