# F05 installation

Replace only `httpdocs/js/FTPerson.js` in WonderfulAppsRender (reviseMore). Stop server first. Keep current file outside the served httpdocs folder as rollback copy. Verify current SHA-256 `4f55ef5aa1567dcbb3b0d557381ca41141b7f1e3a36f4617a166290adf8addc0` before replacing; stop if different. Copy operational file, then verify `Get-FileHash httpdocs/js/FTPerson.js -Algorithm SHA256` equals `0d83fef0a64b021abcccb3515b3ba76ebf9261ecf7201786338a5c4023f58a2d`. Copy change and install evidence to matching paths. Owner synchronizes to Google Drive. No commit/deploy yet.

Run `node --check httpdocs/js/FTPerson.js` and `node --test change/RM-FT-01_F05_2026-12-10/delete-modal.test.cjs`. Restart server; refresh local page (hard refresh if needed). With Person 235 open Delete Picture, verify five choices and cancel without mutation. Then continue D07-C/D/E on temporary pictures only. F04 and mobile/authorization checks remain outstanding.

Rollback: stop server, restore saved pre-F05 file, verify original SHA above, restart and synchronize restored file manually. No DB or R2 changes in this package.
