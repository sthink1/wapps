# Standard #1 — Functional Preservation Verification
RM-WT-01 | December 17, 2026 | Section B.1, WA_File_Development_and_Delivery_Process.md v1.2

## Authority and scope
Step A approved: main Weights table newest dates first (descending calendar dates), preserving chronological computations, separate SEARCH and print and unrelated behavior. Authoritative original read from WonderfulAppsRender: httpdocs/Weights.html (Drive file ID 1ePlGJnXIRQ5TXQy8uDbroOQrTXMVgU3Z); the downloaded bytes match Drive SHA-256 metadata. Owner checkpoint 11c7d30 remains unchanged and was not independently inspected in Step B. No writes to any authoritative location. Original bytes 82,623; final 82,988. Original CRLF 1,969; final CRLF 1,978; neither has a UTF-8 BOM. Existing formatting outside the approved edits deliberately retained byte-for-byte.

## Level 1 — Every difference justified
Unified diff is the exact original-to-final comparison. Five unique source replacements, all in fetchAndRenderData:
| Original area | Difference | Justification |
|---|---|---|
| Before chronological loop (line 792) | Declare const rowGroups = [] | Store complete groups independently of calculations. |
| Main row append (line 824) | Replace direct append with const rows = [mainRow] | Begin the record's row group. Existing row HTML and values unchanged. |
| Activity child append (line 837) | Replace direct append with rows.push(expandableRow) | Retain child order and association with its original main record. |
| Before chart-point collection | Insert rowGroups.push({ date: weight.DateWeight, rows }) and blank line | Save group with matching date, without changing chart logic. |
| After chronological loop | Add comment, descending date-only comparator, group iteration, row append iteration, closing delimiter and spacing | Stable modern JavaScript sort reverses date ordering but does not reverse equal-date groups; display each group in order. Original loop closure remains; added closure belongs to new iteration. |

No other source differences, removals or formatting changes. The original data sort remains ascending, not reversed. Reversing the five targeted byte substitutions reconstructed the original exactly; forward substitutions constructed the final. Git apply on independent scratch copy and reverse apply both succeeded with byte equality. The diff contains 11 added and 2 removed lines (net 9).

## Level 2 — Complete structural comparison
Python HTMLParser event comparison: 663 events identical, including tags, attributes, non-script text, comments, entities and CSS text. Seven script elements, six external script references unchanged; only one inline script changed. Original and revised complete inline scripts both passed Node --check. Full bytes outside the five edits are identical. All other HTML structure, IDs, modals, labels, event registration, CSS and scripts are unchanged. No other file is created, revised or removed in the operational project.

## Level 3 — Functional impact
- Main table: changed only presentation order of complete row groups. Stable date ties retain baseline order. ID, date formatting, weight formatting, activity escaping, unknown fallback, multi-activity rows and button markup unchanged. DOM rows now collected before attachment; for supported API data the final DOM groups differ only in order. With an unexpected exception during row construction, partial rendering could differ (previously rows appended progressively, now collected before append); the existing error handler remains unchanged. No such exception was observed on test fixtures. This is not a claim of equivalence for arbitrary malformed data or browser resource failures.
- Chronological delta math and CSS/color classes unchanged. Oldest visible record remains N/A; each other record compares to its predecessor in the existing ascending input (including ties).
- Earliest/latest bounds and range label are calculated from ascending data before display sorting. All Dates, month, year and custom modal handlers remain unchanged; endpoints and range parameter generation unchanged.
- Chart accumulation, min/max, point sort, SVG markup and geometry unchanged; exact differential outputs tested. No chart reversal.
- Add/edit/delete actions retain verbatim handlers, validation, endpoints, request payloads, authorization wrapper and refresh call. After success the refreshed display reflects the new order; failure logic not edited. No live backend/database operation performed.
- SEARCH and print handlers remain byte-identical; SEARCH executes separately, consumes the original ascending search endpoint and retains order; print is statically preserved, not invoked.
- Auth, session handling, input safety, color controls, confetti, storage, navigation, usage tracking, PWA registration and all unrelated functions remain byte-identical. Existing backend routes/weights.js has ascending GET and separate ascending SEARCH query; neither changed. Existing sw.js uses network-first HTML revalidation; no SW/cache version update included or authorized. No security, schema, API, dependency or production changes.

## Level 4 — Independent tests and regression results
See test_evidence.md and test_weights.cjs. The test harness executes original and revised extracted source functions/handlers (not rewritten copies) in Node VM with synthetic DOM, API responses and state, comparing row-group HTML, chart SVG, range labels, endpoints/payloads, alerts/error and selected state. Explicit expected order and delta assertions supplement differential comparisons. 19/19 cases passed. This is scoped regression testing; no previous accepted tests reopened.

Limitations / existing findings:
- No usable Chromium executable in the execution environment; real-browser rendering, CSS layout, native DOM events, PWA behavior, authentic login and DB persistence are not independently exercised. Step D local acceptance is required. Actual handlers ran with synthetic dependencies; full page initialization, edit form loading/validation paths, custom colors and print window not run. Year-specific calculation and invalid-range rejection were inspected, not independently executed. No claim of those tests passing.
- Original Multiple toggle expands/collapses all expandable rows in the table, rather than only the chosen group. Verified same behavior in both; not corrected here.
- Original delete-button open handler calls toISOString on earliestDate/latestDate when those variables hold strings; potential TypeError from static examination, not exercised. The active delete submit handler was exercised directly with valid synthetic dates. Existing issue is outside Step A scope; no claim that delete modal opens successfully.
- Empty/single-date chart markup is unchanged (existing Infinity/NaN geometry may occur); no repair authorized. No newly identified unexplained source difference or failure in executed scope.
- Deferred iPhone testing, temporary Person/R2 cleanup, Resend investigation and deferred security findings remain deferred; previous accepted evidence and owner-reported 11c7d30 development checkpoint preserved.

## Level 5 — Exact delivery
Original SHA-256: ac1fa9fa6d36db218a417d9858a03e0b3773266ce45bd51af98c9102d6eef00a
Final SHA-256: f3a5a1dd3596fbc550134a9d62035154edf9b5ddd8f2075f2c56aca871a69481
The ZIP contains the complete final httpdocs/Weights.html, not a patch-only delivery. SHA256SUMS.txt covers operational file and evidence files other than itself. Exact archived source is checked against the examined file and the tests rerun against an extracted copy. No original source copy included; owner-controlled original backup required. See install/INSTALL.md and test_evidence.md.
