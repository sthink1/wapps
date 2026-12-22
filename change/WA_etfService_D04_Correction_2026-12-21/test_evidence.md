# D04 focused corrective verification
2026-12-21. See test-output.txt and etfServiceCorrection.test.js.

Exact observed owner diagnostic response from Tiingo:
- Missing Content-Type: HTTP 200, {"message":"You did not set the content type to 'application/json'"}.
- Invalid token with Content-Type: HTTP 200, {"message":"Auth Token was not correct"}.
- Protected ticker metadata request with invalid token: HTTP 403, {"detail":"Invalid token."}.

The fixture suite uses these exact body strings, the documented valid response, old response paths and synthetic network failures. 18 grouped checks passed. No real API token, market data or database connection used in independent tests. Source reversal preserves entire original except two intentional hunks. New header and exact rejection mapping exercised. Unsupported/unknown provider responses still return 502 and never claim verification. Original rate, auth/origin, input, no-store, secret-free response and concurrency cases tested at handler level (not live Express middleware). Node syntax checks passed. Actual user-owned valid token still needs live verification. Already observed local interface screenshot remains valid; no frontend files changed.

Owner retest: stop/restart local server after copying verified correction, authenticated authorized account, fake invalid token -> "Tiingo did not accept this API token." (HTTP 422); authorized personal test token -> "Connection successful — token not saved." (HTTP 200). Field must clear. Check Console/Render or local logs only for safe status, do not share request body/header, network screenshots with secrets, or token. No production key fallback. No repeat of accepted unrelated WA tests. Remaining Phase 1 security/integration checks not considered passed by this package.
