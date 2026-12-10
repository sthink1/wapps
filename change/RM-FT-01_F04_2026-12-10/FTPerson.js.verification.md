# F04 — original-to-final verification

Authoritative source: [Google Drive FTPerson.js](https://drive.google.com/file/d/1TDfL95wvDUxhHqRCqjzpW48izIaEF0t1/view), fetched December 10, 2026. Exact bytes match the delivered F05 ZIP.

- Original SHA-256: `0d83fef0a64b021abcccb3515b3ba76ebf9261ecf7201786338a5c4023f58a2d`
- Final SHA-256: `311c30c6da5f243879f19a6c23ead9fc9f23a0c50d9f4ca2ae96b5417eaf8e1a`
- Original bytes: 59015; final bytes: 59222.
- Four added lines, zero removed or modified; CRLF preserved.

## Complete difference examination

| Final line | Change | Justification / impact |
|---|---|---|
| 1663 | Count profile (0/1) plus life pictures; compare >=5 | Approved immediate limit check; permits four life pictures without a profile. |
| 1664 | Write existing backend limit message to pictureStatus | Immediate visible feedback; textContent avoids HTML injection. |
| 1665 | Return | Prevent form clearing and modal opening when full. No API request. |
| 1666 | Close conditional | Existing handler resumes unchanged when below limit. |

No other differences. Reverse insertion reconstructs authoritative bytes exactly; unified diff independently applied to original reconstructs exact final bytes. All 52 named top-level function declarations retained, in original order, matching COPY2 inventory. All other handler statements, API calls, privacy logic, CSS/HTML references and initialization remain byte-identical. No HTML/CSS files revised. Existing backend limit remains authoritative; stale client state or concurrent changes still require server enforcement. The existing pictureStatus location is used, not a new alert or modal. Existing no-profile behavior and all approved F01–F03/F05 logic remain intact.

## Functional evidence

See test_evidence.md and executable harnesses. Tests exercise extracted actual handler assignments from complete source in a simulated DOM, not a real browser or database. Actual local acceptance and mobile testing remain pending. No unexplained differences remain.
