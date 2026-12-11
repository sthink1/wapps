# Standard #1 verification — `routes/ftPrivacy.js`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/1ZsiX90dT8EdM201r8bZs8WtGaOkuInhe/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `fb94690813a3cf2bdb22e5ef77ded4d76062de68ea1dcd099f3b39fee1a7c466`  
**Final SHA-256:** `0b273b73d259fea1b76f3baa2f376433e0999b849901d6afa83be035d5cfea98`  
**Original/final bytes:** 25175 / 25943.  
**Complete diff:** `routes__ftPrivacy.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Add focal-Person authorization to the exact GET/HEAD Networking search endpoint, which was outside the existing /persons/:id gate. Require valid Tree/Person and existing server privacy authorization for private focal Persons; public and verified admin flows preserved. No _privacyFullPersonID exception for search results; existing redaction unchanged. No other backend changes.

## Complete original-to-final difference accounting

0 original lines removed/replaced; 13 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| insert | after 239 | 240–252 | 0 / 13 | Apply existing getTree/inTree/hasAccess privacy checks to the exact Networking search route, whose focal Person is in its query. No added full-disclosure exception; existing Person-path and response redaction remain unchanged. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 24 | 24 | None | None | `protection` |
| Handler/listener occurrences | 0 | 0 | None | None | None |
| Express route registrations | 6 | 6 | None | None | None |
| Direct fetch expressions | 0 | 0 | None | None | None |

Original named functions (all retained): `hashToken`, `error`, `sendError`, `canonicalCode`, `exactPrivacyKey`, `withTx`, `getTree`, `inTree`, `isAdmin`, `notifyCreator`, `isUnlocked`, `hasAccess`, `privacyRow`, `checkedContact`, `oneTreeTokens`, `missingOneTreePrivacy`, `requireCrossTreeOneTreeEnabled`, `oneTreeLockedError`, `fetchRequest`, `activeRequest`, `redactPerson`, `protection`, `crawl`, `sanitize`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `routes/ftPrivacy.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
