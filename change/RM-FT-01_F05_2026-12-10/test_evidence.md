# Executed tests

Node v22.16.0; VM with simulated DOM, no network. Full script evaluated, exact button and cancel handler assignments executed. Syntax check passed. Real browser deletion and R2 persistence not tested.

```text
TAP version 13
# Subtest: empty list: actual button reports no pictures and opens no modal
ok 1 - empty list: actual button reports no pictures and opens no modal
  ---
  duration_ms: 10.726765
  type: 'test'
  ...
# Subtest: profile only: actual button populates and opens modal
ok 2 - profile only: actual button populates and opens modal
  ---
  duration_ms: 5.122193
  type: 'test'
  ...
# Subtest: life only: actual button populates and opens modal
ok 3 - life only: actual button populates and opens modal
  ---
  duration_ms: 3.505272
  type: 'test'
  ...
# Subtest: partial: actual button populates and opens modal
ok 4 - partial: actual button populates and opens modal
  ---
  duration_ms: 1.362367
  type: 'test'
  ...
# Subtest: full: actual button populates and opens modal
ok 5 - full: actual button populates and opens modal
  ---
  duration_ms: 2.711294
  type: 'test'
  ...
# Subtest: unsafe URL and caption handled by existing sanitizers
ok 6 - unsafe URL and caption handled by existing sanitizers
  ---
  duration_ms: 2.402638
  type: 'test'
  ...
1..6
# tests 6
# suites 0
# pass 6
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 132.590384
```

All six referenced modal/button/status IDs found in installed F01–F03 package HTML.
