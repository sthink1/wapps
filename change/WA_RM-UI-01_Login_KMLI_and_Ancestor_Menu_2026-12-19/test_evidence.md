# RM-UI-01 — independent Step B test evidence
December 19, 2026 | reviseMore | checkpoint 48a8c8a

Authority: WonderfulAppsRender root README, Core Standards v1.0, Detailed Technical Standards v0.4.1, Decision Register, File Development and Delivery Process v1.2 §B.1, and applicable project entry/technical documentation consulted in Step A. Only the approved two pages revised; track changes explicitly deferred. Read-only authority and previous accepted results preserved.

## Executed tests
Python lxml structural comparison, exact bytes and Git diff roundtrip in temporary scratch directories, and Node VM tests using actual inline scripts with synthetic local DOM/API responses. No actual network/authentication credentials or database.

```text
PASS login scoped CSS declarations, checkbox default/association/label, and unchanged other style rules
PASS login.html: full parsed HTML equivalence after undoing approved change; byte-exact forward/reverse diff, hashes and line endings
PASS ancestor MENU label, unchanged navigation handler and BACK control
PASS FTAncestor.html: full parsed HTML equivalence after undoing approved change; byte-exact forward/reverse diff, hashes and line endings
PASS reviewed shared stylesheet has no KMLI selector; ancestor dependency uses IDs/classes (not old menu label); destination file present
PASS login original/final behavior parity: remember=false, Back/reset=false, destination=home.html; validation, password toggle, login/verify requests, token and redirect
PASS login original/final behavior parity: remember=true, Back/reset=false, destination=Weights.html; validation, password toggle, login/verify requests, token and redirect
PASS login original/final behavior parity: remember=false, Back/reset=true, destination=home.html; validation, password toggle, login/verify requests, token and redirect
PASS original/final ancestor menu actual onclick executes same FamilyTree2.html navigation
```

## Scope and limitations
Browser wrapper /usr/bin/chromium --version failed because /usr/lib/chromium/chromium is missing. Playwright chromium.launch also failed because its headless shell is not installed. No rendered appearance, native interaction, live navigation or real backend/auth verification claimed. Step D covers the visual and navigation acceptance; live accepted tests preserved. No new unresolved issue in changed source, zero unexplained source differences. Physical iPhone testing, Person and R2 cleanup, Resend investigation and previously deferred security findings remain deferred. Track service corrections (including HelioHost and Render $7) explicitly deferred.

## Exact delivery integrity
Operational sources have the final SHA-256 values in their verification reports and installation manifest. All package members except the checksum manifest itself are checked by change/SHA256SUMS.txt. ZIP creation is followed by extraction into a separate scratch directory, member inventory and checksum checks, and repeat execution of these same tests against the extracted operational files. These extraction tests establish exact package identity and are not additional user acceptance tests.
