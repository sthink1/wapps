# Wonderful Apps: etfService Independent Engineering Review, Addendum 1

**Date:** December 22, 2026
**Reviewer:** Claude (Anthropic AI, model claude-sonnet-5-6)
**Adds to:** `WA_etfService_Independent_Engineering_Review_2026-12-22.md`
**Scope:** the three production SQL files now in the `sql` folder. The candidate (`fc3b2ce`) is the one reviewed originally.

## 1. Recommendation

**The overall FAIL / HOLD stands** because of F-01 and F-02.

| Script | Disposition |
|---|---|
| `etfServicePhase2_production_schema.sql` | Acceptable. Already executed per your evidence, so **do not run it again** |
| `etfServicePhase2_production_entitlement.sql` | Acceptable. Run only after corrected code is verified Live. Keep the reverse statement in section 5 ready |
| `etfService_eg_production_records.sql` | **Correct M-01 before running** |

## 2. File identity

| File | SHA-256 of the Drive copy | Compared with the review brief |
|---|---|---|
| Schema script | `257d7de0e66c1621a8afebcbae2e15b90f99b6e1e4199a73e5bb429c9a548dea` | Match |
| Entitlement script | `5c2273f4f4655af8f366c83ad1912227f57a6b344ef1a17d5f8a89c16b9ff2f1` | Match |
| Records script | `324ade87e2073ac4d4758d6a7e40e6555437d0671634d947748a20e2e8e7f32b` | The brief gives no hash |
| Production dump | `33934d9ec0de334ce5ffca02fff5d67f55b07c10ed026e59f7dea72f0c5da563` | Match |
| Test dump | `ce0bc903643aeb83414cc6338c1fd8e0ce4c0d79e9203e7c7b9c3358899e681a` | Match |

The two migration ZIP packages named in the brief were not reviewed. This addendum covers the loose files only and does not confirm they equal the package contents.

## 3. New findings

### M-01 (Medium): records script does not set the user's transaction-number sequence
**Evidence.** The script inserts five transactions numbered 1 to 5 but no `UserSequenceT` row for `etfActivityT`. The test database has that row (next value 5); the production snapshot does not.

**Executed.** After running the script on a copy of the production snapshot, one purchase through the candidate route returned 200 and was given number 1 again. No unique key prevents this. With the sequence row added first, no duplicate occurred.

**Impact.** Duplicate numbers in the user's transaction list. Edit and delete use the unique `etfActivityID`, so they are not misdirected.

**Correction.** Inside the same guarded transaction, set the row to at least 5 (`ON DUPLICATE KEY UPDATE NextID = GREATEST(NextID, 5)`), include it in the commit condition, and add it to the post-check.

**Retest.** Run on a fresh snapshot copy, add one purchase, and confirm it is number 6.

### M-02 (Low): fixed record IDs can be taken before execution
The script's IDs begin at the next automatic values in the snapshot. Any ETF record created in production first can take one. The guard then refuses safely (`Committed = 0`) and the script must be regenerated. Run it before entitlement activation, after a fresh preflight.

### M-03 (Low): no undo for records or entitlement
Neither script includes a reversal. A refused records run needs none. For a committed run, take a verified backup first, and prepare a guarded removal limited to the exact inserted rows before you need it.

### P-01 (High, already in `main`): concurrent saves can deadlock the pool
This is not introduced by etfService. `getNextUserSpecificID()` takes a second pool connection while the calling route already holds one.

**Executed** on `main` with a pool limit of 5: five simultaneous ETF purchases all hung.

**By code pattern only, not tested:** ETF sales, and some routes in `weights.js` and `activities.js`, do the same.

**Impact.** Same kind of outage as F-01. ETF activation would open the purchase and sale routes to more users. If the other routes behave the same, the exposure exists in production today.

**Recommendation.** Correct it with F-01: allocate the number on the connection already held, or before taking it. I recommend doing so for the ETF routes before activation, and checking the other modules promptly. Retest with 20 concurrent requests at pool limits 1 and 5.

## 4. Rehearsal results

Run on local MariaDB 10.11.14 loaded from the production snapshot. Production runs 12.3.4, and phpMyAdmin behavior was not tested.

| Check | Result |
|---|---|
| Schema blocks A to D | 74 to 76 tables; three providers; no credential rows; entitlement row unchanged; checksums of other tables unchanged |
| New tables compared with test dump | `etfApiTokenT` identical. `etfProviderT` differs only in that production adds a flags `CHECK` constraint |
| Records script | Committed 1 category, 5 symbols, 5 transactions; only those three tables changed |
| Source fidelity | All 11 records match the test database on names, dates, quantities, prices and transaction numbers (record IDs and timestamps not compared) |
| Records rerun | Refused; nothing added |
| ID collision; wrong user name | Refused; nothing added |
| Forced error during transaction insert | No category or symbol rows remained after the client disconnected |
| Entitlement script | One row changed to plan 2, category B, available; rerun changed none |

**Code inspection:** fully qualified database names; no `DROP`, and no `UPDATE` or `DELETE` in the records script; no credentials; the entitlement update changes only the ETF row and checks the three providers.

## 5. Release order and entitlement rollback

1. Correct and retest F-01, F-02 and M-01.
2. Deploy and verify the code. The schema is already in place.
3. Take a backup, run the records preflight, then the corrected records script.
4. Activate entitlement with separate approval.

The snapshot has `DevelopmentMode = 1`, so the condition in F-05 applies: non-administrators remain blocked from ETF until activation.

To reverse activation (tested on the scratch copy; do this **before** redeploying old code):

```sql
UPDATE `wapps_production_v2`.`AppT`
SET MinimumPlanID = 4, CostCategory = 'D', DevelopmentAvailable = 0
WHERE AppID = 8 AND AppKey = 'etf_investing' AND MinimumPlanID = 2
  AND CostCategory = 'B' AND DevelopmentAvailable = 1 AND Active = 1;
SELECT ROW_COUNT();  -- expect 1
```

## 6. Data handling and restrictions

Both database dumps were loaded into a temporary local database for this rehearsal, then the database was deleted. Downloaded copies remain only in the temporary review environment. This addendum contains no investment records, user IDs, credentials or keys. No hosted database, source file, existing document, GitHub content or Render service was changed. The only Drive write is this addendum in `WonderfulAppsRender/review/`.
