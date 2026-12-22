# UI correction verification — December 22, 2026
Authority: active WonderfulAppsRender, branch etfService at approved base 904fc71 plus accepted uncommitted Phase 2. Fresh Drive copies verified exact Phase 2 hashes; propertyInfo and shared button CSS reviewed. Governing root README, Core v1.0, Detailed v0.4.1, D01–D14 Register, File Development Process v1.2 B.1, CLAUDE.md and TechSummary.md consulted. Current owner facts: sthink and eg both passed all ETF functions; separate personal keys now working. D01–D04 accepted. No repeated live provider requests, database or encryption change. D05 positive functional testing accepted as reported; cache-specific hit evidence remains separate.

## Actual independent tests
Node v24.24.0, Python 3, isolated DOM and fetch fixtures exercising exact delivered JS; no actual secrets or provider calls. HTML parser and CSS/JS structural checks. Original request equivalence uses exact authoritative original. Browser attempted using Playwright Chromium; launch failed because /usr/lib/chromium/chromium missing. No rendered visual pass asserted. Native dialog behavior/focus and compact sizing reviewed in source and exercised in DOM fixture only; confirm real-browser appearance, Close/Escape in Step D. 

```text
$ node --check ui_candidate/httpdocs/js/etfService.js

$ python ui_tests/structure.py
PASS HTML: matched elements/IDs, preserved header/description/status/footer/dependencies; three steps/link targets; result dialog labels and Close
PASS CSS: only removed unused .note and added two scoped rules; all existing rules including dialog and responsive intact; compact intrinsic-width rule
PASS JS: exact unchanged session guard, button factory, masked field, credential controls/input validation, status/restore, mutation requests, menu and lifecycle registration

$ node --test ui_tests/etfServiceUI.test.cjs
✔ three instruction buttons, correct placement, compact class, dialogs and focus; no provider footer (7.690353ms)
✔ all three saved-key workflows, centered result dialog invocation, no persistent fixture keys (11.399807ms)
✔ provider rejection, quota, network, malformed response, status refresh failure (3.505768ms)
✔ invalid inputs and duplicate requests blocked; reset closes dialogs and suppresses stale results (1.97286ms)
✔ result dismissed on pagehide; menu navigation retained (2.072557ms)
✔ original and final exact request equivalence across all five credential actions (6.935965ms)
ℹ tests 6
ℹ suites 0
ℹ pass 6
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 138.843515

```

## Final package verification
Complete original-to-final comparisons and forward/reverse byte reconstruction: 3/3 (2 operational, 1 documentation). Structural comparison and impact examination: 2/2 operational replacements. Six independent grouped workflow tests plus syntax and structural assertions PASS. Extracted exact ZIP contents are verified against SHA256SUMS and tests are rerun using the extracted operational files before delivery. The original prerequisites for rerunning bundled tests are the exact original files saved under ui_original/httpdocs (not distributed), and WA_UI_ROOT pointed at package root. No test fixtures are application dependencies.
