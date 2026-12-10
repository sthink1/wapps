# Combined F04 popup and permanent instruction

Supersedes uninstalled F04 Popup ZIP. Stop server; back up both files outside httpdocs. Verify original hashes using Get-FileHash -Algorithm SHA256. Stop on mismatch. Replace both operational files at exact paths; copy evidence and instructions; synchronize manually to authoritative Google Drive.

| Replacement | Original SHA-256 | Final SHA-256 |
|---|---|---|
| `httpdocs/FTPerson.html` | `931b434684c086be9feea985fb222205b94316c0fca17190ddf71d2fab210241` | `04365848417bb6c1aa0891338090141c7732d04de80482f14eb4b4d8b3b8f1e6` |
| `httpdocs/js/FTPerson.js` | `311c30c6da5f243879f19a6c23ead9fc9f23a0c50d9f4ca2ae96b5417eaf8e1a` | `5defbb38f6bb5986aa86fe1581ad96a29c92ee444c9fb4885ecf77d3e71ba8db` |

Restart verified local test server and hard refresh (Ctrl+F5). Confirm permanent bold text on both Persons 235 and 237, independently of picture count. At five pictures ADD PICTURE shows native alert, OK dismisses it, entry modal stays closed. At fewer than five, entry modal opens; cancel without saving. Confirm DELETE PICTURE modal opens and cancel. No DB/R2 changes necessary if existing test Person has five pictures. If neither has five, do not use real persons; arrange synthetic test only.

Rollback: restore both backed-up originals, verify original hashes, restart and hard refresh. No DB/R2 rollback. No commits/deployments.
