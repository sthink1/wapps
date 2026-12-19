# RM-BU-02 — independent test evidence

December 19, 2026 | reviseMore | baseline 4da7fbb | owner-approved scope: confetti for new records only, 1500 ms before refocusing the existing saved message.

Reviewed authoritative root README, Core v1.0, Detailed v0.4.1, Decision Register v1.0, CLAUDE.md, TechSummary.md and WA_File_Development_and_Delivery_Process.md v1.2 §B.1 at Step A. Google Drive original metadata SHA-256 rechecked against accepted prior ZIP at Step B. No project, Drive, GitHub, DB, Render or production writes.

Shared authoritative dependency `httpdocs/js/confetti.js` SHA-256 `005e0e4fd766dcfde549949a358fb800becab63bb6a43e1c9675010942602541`, 341 bytes, inspected and executed unmodified, not included as a replacement. Its color values are #007bff, #f80738, #f0f20d (blue, pink-red, yellow; correction to Step A verbal green description). The actual helper checks typeof confetti, calls it with 300 particles/spread 180/origin x0 y1. It does not return the library promise. Same CDN version 1.9.3 as existing login and Weights.

## Complete structural tests
Python 3.12.16 / lxml and Node v24.24.0 / Acorn 8.19.0:
- `python change/test_structure.py ORIGINAL_DIR PACKAGE_DIR`
- `node --expose-internals change/test_js_structure.cjs ORIGINAL_DIR PACKAGE_DIR`

Original directory contains the exact prior accepted replacement files, separately obtained by owner or via prior ZIP; not included. Every full diff examined and independently applied/reversed. Parse all HTML, CSS byte equality and complete JS AST/comment equality modulo exact approved additions. Results:

```text
PASS BcardForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 11, 'select': 0, 'textarea': 1, 'button': 4, 'table': 2, 'script': 5, 'style': 1}, IDs=19; forward/reverse patch exact
PASS BestimateAllowanceForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 13, 'select': 3, 'textarea': 1, 'button': 11, 'table': 3, 'script': 5, 'style': 1}, IDs=37; forward/reverse patch exact
PASS BinForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 14, 'select': 2, 'textarea': 1, 'button': 11, 'table': 3, 'script': 5, 'style': 1}, IDs=37; forward/reverse patch exact
PASS BleaseRentForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 15, 'select': 1, 'textarea': 1, 'button': 8, 'table': 3, 'script': 5, 'style': 1}, IDs=31; forward/reverse patch exact
PASS BloanForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 17, 'select': 1, 'textarea': 1, 'button': 8, 'table': 3, 'script': 5, 'style': 1}, IDs=33; forward/reverse patch exact
PASS BoutForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 14, 'select': 2, 'textarea': 1, 'button': 11, 'table': 3, 'script': 5, 'style': 1}, IDs=37; forward/reverse patch exact
PASS BsubscriptionForm.html complete HTML tree excluding two approved scripts and examined inline JS; identical CSS bytes; {'form': 1, 'input': 16, 'select': 1, 'textarea': 1, 'button': 8, 'table': 3, 'script': 5, 'style': 1}, IDs=32; forward/reverse patch exact
PASS BcardForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 14 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BestimateAllowanceForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 31 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BinForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 31 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BleaseRentForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 29 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BloanForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 29 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BoutForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 31 top-level functions; all other handlers, variables, validation, endpoints and branches identical
PASS BsubscriptionForm.html complete inline JavaScript AST/comments after removing exactly approved nodes; 29 top-level functions; all other handlers, variables, validation, endpoints and branches identical
```

## Independent functional tests
`node change/test_function.cjs ORIGINAL_HTTPDOCS FINAL_HTTPDOCS PATH_TO_EXISTING_confetti.js`

Actual inline scripts and existing helper execute in Node VM; synthetic DOM fields, row handlers, auth token and backend responses, stub renderer. Timer interception records exact 1500 ms and permits deterministic ordering checks. One actual Node timer additionally exercised. New-record successful request produces no spray before response, then exact options, concurrent reset/list refresh before message; fast/slow refresh; failed list/description and thrown reset; missing library/helper and thrown renderer; failed and invalid POST; edit/delete/cancel unchanged; compare exact mutation requests to baseline. Description POST specifically tested on In, Out, Estimate/Allowance. These are targeted regressions due to changed shared completion flow. No live endpoints or database mutation. Results:

```text
PASS BinForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BinForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BoutForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BoutForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BsubscriptionForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BsubscriptionForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BloanForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BloanForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BleaseRentForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BleaseRentForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BestimateAllowanceForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BestimateAllowanceForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BcardForm.html POST response -> 300-particle existing spray -> 1500 ms timer + refreshed list -> exact message/scroll; PUT/DELETE/cancel unchanged; mutation requests identical
PASS BcardForm.html invalid and rejected POST, missing helper/library, throwing effect, refresh warning/exception, fast/slow refresh, no added mutation or incorrect failure
PASS BinForm.html real Node 1500 ms timer, elapsed 1517 ms (mock renderer, actual timer)
```

## Limitations / unresolved observations

- Chromium wrapper cannot launch: /usr/lib/chromium/chromium missing. No visual canvas or real scroll positioning, actual CDN load, offline/PWA caching, accessibility/motion or device testing claimed. Node time is not browser animation-completion proof; real duration can vary.
- Additional blocking head scripts can contribute to initialization delay under unavailable/slow CDN; same established WA dependency pattern. Missing library/helper or synchronous error cannot prevent save handling. Existing helper does not expose library's asynchronous completion/rejection, so asynchronous renderer errors not verified/intercepted.
- Existing forms lack a submission lock; the celebration delays final message display and widens the overlap window. Sequential use proven; rapid overlapping submissions/navigation during animation not verified. No unapproved lock/refactor. Discuss future mitigation if owner finds it necessary.
- Deferred iPhone testing, temporary Person/R2 cleanup, Resend investigation, track.html changes and earlier One Tree security findings remain deferred and not security-cleared. No new unexplained source differences. Existing accepted tests preserved.

## Package identity

Exact source hashes recorded in source_manifest.json and seven per-file reports. SHA256SUMS.txt covers all members except itself. Archive integrity, exact membership, individual member hashes, byte equality of extracted files and repeat of affected structural/functional verification against extracted pages are required prior to release. Evidence scripts are non-operational; never place them in httpdocs.
