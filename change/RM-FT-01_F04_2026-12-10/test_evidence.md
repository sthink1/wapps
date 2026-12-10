# Executed offline tests

Node v22.16.0; syntax check passed. Actual handler assignments extracted and executed with full candidate source and simulated DOM. No network requests. No real browser, DB or R2 tests performed.

```text
TAP version 13
# Subtest: profile=false, life=0: actual ADD PICTURE handler
ok 1 - profile=false, life=0: actual ADD PICTURE handler
  ---
  duration_ms: 7.946719
  type: 'test'
  ...
# Subtest: profile=false, life=1: actual ADD PICTURE handler
ok 2 - profile=false, life=1: actual ADD PICTURE handler
  ---
  duration_ms: 2.045569
  type: 'test'
  ...
# Subtest: profile=false, life=2: actual ADD PICTURE handler
ok 3 - profile=false, life=2: actual ADD PICTURE handler
  ---
  duration_ms: 1.762702
  type: 'test'
  ...
# Subtest: profile=false, life=3: actual ADD PICTURE handler
ok 4 - profile=false, life=3: actual ADD PICTURE handler
  ---
  duration_ms: 1.798185
  type: 'test'
  ...
# Subtest: profile=false, life=4: actual ADD PICTURE handler
ok 5 - profile=false, life=4: actual ADD PICTURE handler
  ---
  duration_ms: 1.462298
  type: 'test'
  ...
# Subtest: profile=true, life=0: actual ADD PICTURE handler
ok 6 - profile=true, life=0: actual ADD PICTURE handler
  ---
  duration_ms: 0.935342
  type: 'test'
  ...
# Subtest: profile=true, life=1: actual ADD PICTURE handler
ok 7 - profile=true, life=1: actual ADD PICTURE handler
  ---
  duration_ms: 0.931527
  type: 'test'
  ...
# Subtest: profile=true, life=2: actual ADD PICTURE handler
ok 8 - profile=true, life=2: actual ADD PICTURE handler
  ---
  duration_ms: 0.947781
  type: 'test'
  ...
# Subtest: profile=true, life=3: actual ADD PICTURE handler
ok 9 - profile=true, life=3: actual ADD PICTURE handler
  ---
  duration_ms: 2.412914
  type: 'test'
  ...
# Subtest: profile=true, life=4: actual ADD PICTURE handler
ok 10 - profile=true, life=4: actual ADD PICTURE handler
  ---
  duration_ms: 1.054502
  type: 'test'
  ...
# Subtest: empty list: actual button reports no pictures and opens no modal
ok 11 - empty list: actual button reports no pictures and opens no modal
  ---
  duration_ms: 6.612395
  type: 'test'
  ...
# Subtest: profile only: actual button populates and opens modal
ok 12 - profile only: actual button populates and opens modal
  ---
  duration_ms: 2.7023
  type: 'test'
  ...
# Subtest: life only: actual button populates and opens modal
ok 13 - life only: actual button populates and opens modal
  ---
  duration_ms: 2.22514
  type: 'test'
  ...
# Subtest: partial: actual button populates and opens modal
ok 14 - partial: actual button populates and opens modal
  ---
  duration_ms: 1.973349
  type: 'test'
  ...
# Subtest: full: actual button populates and opens modal
ok 15 - full: actual button populates and opens modal
  ---
  duration_ms: 2.124618
  type: 'test'
  ...
# Subtest: unsafe URL and caption handled by existing sanitizers
ok 16 - unsafe URL and caption handled by existing sanitizers
  ---
  duration_ms: 1.92726
  type: 'test'
  ...
1..16
# tests 16
# suites 0
# pass 16
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 139.827743

```
