# Standard #1 verification — `httpdocs/FTPersonList.html`

**Finding:** RM-FT-03  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1zqU1CRIeZ2J9pweq-O8b15tDRaFdUCcA/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `fc54c9441159a8a929c91cf8d538453b54ee129c8423f3bcf1a4e29e18471be3`  
**Final SHA-256:** `40d365c261a20181be3d57abe4cd2d573e563c3fae7423ab24bb887adaa4884d`  
**Original/final bytes:** 6605 / 6604.  
**Complete diff:** `httpdocs__FTPersonList.html.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Update only two script query versions; no layout, element, label or stylesheet changes.

## Complete original-to-final difference accounting

2 original lines removed/replaced; 2 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 234–235 | 234–235 | 2 / 2 | Script dependency/cache-version pairing only. Load the existing shared privacy helper before the related page script where absent, or update the already-present script reference. Preserve all other markup, CSS, controls, IDs and visible text. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

Non-script parsed DOM signature (elements, nesting, attributes/classes, nonblank text): identical. 57 non-script elements, 9 ID occurrences, 1 style blocks retained; no changes to CSS, forms, controls or visible text.

**Original scripts:** `js/FTPrivacy.js?v=20261012-p2`, `js/FTPersonList.js?v=20261004-fullname-search`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

**Final scripts:** `js/FTPrivacy.js?v=20261211-related1`, `js/FTPersonList.js?v=20261211-related1`, `js/waPlatform.js`, `js/usageTracking.js?v=20261108-ft1`.

Only approved script dependency and version changes. Shared helper precedes dependent script.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/FTPersonList.html` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
