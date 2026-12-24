# services/etfCredentials.js — original-to-exact-candidate verification

Baseline: authoritative WonderfulAppsRender Drive snapshot, reconciled to Git fc3b2ce (normalized line endings; settings exception noted).
Original SHA-256: `030201426a02bd6a0c86f784eb580c9e6024878478a26d7199478095c4f21d9d`
Candidate SHA-256: `ef785e0ed5a6ad5e9cdbad801cc305efb3a4336775a8c9e80a6e9039044f1217`

## All changed hunks and authorization
- @@ -154,11 +154,11 @@: C05: read active flag and include only inactive providers with this user’s saved credential.
- @@ -169,7 +169,7 @@: C05: inactive state does not decrypt or count as verified.
- @@ -179,7 +179,7 @@: C05: additive active metadata and required rule excludes inactive rows.
- @@ -188,7 +188,7 @@: C05: readiness excludes inactive rows.
- @@ -252,11 +252,12 @@: C05: authenticated-user removal allowed for inactive/unsupported existing row; other operations require active supported adapter.

Complete unified diff accompanies this report. Forward and reverse patch reconstruction matched exact bytes (or original and final identical). No unexplained source differences identified in this review.

## Structural and functional examination
Node syntax parsed; route registration inventory identical (0). Named functions preserved: 19; added []; removed []. Changed anonymous handlers are traced by hunk, not inferred from enumeration.

phase: AES, dynamic provider rule, isolation, invalid replacement, rejection race and inactive removal; actual MariaDB and real provider status checks pending.
All unrelated code outside the reviewed hunks is byte-identical. Previously accepted tests remain accepted, except the targeted affected regression cases listed in install/INSTALL.md. Simulated tests do not establish actual DB isolation, lock behavior, real-browser rendering or provider quota behavior. No live environments modified.

