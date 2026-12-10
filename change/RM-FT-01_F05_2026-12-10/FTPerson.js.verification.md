# F05 verification

Current authoritative Drive file ID 1TDfL95wvDUxhHqRCqjzpW48izIaEF0t1 (also byte-identical to F01–F03 delivered ZIP). Recovery: FTPerson_COPY2.js ID 1OoqspijkkmrqzvNtzYRqJTJ05OCqDNcD; FTPerson_COPY.js ID 1y7q5WqbpsO4goHh0xpX5pGMALM2_t824.

Original SHA-256: `4f55ef5aa1567dcbb3b0d557381ca41141b7f1e3a36f4617a166290adf8addc0`

Final SHA-256: `0d83fef0a64b021abcccb3515b3ba76ebf9261ecf7201786338a5c4023f58a2d`

Backup COPY SHA-256: `140037a02aa6231092f711b219e56b4b9ac4094141812cef93aa86e1350ef2de`

Backup COPY2 SHA-256: `4c3282804c663fe432f69421ea3ee13325e67513fd15644e02a779f3b3c109fb`

Exactly 1502 bytes / 50 lines inserted before deleteSelectedPictures. Both backup blocks byte-identical. Removing that block reconstructs the current source exactly. All 52 named function declarations from both backups present; no other named functions missing. Whole-file COPY2 comparison shows other differences in existing F01–F03 picture UI, upload and keyboard handling. No existing code modified. CRLF preserved. F04 deferred. Function inventory is not proof of complete behavioral equivalence.
