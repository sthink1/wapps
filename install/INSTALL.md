# Installation — WA hosting independence and scalability memorandum

New file only: `docs/WA_Hosting_Independence_and_Scalability.md`.

After reviewing and approving the memorandum, confirm the destination does not already exist. Copy the file to the same WA-relative path in the local project, then synchronize it to authoritative Google Drive manually. If a file already exists at the destination, stop and reconcile rather than overwrite it. The `install/` and `change/` files in this package are delivery evidence; no operational source or existing document is replaced.

Verify the document SHA-256 against `change/SHA256SUMS.txt` (PowerShell: `Get-FileHash .\docs\WA_Hosting_Independence_and_Scalability.md -Algorithm SHA256`). Open the Markdown and confirm it is readable. Rollback: remove only this newly installed memorandum if the owner decides not to retain it. No runtime or database rollback is needed. The root README reference in the memo is proposed only; a separate approved replacement would be needed to install it. No commit, deployment or other configuration change is authorized.
