# Wonderful Apps — etfService Independent Engineering Review Addendum

**Date:** December 23, 2026  
**Reviewer:** OpenAI Codex, acting as an independent security and implementation engineer  
**Original report:** `review/WA_etfService_Codex_Independent_Engineering_Review_2026-12-22.md`  
**Original report SHA-256:** `3f4698fe0c4f6ed513f3b7b79eb55a62d8ff26a9174f1193521a5e7db2d4f143`  
**Reviewed candidate:** `etfService` at `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`  
**Production baseline:** `main` at `904fc714f6cdb87f566bd3be5e8324656d98175f`  
**Status:** Addendum for owner review; not execution, merge, deployment or activation authority

## 1. Purpose and scope

This addendum addresses three SQL files that were unavailable during the December 22 independent review and are now present in the local `sql/` folder:

| File | Exact reviewed SHA-256 | Original-instruction hash reconciliation |
|---|---|---|
| `sql/etfServicePhase2_production_schema.sql` | `257d7de0e66c1621a8afebcbae2e15b90f99b6e1e4199a73e5bb429c9a548dea` | Exact match |
| `sql/etfServicePhase2_production_entitlement.sql` | `5c2273f4f4655af8f366c83ad1912227f57a6b344ef1a17d5f8a89c16b9ff2f1` | Exact match |
| `sql/etfService_eg_production_records.sql` | `324ade87e2073ac4d4758d6a7e40e6555437d0671634d947748a20e2e8e7f32b` | Newly established |

The source production and test dumps were consulted read-only as required by the dump-first rule. Their hashes exactly match the snapshots identified in the review instructions:

- Production: `33934d9ec0de334ce5ffca02fff5d67f55b07c10ed026e59f7dea72f0c5da563`
- Test: `ce0bc903643aeb83414cc6338c1fd8e0ce4c0d79e9203e7c7b9c3358899e681a`

No SQL was executed. No database or live state was queried. Private record values were not copied into this report.

## 2. Addendum recommendation

The original **FAIL / HOLD production release** recommendation remains unchanged because the source-code blockers ETF-IR-001 and ETF-IR-002 have not been corrected by these SQL files.

SQL-specific dispositions are:

| Artifact | Disposition |
|---|---|
| Production schema preparation | **PASS as reviewed source**, consistent with the owner-reported completed schema operation; no instruction to rerun it |
| Production entitlement activation | **PASS WITH CONDITIONS** as a guarded activation script; do not execute until corrected application code is independently accepted and verified Live |
| Selective investment-record migration | **FAIL / HOLD execution** because `UserSequenceT` is omitted and no safe post-commit rollback artifact is supplied |

The selective import defect is independent of the application release blockers. It must be corrected before those private records are imported, even if the source release later passes.

## 3. Production schema script review

### Result: PASS as source; preserve completed owner evidence

`sql/etfServicePhase2_production_schema.sql` is additive and explicitly production-qualified. It:

- begins with read-only database, table-count, existing-table, ETF-entitlement, Premium-plan and development-mode preflight queries;
- instructs the owner to stop unless the expected 74-table baseline, absent new tables and unchanged ETF row are confirmed;
- creates `etfProviderT` and `etfApiTokenT` without dropping or replacing existing objects;
- uses InnoDB and the intended `utf8mb4_unicode_ci` collation;
- defines the provider-code unique key and active/required flag check;
- uses a composite `(UserID, etfProviderID)` credential primary key;
- uses fixed 12-byte IV and 16-byte authentication-tag columns and a bounded encryption-key version;
- applies user `DELETE CASCADE`, provider `DELETE RESTRICT`, and `UPDATE RESTRICT` foreign-key behavior;
- seeds exactly the three intended active/required providers in a transaction and inserts no credentials;
- finishes with table count, provider rows, zero-credential count, unchanged `AppT` row and full `SHOW CREATE TABLE` checks; and
- explicitly stops before entitlement activation.

The script deliberately uses manual gates around implicitly committing DDL. It is not safely idempotent and does not claim to be; the instructions correctly prohibit blind rerun after partial or completed execution. The owner-reported post-checks—76 tables, three provider rows, zero credential rows, unchanged ETF entitlement and inspected definitions—are consistent with this exact script. They remain owner evidence rather than a new independent live check.

**Disposition:** Do not rerun the schema script. Preserve the completed post-checks and backup/recovery evidence. If any future reconciliation is needed, inspect live definitions first rather than attempting another create/seed operation.

## 4. Production entitlement script review

### Result: PASS WITH CONDITIONS

`sql/etfServicePhase2_production_entitlement.sql` separates deployment from activation and implements a single guarded `AppT` update. Positive controls include:

- read-only preflight for selected database, 76-table state, exact existing ETF row, active Premium plan and provider registry;
- an explicit manual requirement that the new production commit be verified Live before activation;
- fully production-qualified table names plus `DATABASE() = 'wapps_production_v2'` in the update guard;
- exact old-state matching for the one ETF application row;
- exact Premium-plan identity and active-state matching;
- exactly three provider rows and exact required/active provider IDs, codes and display order;
- no subscription assignment changes;
- `ROW_COUNT()` evidence requiring exactly one changed row; and
- a read-only post-check for the intended Premium/B/development-available result.

The SQL cannot verify the deployed commit, production key, service health or independent review status; the script accurately treats these as manual gates. `COMMIT` occurs regardless of whether the guarded update changes zero or one row, but a zero-row commit makes no data change and is explicitly identified as guard refusal, not success.

**Conditions before execution:**

1. Correct and independently retest ETF-IR-001.
2. Correct ETF-IR-002 or obtain explicit owner approval for its changed failure behavior and complete the specified acceptance tests.
3. Verify the exact corrected production commit is Live and serving the production origin.
4. Verify production database identity, the already-created schema, exactly three intended providers, and the separate production encryption key without displaying the key.
5. Obtain separate owner activation authorization.
6. Execute the preflight separately and stop on any mismatch.
7. Require `ETFAppRowsChanged = 1` and the exact post-state; zero or any uncertain outcome requires investigation, not blind retry.

Rollback sequencing from the original report remains applicable: restore the prior ETF entitlement before or together with restoring `main`, so Premium users are not exposed to the baseline shared-provider-key implementation.

## 5. Selective record migration review

### Positive evidence

The private script was reviewed without reproducing its record contents. Static comparison established:

- the script contains exactly one category, five symbols and five transactions—the approved 11 records;
- every source tuple exactly matches its corresponding tuple in the cited test dump;
- the intended user identity appears exactly once in the production snapshot with the exact case-sensitive identity used by the guard;
- the production snapshot contains no existing rows for that user in the three ETF tables and no collision with the proposed global primary keys;
- live preflight repeats the user/primary-key collision checks;
- the transaction repeats database, identity and collision guards rather than relying only on the earlier preflight;
- insertion order is category, symbols, then activities, consistent with foreign-key dependencies;
- all inserted rows use the intended user and imported category/symbol relationships;
- the script performs no credential, provider, entitlement, update, delete or DDL operation;
- row counts are captured after every insert stage;
- the transaction commits only if the guards and exact 1/5/5 row counts succeed, otherwise it rolls back; and
- post-checks report the three table counts without displaying credentials.

These are strong safeguards against importing the wrong user's records, overwriting existing production data, partial insertion and primary-key collision.

### ETF-SQL-001 — Missing `UserSequenceT` state

**Severity:** High data-integrity/functional defect for the selective import  
**Effect:** Blocks execution of `sql/etfService_eg_production_records.sql`

The imported activity rows include five sequential `UserEtfActivityID` values. Normal ETF purchase and sale creation obtains the next value through `getNextUserSpecificID(userId, 'etfActivityT', 'UserEtfActivityID')` (`routes/etf.js:789` and `:865`; `dbConnection.js:89-128`). When no `UserSequenceT` row exists, that helper creates one with `NextID = 1` and returns 1.

The cited production dump contains no `UserSequenceT` row for the intended user and `etfActivityT`. The migration script neither checks nor creates that sequence row. After a successful import, the next ordinary ETF purchase or sale would therefore initialize the sequence at 1 and reuse an imported user-facing activity number. The database does not have a unique constraint on `UserEtfActivityID`, so the insert could succeed while producing duplicate displayed sequence numbers.

**Required correction:** Prepare a revised, separately evidenced migration script that:

1. adds a read-only preflight for the intended user's `UserSequenceT` row for `etfActivityT`;
2. requires the expected sequence state in the in-transaction guard;
3. inserts the sequence row in the same transaction with `NextID` equal to the highest imported user activity number, so the normal helper increments to the next unused value;
4. records and requires exactly one sequence-row insertion in the final commit predicate;
5. post-checks the exact sequence state; and
6. stops for owner reconciliation rather than updating an unexpected existing sequence row.

The correction must retain all current identity, collision, relationship and 1/5/5 row-count guards. Do not solve this by modifying the application helper or by importing test `UserSequenceT` data wholesale.

**Targeted offline verification:** With a synthetic database matching the dump schema, run the revised transaction from an empty target-user state. Confirm 1/5/5 records plus one exact sequence row, then invoke the actual `getNextUserSpecificID` logic or an equivalent transaction and prove it returns the next unused activity number. Test wrong identity, existing target rows, primary-key collision, unexpected sequence row and forced insert failure; every case must leave all four tables unchanged.

### ETF-SQL-002 — No guarded post-commit rollback artifact

**Severity:** Medium release-evidence gap for the optional data import  
**Effect:** Blocks import approval until resolved

The script can roll back an unsuccessful in-flight transaction, but it provides no guarded method to reverse a successfully committed import. The original review assignment requires rollback assessment. A post-commit reversal becomes more complex once the user creates later records, because category/symbol cascading and the sequence row can affect new data.

**Required correction:** Supply a private, separately reviewed rollback script or explicit decision that the import is non-reversible after acceptance. A rollback script should:

- require exact production database and user identity;
- verify the exact imported primary keys and expected values without exposing them in public evidence;
- refuse rollback if later dependent activities, modified imported rows, additional symbols/category use or advanced sequence state are present;
- delete activities before symbols before category, and remove the migration-created sequence row only when it remains at the exact imported state;
- run in one transaction with exact affected-row checks and commit/rollback decision; and
- include read-only post-checks and backup prerequisites.

The rollback file must remain private because it necessarily identifies the imported records.

## 6. Standard and release-evidence disposition

The new access narrows original finding ETF-IR-008:

- **Resolved for source review:** the exact production schema and entitlement scripts are now independently inspected and their cited hashes verified.
- **Resolved for provenance review:** the selective record tuples exactly match the cited test dump and snapshot identity/collision assumptions were checked.
- **Not resolved:** the private record migration is not execution-ready because of ETF-SQL-001 and ETF-SQL-002.
- **Not reviewed as packaging:** any ZIP manifests, ZIP member hashes and package-level installation instructions remain outside this addendum unless separately supplied. The exact standalone SQL files listed above are the reviewed artifacts.

The scripts do not change the original Standard #1 result for application code. ETF-IR-001 and ETF-IR-002 remain release blockers, and `.vscode/settings.json` remains an unrelated candidate difference. No entitlement activation or private-record import should be combined with correction of those source findings.

## 7. Revised release sequence

1. Leave the already prepared production schema and old ETF entitlement state unchanged.
2. Correct the application findings under a narrow A→B→C→D package.
3. Independently retest pool saturation, provider rejection, fallback/partial behavior and safe UI errors.
4. Verify the exact corrected application commit Live in production with the separate production key and expected database identity.
5. With separate owner approval, run the exact reviewed entitlement preflight and guarded update; require one affected row and exact post-state.
6. Treat the selective record migration as a separate private database action. Correct its sequence handling and rollback evidence, review the revised exact hash, perform a fresh live read-only preflight, then obtain separate owner execution approval.
7. Do not import any test credential row, replace the production dump wholesale, or rerun the completed schema creation.

## 8. Final conclusion

The production schema and entitlement scripts are appropriately separated, guarded and consistent with the stated release design. Their availability removes the original uncertainty about those two standalone SQL sources.

The selective investment-record script is not safe to execute in its current form. Its tuple provenance, user binding, collision guards, referential order and transaction count checks are strong, but omitting `UserSequenceT` would cause the next normal activity creation to reuse an imported user-facing sequence number. It also lacks a safe post-commit rollback artifact.

**Addendum conclusion:**

- Production schema: **PASS as already-reviewed/completed source; do not rerun**.
- Entitlement activation: **PASS WITH CONDITIONS; not authorized now**.
- Selective record import: **FAIL / HOLD pending a revised sequence-aware migration, rollback disposition and targeted review**.
- Overall application release: **FAIL / HOLD remains unchanged from December 22**.

---

**Restriction confirmation:** No SQL was executed and no database, source file, existing report, Git branch/metadata, GitHub, Google Drive or Render service was changed. This addendum is the only project file created during this follow-up review and is the sole write authorized by the owner for this task.
