# RM-WT-01 Step B — Independent test evidence

Environment: isolated scratch, Node v24.24.0; no live network, local WA source, GitHub, Render or real databases modified. Production project's runtime not independently verified here. Tests run on actual extracted original/final source functions and original/final active submit handlers with synthetic DOM and API responses. Test harness is supplied, not installed. Reproduce with Node:
```
node change/test_weights.cjs <owner-original-backup-path> httpdocs/Weights.html
```

Structural checks executed:
- Five unique reversible byte substitutions; exact forward/reverse reconstruction.
- Independent Git apply --check, forward apply, reverse apply; cmp exact in both directions.
- HTML event sequence 663 identical; seven script elements; only one inline script changed; complete scripts pass Node --check.
- Newest-first sort preserves stable ties and record groups; compare all main/child row markup, chart SVG, date label and bounds, errors and request traces.

Execution output:
```
PASS 1 unsorted input; ties; grouped activities; chart/date/error/API parity final IDs=104,105,103,102,101
PASS 2 independent chronological delta, escaping, missing activity assertions
PASS 3 existing Multiple toggle expands/collapses all child rows in both versions
PASS 4 actual date-range submit & filtered response final IDs=103,102
PASS 5 actual all-dates submit restores full table final IDs=104,105,103,102,101
PASS 6 actual month submit based on latest date final IDs=104,105,103
PASS 7 actual add submit with synthetic successful POST & refresh final IDs=109,104,105,103,102,101
PASS 8 actual edit submit with synthetic successful PUT & refresh final IDs=101,109,104,105,103,102
PASS 9 actual delete submit with synthetic successful DELETE & refresh final IDs=104,105,103,102
PASS 10 actual search submit (separate result order and markup unchanged) final IDs=104,105,103,102
PASS 11 HTTP 401 error and existing table preserved final IDs=104,105,103,102
PASS 12 HTTP 403 error and existing table preserved final IDs=104,105,103,102
PASS 13 HTTP 423 error and existing table preserved final IDs=104,105,103,102
PASS 14 HTTP 500 error and existing table preserved final IDs=104,105,103,102
PASS 15 offline/network failure final IDs=104,105,103,102
PASS 16 recovery and repeat refresh after error final IDs=104,105,103,102
PASS 17 empty baseline chart/label parity final IDs=
PASS 18 single baseline chart/label parity final IDs=104
PASS 19 same-date-only baseline chart/label parity final IDs=105,104
19/19 differential test cases PASS (Node VM, synthetic DOM/API; not live browser/backend)
```

Browser limitation: Playwright launch attempted with system Chromium; wrapper executable failed because underlying Chromium binary was absent. Bundled Chromium executable also absent. No real browser run or live server/database/authentication test undertaken. No claim of those tests passing. Full scope and known pre-existing findings in Weights.html.verification.md.

Archive verification protocol: ZIP integrity test, exact member allowlist, extracted member byte comparison against examined artifacts, SHA256SUMS verification, and rerun of differential harness with actual extracted replacement. Final source SHA-256 f3a5a1dd3596fbc550134a9d62035154edf9b5ddd8f2075f2c56aca871a69481 is the examined/tested source identity.
