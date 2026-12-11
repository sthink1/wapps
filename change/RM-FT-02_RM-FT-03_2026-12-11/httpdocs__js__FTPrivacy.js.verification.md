# Standard #1 verification — `httpdocs/js/FTPrivacy.js`

**Finding:** RM-FT-02  
**Classification:** REPLACE  
**Authoritative original:** [Active WonderfulAppsRender Google Drive file](https://drive.google.com/file/d/15z7_WGu0bxpzbH4JH29Vy7DqEGJOLYVq/view), exact captured bytes.  
**Last owner-reported deployed development checkpoint:** reviseMore / f475aeb (December 10); this report does not assert a newly verified Git HEAD. Install only if the original hash matches.  
**Original SHA-256:** `6dd2db2a4a5fd8fa7cf5adee433901c0b129aaae8ea5fe5511802f31141f8824`  
**Final SHA-256:** `afbb66c006564706ab3726a5175de0246a9bffaf436c04d65f578e813e4ab307`  
**Original/final bytes:** 9324 / 15195.  
**Complete diff:** `httpdocs__js__FTPrivacy.js.diff`  
**Authorization:** December 11 owner approval of RM-FT-02 and RM-FT-03, including reset to the initial empty Person List.

## Scope and functional impact

- Retain legacy status/unlock API and initial Person-entry handoff; add allowlisted, one-use, 30-second related-page handoff; token stays memory-only except transit entry and never in URL.
- Bind in-memory capability to current login token and PersonID; do not attach null or obsolete implicit token; keep explicit header precedence, origin and redirect restrictions.
- Revalidate handoff and restored page against existing server privacy endpoint; no expiration extension; normal key prompt on missing/expired/rejected handoff.
- Preserve Back history; stage only same-Person same-Tree return; fail closed on stale cached private page; expose navigation/restore helpers.

## Complete original-to-final difference accounting

15 original lines removed/replaced; 167 final lines added/replaced. All CRLF line endings preserved. Every non-equal comparison block is accounted for below; the full unified diff shows the exact lines. Formatting-only differences: none outside the readable new/changed code.

| Difference | Original lines | Final lines | Removed / added | Authorization and reason |
|---|---:|---:|---:|---|
| replace | 4–4 | 4–4 | 1 / 1 | Use only a valid in-memory capability tied to the active bearer; add no permanent storage. |
| insert | after 5 | 6–9 | 0 / 4 | Track Person and login scope and restored-page validation state in memory. |
| insert | after 6 | 11–88 | 0 / 78 | Add the allowlisted related-page one-use transit mechanism: scoped Person, destination and normalized Tree code, 30-second transit expiry, immediate consumption, token format check, normal Back preservation and safe fallback. No token in URL; no new server validity. |
| replace | 8–8 | 90–90 | 1 / 1 | Preserve the single fetch wrapper and record the authenticated bearer and Person ID alongside the capability. |
| insert | after 10 | 93–94 | 0 / 2 | Preserve the single fetch wrapper and record the authenticated bearer and Person ID alongside the capability. |
| replace | 34–34 | 118–119 | 1 / 2 | Attach a capability only when current login scope is valid; preserve explicit-header precedence and redirect refusal for capability-bearing requests; retain existing destination restrictions. |
| replace | 36–37 | 121–125 | 2 / 5 | Attach a capability only when current login scope is valid; preserve explicit-header precedence and redirect refusal for capability-bearing requests; retain existing destination restrictions. |
| replace | 72–80 | 160–231 | 9 / 72 | Replace the original entry-only initialization with shared server-validated access: consume handoff once; preserve direct entry and normal privacy-key verification; reuse only authorized same-Person memory; clear on rejection; revalidate cached private pages before display; reload on expired/failed restore. Keep the privacy endpoint, popup, and unlock semantics. |
| insert | after 82 | 234–234 | 0 / 1 | Discard obsolete related-page transit entry when explicitly opening a Person by the existing entry path. |
| replace | 107–107 | 259–259 | 1 / 1 | Replace the original entry-only initialization with shared server-validated access: consume handoff once; preserve direct entry and normal privacy-key verification; reuse only authorized same-Person memory; clear on rejection; revalidate cached private pages before display; reload on expired/failed restore. Keep the privacy endpoint, popup, and unlock semantics. |

Forward patch produced the exact final bytes. Reverse patch recovered the exact original bytes. Every equal comparison block is unchanged. **Unexplained differences: 0.**

## Structural comparison

TypeScript parser inventory of named function declarations and named variable-bound functions, handler registrations/assignments, Express route registrations and direct fetch expressions. Counts include nested named declarations.

| Component | Original | Final | Removed | Added | Modified |
|---|---:|---:|---|---|---|
| Named functions | 13 | 25 | None | `pageName`, `normalizedCode`, `activePageToken`, `clearPageToken`, `relatedUrl`, `clearContinuation`, `stageContinuation`, `consumeContinuation`, `navigateRelated`, `backToPerson`, `validatePageAccess`, `resumeReady` | `bearer`, `installPageToken`, `ensurePageAccess`, `openPerson` |
| Handler/listener occurrences | 3 | 5 | None | `window.addEventListener('pagehide')`, `window.addEventListener('pageshow')` | None |
| Express route registrations | 0 | 0 | None | None | None |
| Direct fetch expressions | 1 | 1 | None | None | None |

Original named functions (all retained): `bearer`, `handoff`, `installPageToken`, `popup`, `close`, `api`, `status`, `unlock`, `ensurePageAccess`, `bearerWithPageToken`, `openPerson`, `buildControl`, `sync`.

Existing direct fetch expressions and route declarations remain byte-identical at the AST node level. The modified enclosing functions/listeners are limited to the approved changes above.

**Syntax:** Node.js 22.16.0 `node --check` passed.

## Functional verification and limitations

See `test_evidence.md` for the complete executed test list and limitations. The exact delivered JavaScript was executed in the isolated Node VM fixture tests; HTML script dependency order and non-script structures were independently compared. Real-browser startup was blocked by the managed Chromium environment (ERR_BLOCKED_BY_ADMINISTRATOR); no real-browser result is claimed. No database, R2, email, hosted service or production requests were executed. The owner must conduct Step D browser acceptance.

## Rollback

Restore the owner-maintained exact original of `httpdocs/js/FTPrivacy.js` (SHA-256 above) from a backup outside public web content. Roll back all coordinated operational files together; restart the local test service if necessary. No schema or data migration is involved. See `install/INSTALL.md`.
