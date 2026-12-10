# RM-FT-01 F01/F02/F03 — final executed test evidence, December 10, 2026

Baseline: authoritative exact current Drive originals from the F01/F02 review, all verified against prior manifest and installed Complete Picture Standardization source ZIP. Historical regression originals reconstructed in scratch and verified against SHA-256 in Complete ZIP. F01/F02 backend and new-person JS unchanged relative to pending metadata candidate. No authoritative source writes, real WA server, secrets, MySQL, R2, hosted or production operations. All changes and testing in disposable workspace.

- Four JS syntax checks: PASS (Node v22.16.0).
- Both HTML structural checks: PASS (unique IDs, common host and metadata targets, helper before page controller, bumped script versions).
- All six forward/reverse diff byte reconstruction checks: PASS.
- Metadata/picture management: 66/66 PASS (includes prior 59 adapted and seven metadata checks; not 66 newly invented tests).
- Targeted original R16 upload-error suite: 11/11 PASS.
- New common interaction event/timer suite: 18/18 PASS.
- Isolated headless Chromium UI fixture: 7/7 PASS, browser version 144.0.7559.96, offline context with synthetic test image, actual helper, extracted actual menu controller and candidate CSS. Real Chromium-generated mouse, keyboard and emulated touch events, not full WA or Safari.

Limitations: mocks do not prove actual Express/Multer, DB, storage or auth behavior, browser layout on all devices or atomic R2 behavior. Chromium is not iPhone Safari. No physical Android/iPhone testing or real WA browser run performed for this candidate. Preserve D01–D06-A owner-accepted evidence; actual metadata and cross-platform testing pending. No new package dependencies. Device test deployment if required separately authorized.

## Metadata suite output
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
PASS New-person entry mounts common metadata fields and uploads age zero, date and caption
PASS Shared metadata retry retains entered fields exactly when replacement confirmed
PASS Profile mode stores all optional metadata and unified GET returns it, including age zero
PASS Confirmed profile replacement updates the same row with new metadata and explicit blanks clear old values
PASS Invalid metadata rejected before database transaction or storage writes in all upload modes
PASS Profile and life use identical text-only metadata display and failed GET clears old profile metadata
PASS Make Profile preserves all three metadata fields on both original image records

66/66 PASS; 0 FAIL; Node v22.16.0
```

## Interaction suite output
```text
TAP version 13
# Subtest: desktop right-click prevents native menu and opens one WA menu
ok 1 - desktop right-click prevents native menu and opens one WA menu
  ---
  duration_ms: 3.050954
  type: 'test'
  ...
# Subtest: desktop left click opens same menu and does not bubble to outside closer
ok 2 - desktop left click opens same menu and does not bubble to outside closer
  ---
  duration_ms: 0.946154
  type: 'test'
  ...
# Subtest: short tap opens once on click, not on pointerdown or timer
ok 3 - short tap opens once on click, not on pointerdown or timer
  ---
  duration_ms: 1.423601
  type: 'test'
  ...
# Subtest: touch hold opens at 550ms independently of native contextmenu
ok 4 - touch hold opens at 550ms independently of native contextmenu
  ---
  duration_ms: 0.628736
  type: 'test'
  ...
# Subtest: long hold followed by native contextmenu and delayed click does not reopen
ok 5 - long hold followed by native contextmenu and delayed click does not reopen
  ---
  duration_ms: 0.872199
  type: 'test'
  ...
# Subtest: native Android contextmenu before timer cancels timer and suppresses click
ok 6 - native Android contextmenu before timer cancels timer and suppresses click
  ---
  duration_ms: 1.581917
  type: 'test'
  ...
# Subtest: new touch or mouse gesture clears suppression and opens again
ok 7 - new touch or mouse gesture clears suppression and opens again
  ---
  duration_ms: 0.765543
  type: 'test'
  ...
# Subtest: finger jitter within 10px preserves hold
ok 8 - finger jitter within 10px preserves hold
  ---
  duration_ms: 0.645835
  type: 'test'
  ...
# Subtest: scroll-like movement cancels hold and suppresses subsequent click
ok 9 - scroll-like movement cancels hold and suppresses subsequent click
  ---
  duration_ms: 0.905246
  type: 'test'
  ...
# Subtest: pointer cancellation cancels hold without blocking pan/pinch
ok 10 - pointer cancellation cancels hold without blocking pan/pinch
  ---
  duration_ms: 0.875036
  type: 'test'
  ...
# Subtest: second non-primary pointer cancels pending hold
ok 11 - second non-primary pointer cancels pending hold
  ---
  duration_ms: 0.803587
  type: 'test'
  ...
# Subtest: leaving picture cancels pending hold
ok 12 - leaving picture cancels pending hold
  ---
  duration_ms: 0.596734
  type: 'test'
  ...
# Subtest: pen hold opens same menu
ok 13 - pen hold opens same menu
  ---
  duration_ms: 0.542753
  type: 'test'
  ...
# Subtest: keyboard Enter, Space and context-menu keys open at picture center; repeat ignored
ok 14 - keyboard Enter, Space and context-menu keys open at picture center; repeat ignored
  ---
  duration_ms: 0.740669
  type: 'test'
  ...
# Subtest: accessible focus, label and popup semantics applied only while bound
ok 15 - accessible focus, label and popup semantics applied only while bound
  ---
  duration_ms: 0.706718
  type: 'test'
  ...
# Subtest: unbind cancels pending hold; rebinding does not duplicate handlers
ok 16 - unbind cancels pending hold; rebinding does not duplicate handlers
  ---
  duration_ms: 0.663366
  type: 'test'
  ...
# Subtest: detached image cannot open a delayed menu
ok 17 - detached image cannot open a delayed menu
  ---
  duration_ms: 0.601939
  type: 'test'
  ...
# Subtest: actual controller opens menu using captured image and clamps within narrow viewport
ok 18 - actual controller opens menu using captured image and clamps within narrow viewport
  ---
  duration_ms: 1.120695
  type: 'test'
  ...
1..18
# tests 18
# suites 0
# pass 18
# fail 0
# cancelled 0
# skipped 0
# todo 0
# duration_ms 83.817817
```

## Chromium fixture output
The first fixture run passed. During final rerun, the keyboard check failed after the preceding touch-scroll test; focus-induced scrolling can dismiss the menu. Added preventScroll to menu/focus-return calls and allowed the preceding scroll to settle before the keyboard test. Final run below. No claim of physical iPhone verification.
```text
PASS Chromium real mouse right-click
PASS Chromium real mouse click
PASS Chromium real touch tap
PASS Chromium real touch hold and release: one menu
PASS Chromium real touch movement cancels hold
PASS Chromium keyboard opens and focuses options
PASS Chromium actual menu bounds near viewport edge
7/7 PASS; Chromium 144.0.7559.96 (isolated fixture, not iPhone Safari)
```

## R16 suite output
```text
TAP version 13
# Subtest: limits remain 10 MiB, memory storage remains enabled
ok 1 - limits remain 10 MiB, memory storage remains enabled
  ---
  duration_ms: 0.885311
  type: 'test'
  ...
# Subtest: approved image MIME image/jpeg passes filter
ok 2 - approved image MIME image/jpeg passes filter
  ---
  duration_ms: 0.182354
  type: 'test'
  ...
# Subtest: approved image MIME image/png passes filter
ok 3 - approved image MIME image/png passes filter
  ---
  duration_ms: 0.087882
  type: 'test'
  ...
# Subtest: approved image MIME image/webp passes filter
ok 4 - approved image MIME image/webp passes filter
  ---
  duration_ms: 0.076772
  type: 'test'
  ...
# Subtest: rejected format retains exact HTTP 400 validation message
ok 5 - rejected format retains exact HTTP 400 validation message
  ---
  duration_ms: 0.326733
  type: 'test'
  ...
# Subtest: Multer file-size exception retains HTTP 400 and original message
ok 6 - Multer file-size exception retains HTTP 400 and original message
  ---
  duration_ms: 0.260207
  type: 'test'
  ...
# Subtest: other Multer upload error retains HTTP 400
ok 7 - other Multer upload error retains HTTP 400
  ---
  duration_ms: 0.182469
  type: 'test'
  ...
# Subtest: forged unexpected message containing Only JPG is forwarded unchanged
ok 8 - forged unexpected message containing Only JPG is forwarded unchanged
  ---
  duration_ms: 0.120003
  type: 'test'
  ...
# Subtest: unexpected exception with identical expected text is not accepted as validation
ok 9 - unexpected exception with identical expected text is not accepted as validation
  ---
  duration_ms: 0.287482
  type: 'test'
  ...
# Subtest: unexpected null errors are forwarded rather than dereferenced
ok 10 - unexpected null errors are forwarded rather than dereferenced
  ---
  duration_ms: 0.37976
  type: 'test'
  ...
# Subtest: generic unexpected exception is forwarded unchanged
ok 11 - generic unexpected exception is forwarded unchanged
  ---
  duration_ms: 0.15069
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
# duration_ms 69.690712
```
