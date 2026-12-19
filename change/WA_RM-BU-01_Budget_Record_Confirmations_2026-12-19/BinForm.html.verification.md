# BinForm.html — Standard #1 functional preservation verification
December 19, 2026 | reviseMore | RM-BU-01 | Step B

## Authoritative baseline and scope
- Google Drive WonderfulAppsRender/httpdocs/BinForm.html; file ID 1V0jKz4uI5ld0rGcM4cME8mcR-p350Nvz; last modified 2026-12-08T22:52:20.911Z; metadata rechecked before packaging. Original SHA-256 matches Drive.
- Original: 49,986 bytes; SHA-256 `bc343a01941a2275e32c5c9f6e69ccc9a02f51370d2fa71bf0884241d48f6f10`.
- Semantic-only intermediate SHA-256: `5844aad97b3c7818a578dd7c196170bf267807c27f6b2bacc7988be5b1f6767e` (reconstruct from behavior.diff; not delivered as operational source).
- Final: 54,189 bytes; SHA-256 `bf0c390a4283a35996b631e90e3fca8219c3c720723431f854e72b953534f2ad`.
- Owner authorized Step A and amended it to require **no relocation** of message/form/table. Scope is typed confirmations on create/update/delete, durable success after resets, separate refresh failure, scroll to existing message, status announcements and formatting. Root README, Core v1.0, Detailed v0.4.1, Decision Register v1.0 and process v1.2 B.1 consulted in Step A; original source and route reviewed. No direct source, database or repository modification.

## Every source difference
Complete original→final unified diff: BinForm.html.diff (42 hunks). It is decomposed without loss into BinForm.html.behavior.diff (9 hunks) and BinForm.html.format.diff (42 hunks). All three patches apply forward and reverse byte-for-byte, including original line endings and final newline state. No original source supplied.

| Behavior-only diff hunk | Justification |
|---|---|
| `@@ -345,7 +345,7 @@` | In-place live status wrapper; existing formMessage node, ID/class and position after actions retained. |
| `@@ -522,11 +522,14 @@` | showMessage: optional reveal, class set before text, scrollIntoView only for explicit post-mutation outcome. |
| `@@ -539,7 +542,7 @@` | loadDescriptions: add optional reportError parameter. |
| `@@ -557,19 +560,22 @@` | loadDescriptions: true/false completion and optional error reporting; loadRecords: parameter and true on empty table. |
| `@@ -585,9 +591,12 @@` | loadRecords: true/false completion and optional error reporting; row generation retained. |
| `@@ -635,7 +644,7 @@` | resetForm: optional reportError parameter. |
| `@@ -645,9 +654,25 @@` | resetForm: clear message before returning description promise; finishRecordChange: await both reads, report actual operation and refresh warnings. |
| `@@ -676,10 +701,8 @@` | Submit: retain path, method, body, validation and catch; remove old disappearing success sequence and call coordinator after confirmed request. |
| `@@ -689,10 +712,8 @@` | Delete: retain selected-ID/confirmation/request/catch, call coordinator for typed deletion and refresh status. |

### Structural and functional mapping (all changed code)
| Component | Authorized change, preservation and impact |
|---|---|
| HTML status | Wrap the existing formMessage in a persistent role=status, aria-live=polite, aria-atomic=true container, at exactly its original position within entryForm, directly after form-actions. No relocation or new visible element. Existing ID, class and clear/display behavior preserved. Table stays after form. Empty status wrapper has no intended visible box; real layout/assistive technology acceptance pending. |
| showMessage | Use existing ID, class and textContent, set class first then text, optional reveal=false. When coordinator explicitly requests reveal, invoke scrollIntoView with block:start and behavior:auto after visible text. No other message automatically scrolls. No HTML injection. Existing success/error styling unchanged. |
| loadRecords | Same API GET /budget/in?status=all, same array and empty table rendering, row cell values, ordering, event handlers and DOM targets. Optional reportError defaults true; return true on success including empty table, false on catch; suppress only immediate display for coordinated refresh. |
| loadDescriptions | loadDescriptions retains GET endpoint, options/selection population and error catch. Return true/false; non-save callers retain existing error display. On save/delete coordinate description and table refresh in parallel and retain both outcomes. |
| resetForm | Optional reportError parameter and return actual description-refresh promise; preserve all prior form reset, recurrence reset, clearing selection, button state and defaults. Clear message before starting the refreshed descriptions. Normal reset/new callers still get usual error display. |
| finishRecordChange (new) | After acknowledged mutation, reset then reload. For description pages await the description and table read promises in parallel. Build typed message from known record type and confirmed action; include one or both fixed refresh warnings if required, and show/scroll once after completion. A caught exceptional refresh/reset produces explicit “Unable to refresh the page” while preserving the acknowledged mutation outcome. No automatic mutation retry. |
| Main submit | All pre-request code, validation, payload, selected-ID path, method and error catch are AST-identical. Actual request still executes once. After success use method captured before reset to choose “In record created” (POST) or “In record updated” (PUT); coordinate refresh and display after reset. No false success on rejected request. |
| Delete | Preserve selected-ID check, confirm/cancel, endpoint, request, catch; after successful DELETE show “In record deleted” and coordinate refresh. Scroll on successful delete as originally approved in Step A. |
| Remaining JS | Every other top-level statement/function and every external script reference unchanged under AST and parsed HTML comparison. This includes editRecord, record click handlers, new/budget navigation, payload construction, amount rounding, date-only inputs, recurrence preview/calculation controls where applicable, description modal and sanitizer hooks, auth, service worker and usage tracking. No new calls to backend, no changed route or request body. |
| CSS | Exact original selector/declaration segments compared (including value interiors); only boundary whitespace changed. Same display:none/show/success/error rules and responsive rules. All tags, attributes, text, section order, inputs, modal elements and dependencies match after unwrapping the approved live region and excluding embedded language content independently verified. |

### Formatting-only differences
All 42 hunks of BinForm.html.format.diff are approved whole-file formatting. Each range is listed below, and the complete formatting patch is separately supplied. This stage uses whitespace-only HTML formatting at block, flex/grid, select and table boundaries; retains meaningful text and inline text; applies CSS indentation/line separation; and pretty-formats inline JS with token-aware whitespace around statements and blocks. Long template literals are intentionally not split internally to preserve byte-sensitive strings. Original newline convention retained. No changes to identifiers, strings, AST control flow or CSS selector/value interiors. Complete semantic/final AST and comment equality, normalized DOM equality and exact CSS segments independently passed. Formatting is not used to hide functional changes.
- `@@ -1,23 +1,21 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -38,7 +36,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -61,21 +61,40 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -84,8 +103,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -111,20 +131,30 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -139,10 +169,18 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -162,7 +200,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -172,13 +212,25 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -188,7 +240,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -197,7 +251,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -206,7 +262,9 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -220,7 +278,10 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -234,15 +295,24 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -263,7 +333,6 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -274,109 +343,99 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -386,101 +445,106 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -489,70 +553,80 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -560,14 +634,13 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -591,33 +664,39 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -625,7 +704,6 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -638,12 +716,15 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -655,25 +736,24 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -687,52 +767,51 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -751,22 +830,23 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -784,7 +864,6 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -793,20 +872,25 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -815,23 +899,19 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -843,16 +923,14 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -864,15 +942,14 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -886,7 +963,8 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -897,7 +975,8 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -919,7 +998,8 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -942,15 +1022,13 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -958,13 +1036,15 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -977,7 +1057,8 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -985,7 +1066,8 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -993,7 +1075,6 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -1001,7 +1082,6 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -1009,53 +1089,59 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -1063,13 +1149,11 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -1079,32 +1163,31 @@` — whitespace/readability only (covered by complete structural comparison).
- `@@ -1117,29 +1200,23 @@` — whitespace/readability only (covered by complete structural comparison).

## Functional and regression evidence
- Actual original/final inline scripts executed with synthetic DOM objects and mocked fetch, with same credentials fixture, successful create, select saved row, update, cancel deletion, successful deletion, New and Budget Page navigation. Exact original/final mutation method, URL, headers and JSON payloads equal. Original In/Out disappearing-message bug reproduced when applicable. Final confirmations and target scroll observed in the simulated DOM.
- Rejected create/update/delete and invalid empty fields preserve unsaved state and issue no automatic retries. Delayed description failure, fast description failure, combined table/description failure and table-only failure exercised. No live backend or credentials used.
- Table refresh success (including empty), table refresh failure following acknowledged mutation, typed message and explicit separate failure warning verified. Scroll target and options recorded by mock, not rendered.
- Full original/final HTML, CSS, JS comparison and forward/reverse diff checks PASS. Method/path/body/validation/catch parity and unchanged top-level statements/functions checked by parsed JS AST. Semantic intermediate reconstructed by applying delivered diff. Exact tested source hash in manifest.
- Test scripts and detailed actual results: test_structure.py, test_js_structure.cjs, test_function.cjs, test_evidence.md.

## Limitations, risk, remaining work
No real rendered browser viewport, native focus/scroll positioning, screen-reader announcement, live backend/database/CRUD, physical devices or PWA acceptance. Chromium executable absent; Playwright launch failed. Simulated DOM and API are not native browser/server tests. Whitespace-only changes were checked structurally but actual visual appearance must be confirmed during Step D. Existing accepted tests preserved; no broad requalification. Historical transport/session, API error provenance/security and other deferred findings remain outside this authorized scope. Other description-modal behavior is unchanged (including pre-existing swallowed description reload errors in non-mutation paths); no claim of broad remediation. No unexplained differences remain. No newly identified unresolved defect in the scoped implementation. Owner performs local acceptance, backup/rollback, installation and commit per install/INSTALL.md.
