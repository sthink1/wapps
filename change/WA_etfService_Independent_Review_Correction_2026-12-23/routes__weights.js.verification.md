# routes/weights.js — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `d7c58d6d549f236340b3e68ba868af4982f761d5f5cc23d356ee8eaef33f9d49`
Candidate SHA-256: `e9e261eed8b60bedefb3f5efd6b7443c91de51f35abb3ab5681671582ad64582`

## All changed hunks and authorization
- @@ -175,8 +175,8 @@: C02: share transaction for Weight ID and defer success until commit.
- @@ -193,7 +193,7 @@: C02: share transaction for new activity ID.
- @@ -210,8 +210,9 @@: C02: return payload, emit HTTP 201 after commit.
- @@ -401,13 +402,13 @@: C02: full-update transaction returns outcome / 404 after transaction completes.
- @@ -419,7 +420,7 @@: C02: duplicate date 400 returned through outcome.
- @@ -460,7 +461,7 @@: C02: new activity allocation uses existing transaction.
- @@ -491,11 +492,12 @@: C02: no changes / successful update outcome emitted only after commit.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Node syntax parsed; route registration inventory identical (8). Named functions preserved: 0; added []; removed []. Changed anonymous handlers are traced by hunk, not inferred from enumeration.

sequence: actual create and full update handlers; synthetic successful commit and failed commit. Local real DB update/validation/rollback pending.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

