# RM-FT-01 — complete picture management: executed evidence

Date: 2026-12-10. Node `v22.16.0` in isolated container, not WA local `24.22.1`. No network, MySQL, R2, credentials, real browser, live image optimization, Express server startup, or external notification. Tests use actual complete candidate JS and route code plus actual unchanged ftPrivacy middleware evaluated in Node VM; mock DB queries, storage, Multer/auth and DOM/fetch. Assertions verify behavior under stated mock fixtures, not real database or provider behavior.

- 59/59 new offline checks PASS, no failures.
- Targeted existing `stage6.r16.familytree-upload-error.offline.test.js`: 11/11 PASS on original and 11/11 PASS on candidate; no failures.
- Original and candidate all explicit 4xx status assignment sites followed by `markExpectedClientError`: original 74, candidate 73 (count change due to consolidation). This is a source check, not a claim of full R16-56 suite execution.
- Three complete source files pass `node --check`.
- Each original LF-normalized Git blob matches accepted pinned commit. Exact byte-level unified diff reconstructed each candidate successfully; source outside identified blocks byte-identical. CRLF preserved.

## New test output

```text
PASS Original frontend sends old POST with no URL tree code; actual privacy middleware denies before multipart
PASS New browser handler sends shared POST, matching encoded tree code, picture field and explicit profile mode
PASS Existing browser handler continues default shared POST and image metadata
PASS New browser cancels conflict without second request
PASS New browser confirms once and retries only with explicit replacement flag
PASS New browser displays 403 and does not retry
PASS New browser with no selected file sends no request
PASS New profile through actual privacy and route logic: one insert, one image, one audit record, 201
PASS Default first picture retains metadata and response fields
PASS Default add with existing profile uses first free life slot and preserves metadata
PASS Default add at five-picture limit returns 400 before writing
PASS Profile conflict with existing row returns 409 and no mutation
PASS Explicit profile replacement at capacity updates same row, preserves metadata and no new slot
PASS Legacy profile storage key cleanup retained for confirmed replacement (mock only)
PASS Profile mode refuses existing storage-only key without offering confirmation
PASS Default add refuses occupied storage key instead of overwriting (new protective check)
PASS Default add refuses occupied free life slot key
PASS Default add cannot use replaceProfile to override occupied key
PASS Query/body tree mismatch rejected before transaction or storage
PASS Canonical case and whitespace equivalence is accepted consistently
PASS Repeated URL tree field rejected even if outer privacy could accept it
PASS Missing query denied by actual privacy middleware before parser
PASS Nonmember tree denied by actual privacy middleware
PASS Mismatched person/tree denied by actual privacy middleware
PASS Private locked person denied by actual privacy middleware
PASS Private person with accepted page-token lookup is allowed in mock
PASS Verified-admin permission branch retained in mock
PASS Backend independently denies nonmember if direct route tested without outer privacy
PASS Backend independently denies wrong person if direct route tested without outer privacy
PASS Invalid mode rejected before storage
PASS Missing file rejected before storage
PASS Unexpected R2 existence-check failure is generic 500, no write
PASS Orphaned profile storage key cannot be overwritten even with replacement flag
PASS Existing legacy profile row cannot authorize replacement of a different occupied canonical key
PASS Browser does not prompt or retry a nonreplaceable storage conflict
PASS Explicit life mode without a profile retains legacy life-only capability and metadata
PASS Explicit life mode cannot exceed four life pictures even when no profile exists
PASS Life mode uses the same orphan-key protection
PASS Unified GET returns profile and life in slot order, signed URL, no internal storage metadata or writes
PASS Unified GET filters profile/life and accepts case-insensitive type
PASS Unified GET returns empty images list for a person without pictures or without the requested type
PASS Unified GET rejects invalid or repeated type filter before image query or signing
PASS Unified GET rejects invalid Tree and nonmember/person mismatch without signing
PASS Unified GET private-locked denial returns no signed URLs
PASS Unified GET authorized private person retains full image data through actual privacy response filter
PASS Unified GET centrally verified administrator retains access in mock
PASS Unified GET unexpected DB or signing error remains sanitized
PASS Actual existing-person client loads profile and life pictures in one authorized GET, preserves four slots and metadata
PASS Existing-person client displays placeholder for empty collection and no-profile with life pictures
PASS Existing-person client clears prior pictures after denied, malformed or failed GET
PASS Actual DELETE handler deletes only selected image belonging to the authorized person
PASS DELETE rejects missing or foreign image IDs without modifying records or storage
PASS DELETE and promotion reject inconsistent query/body Tree codes
PASS DELETE and promotion preserve unauthorized Tree/Person and private-lock denials
PASS Actual promotion swaps existing profile and life records and storage payloads, cleans temporary keys
PASS Promotion without prior profile preserves life picture ID and frees old life slot
PASS Promotion rejects untracked occupied destination without copying or deleting storage
PASS Promotion of an existing profile is a no-op; unknown or foreign image ID denied
PASS Only the four standardized Person picture operations remain; unrelated route registrations unchanged

59/59 PASS; 0 FAIL; Node v22.16.0
```

## Targeted pre-existing regression output

```text
=== original ===
TAP version 13
# Subtest: limits remain 10 MiB, memory storage remains enabled
ok 1 - limits remain 10 MiB, memory storage remains enabled
  ---
  duration_ms: 0.796034
  type: 'test'
  ...
# Subtest: approved image MIME image/jpeg passes filter
ok 2 - approved image MIME image/jpeg passes filter
  ---
  duration_ms: 0.222787
  type: 'test'
  ...
# Subtest: approved image MIME image/png passes filter
ok 3 - approved image MIME image/png passes filter
  ---
  duration_ms: 0.102225
  type: 'test'
  ...
# Subtest: approved image MIME image/webp passes filter
ok 4 - approved image MIME image/webp passes filter
  ---
  duration_ms: 0.06589
  type: 'test'
  ...
# Subtest: rejected format retains exact HTTP 400 validation message
ok 5 - rejected format retains exact HTTP 400 validation message
  ---
  duration_ms: 0.250058
  type: 'test'
  ...
# Subtest: Multer file-size exception retains HTTP 400 and original message
ok 6 - Multer file-size exception retains HTTP 400 and original message
  ---
  duration_ms: 0.192792
  type: 'test'
  ...
# Subtest: other Multer upload error retains HTTP 400
ok 7 - other Multer upload error retains HTTP 400
  ---
  duration_ms: 0.15219
  type: 'test'
  ...
# Subtest: forged unexpected message containing Only JPG is forwarded unchanged
ok 8 - forged unexpected message containing Only JPG is forwarded unchanged
  ---
  duration_ms: 0.110207
  type: 'test'
  ...
# Subtest: unexpected exception with identical expected text is not accepted as validation
ok 9 - unexpected exception with identical expected text is not accepted as validation
  ---
  duration_ms: 0.25804
  type: 'test'
  ...
# Subtest: unexpected null errors are forwarded rather than dereferenced
ok 10 - unexpected null errors are forwarded rather than dereferenced
  ---
  duration_ms: 0.314255
  type: 'test'
  ...
# Subtest: generic unexpected exception is forwarded unchanged
ok 11 - generic unexpected exception is forwarded unchanged
  ---
  duration_ms: 0.150267
  type: 'test'
  ...
1..11
# tests 11
# suites 0
# pass 11
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 70.454686
=== candidate ===
TAP version 13
# Subtest: limits remain 10 MiB, memory storage remains enabled
ok 1 - limits remain 10 MiB, memory storage remains enabled
  ---
  duration_ms: 1.025901
  type: 'test'
  ...
# Subtest: approved image MIME image/jpeg passes filter
ok 2 - approved image MIME image/jpeg passes filter
  ---
  duration_ms: 0.153402
  type: 'test'
  ...
# Subtest: approved image MIME image/png passes filter
ok 3 - approved image MIME image/png passes filter
  ---
  duration_ms: 0.082474
  type: 'test'
  ...
# Subtest: approved image MIME image/webp passes filter
ok 4 - approved image MIME image/webp passes filter
  ---
  duration_ms: 0.075014
  type: 'test'
  ...
# Subtest: rejected format retains exact HTTP 400 validation message
ok 5 - rejected format retains exact HTTP 400 validation message
  ---
  duration_ms: 0.250008
  type: 'test'
  ...
# Subtest: Multer file-size exception retains HTTP 400 and original message
ok 6 - Multer file-size exception retains HTTP 400 and original message
  ---
  duration_ms: 0.153933
  type: 'test'
  ...
# Subtest: other Multer upload error retains HTTP 400
ok 7 - other Multer upload error retains HTTP 400
  ---
  duration_ms: 0.148815
  type: 'test'
  ...
# Subtest: forged unexpected message containing Only JPG is forwarded unchanged
ok 8 - forged unexpected message containing Only JPG is forwarded unchanged
  ---
  duration_ms: 0.111208
  type: 'test'
  ...
# Subtest: unexpected exception with identical expected text is not accepted as validation
ok 9 - unexpected exception with identical expected text is not accepted as validation
  ---
  duration_ms: 0.296969
  type: 'test'
  ...
# Subtest: unexpected null errors are forwarded rather than dereferenced
ok 10 - unexpected null errors are forwarded rather than dereferenced
  ---
  duration_ms: 0.292963
  type: 'test'
  ...
# Subtest: generic unexpected exception is forwarded unchanged
ok 11 - generic unexpected exception is forwarded unchanged
  ---
  duration_ms: 0.16528
  type: 'test'
  ...
1..11
# tests 11
# suites 0
# pass 11
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 64.24247
```

## Consumer examination and remaining gate

Scanned 16 named FT/FamilyTree JavaScript files retrieved from the active Drive JS directory. Original references occur only in FTPersonNew.js (POST profile) and FTPerson.js (GET profile/life; POST, DELETE, make-profile already on pictures). Direct HTML source examination confirms these pages load the respective JS. GitHub default-branch search for `profile-image` and `life-images` identifies route implementation, FTPerson.js and historical dependency-review documentation; that search is supplemental, not exhaustive coverage of reviseMore. Nine targeted Drive test sources were inspected for literal references and none contain the legacy endpoint names. The candidate routes and both clients contain no legacy Person picture endpoint calls; mock route registration comparison verifies only removal of four registrations plus new GET, unrelated registrations unchanged. A full local repository consumer scan and supported older-client check are still required before installation; no exhaustive claim is made.

## Reproduction (offline only)

Run the included `test_picture_mock.cjs` with six paths: exact original familyTree.js, exact original FTPersonNew.js, candidate familyTree.js, candidate FTPersonNew.js, candidate FTPerson.js, unchanged ftPrivacy.js. Keep the original copies outside the project. The targeted R16 upload test was run with source and existing test copied into detached directories, no application startup. Historical accepted evidence stays accepted; no broad Stage 6 retesting.

## Acceptance still pending

Real browser, actual Node 24.22.1, actual DB/R2, auth/session and image handling remain to be validated during controlled Step D. No actual production or test environment was modified.
