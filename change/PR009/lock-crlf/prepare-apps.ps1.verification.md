# scripts/prepare-apps.ps1 — verification

REPLACE; exact baseline from delivered combined ZIP (script) or password-minimum ZIP (master checksum).

Original SHA-256: `2E6150E7EE80A2F520D46FBEEE9066958EB7C619CA5E0ED22B1A406319353CE5`

Final SHA-256: `5E9DC6AF059D2633BCBEED28D63F265CA52A35CD11B6B4B8FC0E23F8FA571736`

Only pre-copy dependency lock gate changed. Raw equality remains accepted; otherwise compute Git blob SHA-1 of bytes with CRLF replaced by LF only. Other content changes fail closed. No Git filters or writes; snapshot and guard raw checks remain unchanged. Python equivalent verified on synthetic fixtures; PowerShell execution and actual PR010 bytes not independently available.
