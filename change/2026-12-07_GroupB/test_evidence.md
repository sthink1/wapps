# Group B targeted offline verification

Runtime: v22.16.0 (container; not deployed Node 24.22.1). Tests use isolated VM environments and stub pools; no real DB, HTTP or credentials. Production dump inspected read-only, 74 CREATE TABLE definitions; no schema/data change. Prior accepted tests remain intact except the deliberately superseded production-as-test acceptance expectations. No broader regression run.

```text
$ node -e [baseline VM probe]
Exit: 0
Baseline accepted production identity in local (isolated VM; no connection).
Baseline accepted production identity in staging (isolated VM; no connection).

```

```text
$ node --check services/stage6Environment.js
Exit: 0

```

```text
$ node --check tests/p01.migration-environment.offline.test.js
Exit: 0

```

```text
$ node --check tests/r20.environment-compatibility.offline.test.js
Exit: 0

```

```text
$ node --check tests/r20.db-connection.offline.test.js
Exit: 0

```

```text
$ node --test tests/p01.migration-environment.offline.test.js
Exit: 0
TAP version 13
# Subtest: wapps_test: approved staging identity and secure cookie
ok 1 - wapps_test: approved staging identity and secure cookie
  ---
  duration_ms: 5.710853
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong user
ok 2 - wapps_test: reject wrong user
  ---
  duration_ms: 2.703975
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong host
ok 3 - wapps_test: reject wrong host
  ---
  duration_ms: 1.820696
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong port
ok 4 - wapps_test: reject wrong port
  ---
  duration_ms: 1.821288
  type: 'test'
  ...
# Subtest: wapps_test: reject missing TLS
ok 5 - wapps_test: reject missing TLS
  ---
  duration_ms: 3.526489
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong pool
ok 6 - wapps_test: reject wrong pool
  ---
  duration_ms: 1.809265
  type: 'test'
  ...
# Subtest: wapps_test: reject missing pool
ok 7 - wapps_test: reject missing pool
  ---
  duration_ms: 1.805388
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong Node mode
ok 8 - wapps_test: reject wrong Node mode
  ---
  duration_ms: 1.696975
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong allowed origin
ok 9 - wapps_test: reject wrong allowed origin
  ---
  duration_ms: 1.839301
  type: 'test'
  ...
# Subtest: wapps_test: reject wrong base URL
ok 10 - wapps_test: reject wrong base URL
  ---
  duration_ms: 2.200415
  type: 'test'
  ...
# Subtest: wapps_test_v2: approved staging identity and secure cookie
ok 11 - wapps_test_v2: approved staging identity and secure cookie
  ---
  duration_ms: 1.8333
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong user
ok 12 - wapps_test_v2: reject wrong user
  ---
  duration_ms: 1.417034
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong host
ok 13 - wapps_test_v2: reject wrong host
  ---
  duration_ms: 1.510217
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong port
ok 14 - wapps_test_v2: reject wrong port
  ---
  duration_ms: 1.590376
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject missing TLS
ok 15 - wapps_test_v2: reject missing TLS
  ---
  duration_ms: 1.510106
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong pool
ok 16 - wapps_test_v2: reject wrong pool
  ---
  duration_ms: 1.510518
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject missing pool
ok 17 - wapps_test_v2: reject missing pool
  ---
  duration_ms: 1.450456
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong Node mode
ok 18 - wapps_test_v2: reject wrong Node mode
  ---
  duration_ms: 1.368964
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong allowed origin
ok 19 - wapps_test_v2: reject wrong allowed origin
  ---
  duration_ms: 1.641873
  type: 'test'
  ...
# Subtest: wapps_test_v2: reject wrong base URL
ok 20 - wapps_test_v2: reject wrong base URL
  ---
  duration_ms: 1.636773
  type: 'test'
  ...
# Subtest: staging rejects wapps_production_v2
ok 21 - staging rejects wapps_production_v2
  ---
  duration_ms: 1.369735
  type: 'test'
  ...
# Subtest: staging rejects wapps_production
ok 22 - staging rejects wapps_production
  ---
  duration_ms: 2.748918
  type: 'test'
  ...
# Subtest: staging rejects wapps_h109_test
ok 23 - staging rejects wapps_h109_test
  ---
  duration_ms: 1.427743
  type: 'test'
  ...
# Subtest: staging rejects wapps_R20_production
ok 24 - staging rejects wapps_R20_production
  ---
  duration_ms: 1.229875
  type: 'test'
  ...
# Subtest: staging rejects wapps_unapproved
ok 25 - staging rejects wapps_unapproved
  ---
  duration_ms: 1.370607
  type: 'test'
  ...
# Subtest: wapps_test: approved local identity and localhost cookie
ok 26 - wapps_test: approved local identity and localhost cookie
  ---
  duration_ms: 1.922937
  type: 'test'
  ...
# Subtest: wapps_test: local retains existing non-hosted pool policy
ok 27 - wapps_test: local retains existing non-hosted pool policy
  ---
  duration_ms: 1.662101
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong user
ok 28 - wapps_test: local rejects wrong user
  ---
  duration_ms: 1.439356
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong host
ok 29 - wapps_test: local rejects wrong host
  ---
  duration_ms: 1.229634
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong port
ok 30 - wapps_test: local rejects wrong port
  ---
  duration_ms: 1.298833
  type: 'test'
  ...
# Subtest: wapps_test: local rejects missing TLS
ok 31 - wapps_test: local rejects missing TLS
  ---
  duration_ms: 1.346491
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong Node mode
ok 32 - wapps_test: local rejects wrong Node mode
  ---
  duration_ms: 1.472387
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong public origin
ok 33 - wapps_test: local rejects wrong public origin
  ---
  duration_ms: 1.378372
  type: 'test'
  ...
# Subtest: wapps_test: local rejects wrong allowed origin
ok 34 - wapps_test: local rejects wrong allowed origin
  ---
  duration_ms: 1.349558
  type: 'test'
  ...
# Subtest: wapps_test_v2: approved local identity and localhost cookie
ok 35 - wapps_test_v2: approved local identity and localhost cookie
  ---
  duration_ms: 1.482004
  type: 'test'
  ...
# Subtest: wapps_test_v2: local retains existing non-hosted pool policy
ok 36 - wapps_test_v2: local retains existing non-hosted pool policy
  ---
  duration_ms: 1.432091
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong user
ok 37 - wapps_test_v2: local rejects wrong user
  ---
  duration_ms: 1.476104
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong host
ok 38 - wapps_test_v2: local rejects wrong host
  ---
  duration_ms: 3.644669
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong port
ok 39 - wapps_test_v2: local rejects wrong port
  ---
  duration_ms: 1.846865
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects missing TLS
ok 40 - wapps_test_v2: local rejects missing TLS
  ---
  duration_ms: 1.67841
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong Node mode
ok 41 - wapps_test_v2: local rejects wrong Node mode
  ---
  duration_ms: 1.846594
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong public origin
ok 42 - wapps_test_v2: local rejects wrong public origin
  ---
  duration_ms: 1.667832
  type: 'test'
  ...
# Subtest: wapps_test_v2: local rejects wrong allowed origin
ok 43 - wapps_test_v2: local rejects wrong allowed origin
  ---
  duration_ms: 1.707335
  type: 'test'
  ...
# Subtest: local rejects wapps_production_v2
ok 44 - local rejects wapps_production_v2
  ---
  duration_ms: 2.002606
  type: 'test'
  ...
# Subtest: local rejects wapps_production
ok 45 - local rejects wapps_production
  ---
  duration_ms: 2.820672
  type: 'test'
  ...
# Subtest: local rejects wapps_h109_test
ok 46 - local rejects wapps_h109_test
  ---
  duration_ms: 1.726752
  type: 'test'
  ...
# Subtest: local rejects wapps_R20_production
ok 47 - local rejects wapps_R20_production
  ---
  duration_ms: 1.42587
  type: 'test'
  ...
# Subtest: local rejects wapps_unapproved
ok 48 - local rejects wapps_unapproved
  ---
  duration_ms: 2.017354
  type: 'test'
  ...
# Subtest: local: production identity remains rejected even with copied release settings
ok 49 - local: production identity remains rejected even with copied release settings
  ---
  duration_ms: 1.464622
  type: 'test'
  ...
# Subtest: staging: production identity remains rejected even with copied release settings
ok 50 - staging: production identity remains rejected even with copied release settings
  ---
  duration_ms: 1.654035
  type: 'test'
  ...
# Subtest: production accepts approved production_v2
ok 51 - production accepts approved production_v2
  ---
  duration_ms: 1.632445
  type: 'test'
  ...
# Subtest: production requires existing release gate
ok 52 - production requires existing release gate
  ---
  duration_ms: 1.651561
  type: 'test'
  ...
# Subtest: production rejects test_v2 DB_NAME
ok 53 - production rejects test_v2 DB_NAME
  ---
  duration_ms: 1.620092
  type: 'test'
  ...
# Subtest: production rejects test_v2 DB_USER
ok 54 - production rejects test_v2 DB_USER
  ---
  duration_ms: 1.901697
  type: 'test'
  ...
1..54
# tests 54
# suites 0
# pass 54
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 234.607127

```

```text
$ node tests/r20.environment-compatibility.offline.test.js
Exit: 0
PASS 33 isolated environment assertions; no database, HTTP, filesystem mutation or credential access

```

```text
$ node tests/r20.db-connection.offline.test.js
Exit: 0
PASS 14 isolated DB connection assertions; mocked mysql pool; zero network or database operations

```

All four final files reconstructed byte-for-byte by applying their unified diffs to the exact originals.
