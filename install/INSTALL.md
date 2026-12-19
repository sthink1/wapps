# INSTALL — RM-BU-02 Budget record-creation confetti

December 19, 2026 | Approved Step A | Step B candidate | active branch reviseMore @ 4da7fbb

Install only in C:\AppProjectwDB\WonderfulAppsRender; subsequently synchronize only My Drive/WonderfulAppsRender. Do not install into production/main. The previous accepted budget confirmation/message layout is preserved. The confetti spray uses existing shared js/confetti.js and pinned canvas-confetti 1.9.3. No DB, dependency package, backend, service worker or shared helper replacement.

## Installation manifest

All seven operational files are REPLACE.

| WA-relative destination | Classification | Exact final SHA-256 |
|---|---|---|
| `httpdocs/BcardForm.html` | REPLACE | `407dbd766d90ce0ea5ebf6680ea3bf7f0cf844fe38bb9f95ca829e9f156ed9c4` |
| `httpdocs/BestimateAllowanceForm.html` | REPLACE | `774a4d77da0ba3a8b7beecb1824f9789250c6501cfe838cf0ed472d7ec2b0eba` |
| `httpdocs/BinForm.html` | REPLACE | `a97e90e6a9b0a46192b94e6b94b32877909ac78f8ed99dbe704b656134d26f34` |
| `httpdocs/BleaseRentForm.html` | REPLACE | `93a688f19501829b399a93826793c0871a1b35aad4a511a305e6cb316f6f4739` |
| `httpdocs/BloanForm.html` | REPLACE | `390119631c7bbc56b3ae0ebbdda4e2f1ccddffe54871e2b7b8af10d1d8d922fa` |
| `httpdocs/BoutForm.html` | REPLACE | `80701dbe6d60d0c2bd48052e68e4e615ae5a9e11b9cf5a366907ae11ec977ac3` |
| `httpdocs/BsubscriptionForm.html` | REPLACE | `39a9fc9542210a78b7f11a8b89e06d94636f6eddd304690c0442e67a405ef0e2` |

Baseline: exact authoritative Drive originals, fresh metadata matched to prior accepted package, GitHub 4da7fbb. Original checksums in change/source_manifest.json and per-file verification. Prerequisite existing httpdocs/js/confetti.js (SHA-256 005e0e4fd766dcfde549949a358fb800becab63bb6a43e1c9675010942602541). Ensure no unexpected intervening changes. Keep backups outside both worktrees and especially outside publicly served httpdocs; do not track, sync or deploy _COPY files.

## Owner-controlled installation

1. Extract ZIP to a temporary folder outside both WA worktrees. Review this manifest, diffs and per-file verification.
2. Check current branch and short HEAD in WonderfulAppsRender, expecting reviseMore / 4da7fbb, clean tracked tree. Confirm original hashes with Get-FileHash -Algorithm SHA256 against source_manifest.json. Stop on any mismatch.
3. Preserve pre-change copies outside the project, then copy only the seven httpdocs HTML files to corresponding local destinations. Do not overwrite js/confetti.js. Copy/synchronize installed files to active Drive authority; do not modify production.
4. From the development repository root in PowerShell, verify exact operational checksums:

    Get-FileHash -Algorithm SHA256 'httpdocs/BcardForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BestimateAllowanceForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BinForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BleaseRentForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BloanForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BoutForm.html'
    Get-FileHash -Algorithm SHA256 'httpdocs/BsubscriptionForm.html'

Compare the seven results to manifest. Package evidence in change/ and install/ may be retained per established project practice; do not deploy in httpdocs. SHA256SUMS.txt checks all archive members except itself.

## Step D proposed local acceptance (test DB only)

Use normal local Incognito browser with DevTools Console and Network, test user, confirmed wapps_test_v2. No staging/production actions. Use recognizable synthetic records; do not mutate unrelated existing data. Use a fresh local page load and allow scripts to load.
- On each of seven pages, add one new valid synthetic record: one POST succeeds; spray from lower left begins only after response; around 1.5 seconds (or after longer refresh), existing type-specific message is scrolled into view at its existing position, table contains the new record. No unintended errors, layout or request changes.
- On one representative recurrence page (In/Out) and Credit Card, edit that synthetic record and delete it after testing: correct updated/deleted message and table behavior, no confetti, no additional mutation. Other pages may be cleaned up by normal deletion of only created test records, no confetti expected.
- Check one representative invalid required-field attempt (no POST, no confetti) and one unavailable-confetti fixture, e.g. DevTools block only canvas-confetti script then reload, save a test record; normal message and table still work. Console network-block error expected for intentionally blocked library, not a save handler error. Restore network settings afterwards. No deliberate live backend failure needed.
- Check no unwanted page layout shifts, mobile-sized viewport if practical, normal initial loading. If unexpected behavior, stop and report exact page and evidence. Sequential tests; note if rapid interactions produce stale message/scroll.
- Remove only identifiable test records as agreed. Never repeat unrelated accepted tests.

## Rollback

If test fails, restore seven protected exact originals to local development destinations, verify original hashes, re-synchronize only active Drive; reload browser. This does not reverse already-successful database creations; remove only the identified synthetic records through the normal test application workflow if authorized. No force reset, Git history rewrite, main merge or deployment. Commit/synchronize only after successful acceptance and owner authorization. Merge and production deployment remain separate decisions; branch retirement only after verified integration and release.

## Verification status

Seven full unified diffs, separate verification reports, structural/functional replay scripts and checksum evidence in change/. Independent isolated checks passed; browser renderer unavailable; actual local visual/scroll acceptance required. See test_evidence.md for exact test outcomes, limitations and unresolved observations.
