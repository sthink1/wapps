# install/INSTALL.md — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `c1659ad4fa07847cce3238e33c1b319c29c1aaaa8e0a04de40cbfb98167c7310`
Candidate SHA-256: `8aab7b466b234e70eea10f203074266ea407c19f1455219fd4c885fef5b06dfc`

## All changed hunks and authorization
- @@ -1,3 +1,46 @@: C08: prepend authoritative current instructions, manifest, regression/rollback and privacy gates; old text retained as historical.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Documentation-only: reviewed changed content, not a runtime structural test.

Documentation or editor settings only; no application runtime changes.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

