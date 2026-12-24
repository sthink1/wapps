-- WA etfService: selective migration of owner-approved eg investment records.
-- DO NOT RUN until independent review and separate owner execution approval.
-- Contains genuine private user records: protect this file. No credentials.
-- Snapshot timestamps are UTC. Production only; no UPDATE, DELETE or DDL.
-- BLOCK A: read-only preflight. Expected DB wapps_production_v2, ExactUserMatch=1, all collisions=0; sequence collision=0.
SELECT DATABASE() AS SelectedDatabase, (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE UserID=40 AND BINARY UserName='eg') AS ExactUserMatch;
SELECT 'etfCategoryT' AS TableName, COUNT(*) AS ExistingUserOrIDCollision FROM `wapps_production_v2`.`etfCategoryT` WHERE UserID=40 OR `etfCategoryID` IN (18);
SELECT 'etfSymbolT' AS TableName, COUNT(*) AS ExistingUserOrIDCollision FROM `wapps_production_v2`.`etfSymbolT` WHERE UserID=40 OR `etfSymbolID` IN (216,217,218,219,220);
SELECT 'etfActivityT' AS TableName, COUNT(*) AS ExistingUserOrIDCollision FROM `wapps_production_v2`.`etfActivityT` WHERE UserID=40 OR `etfActivityID` IN (110,111,112,113,114);
SELECT COUNT(*) AS ExistingActivitySequence FROM `wapps_production_v2`.`UserSequenceT` WHERE UserID=40 AND TableName='etfActivityT';
-- STOP. If any result differs, reconcile. Execute Block B as ONE SQL batch in one connection only.
-- BLOCK B: guarded transaction; do not split this block across phpMyAdmin requests.
SET @wa_cat = -1, @wa_sym = -1, @wa_act = -1, @wa_seq = -1, @wa_final = 0;
SET time_zone = '+00:00';
START TRANSACTION;
SET @wa_ok = IFNULL((DATABASE() = 'wapps_production_v2'
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE UserID=40 AND BINARY UserName='eg')=1
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfCategoryT` WHERE UserID=40 OR `etfCategoryID` IN (18))=0
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` WHERE UserID=40 OR `etfSymbolID` IN (216,217,218,219,220))=0
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` WHERE UserID=40 OR `etfActivityID` IN (110,111,112,113,114))=0
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSequenceT` WHERE UserID=40 AND TableName='etfActivityT')=0),0);
INSERT INTO `wapps_production_v2`.`etfCategoryT` (`etfCategoryID`, `category`, `UserID`, `TimeStamp`)
SELECT 18, 'MagSeven', 40, '2026-12-22 13:33:57' WHERE @wa_ok=1;
SET @wa_cat = ROW_COUNT();
INSERT INTO `wapps_production_v2`.`etfSymbolT` (`etfSymbolID`, `symbol`, `name`, `etfCategoryID`, `UserID`, `TimeStamp`, `listDate`)
SELECT 216, 'AAPL', 'Apple Inc.', 18, 40, '2026-12-22 13:35:04', '1980-12-12' WHERE @wa_ok=1 AND @wa_cat=1
UNION ALL
SELECT 217, 'AMZN', 'Amazon.Com Inc', 18, 40, '2026-12-22 13:35:38', '1997-05-15' WHERE @wa_ok=1 AND @wa_cat=1
UNION ALL
SELECT 218, 'GOOG', 'Alphabet Inc. Class C Capital Stock', 18, 40, '2026-12-22 13:35:52', '2004-08-19' WHERE @wa_ok=1 AND @wa_cat=1
UNION ALL
SELECT 219, 'MAGS', 'Roundhill Magnificent Seven ETF', 18, 40, '2026-12-22 13:36:04', '2023-04-10' WHERE @wa_ok=1 AND @wa_cat=1
UNION ALL
SELECT 220, 'NVDA', 'Nvidia Corp', 18, 40, '2026-12-22 13:36:41', '1999-01-22' WHERE @wa_ok=1 AND @wa_cat=1;
SET @wa_sym = ROW_COUNT();
INSERT INTO `wapps_production_v2`.`etfActivityT` (`etfActivityID`, `UserEtfActivityID`, `UserID`, `etfCategoryID`, `etfSymbolID`, `TransactionType`, `TransactionDate`, `Shares`, `PurchaseCost`, `SalePrice`, `TimeStamp`)
SELECT 110, 1, 40, 18, 218, 'BUY', '2025-12-22', 6.000000, 311.3300, NULL, '2026-12-22 13:42:12' WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5
UNION ALL
SELECT 111, 2, 40, 18, 220, 'BUY', '2025-12-22', 14.000000, 183.6900, NULL, '2026-12-22 13:42:57' WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5
UNION ALL
SELECT 112, 3, 40, 18, 219, 'BUY', '2025-12-22', 29.000000, 67.4900, NULL, '2026-12-22 13:43:31' WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5
UNION ALL
SELECT 113, 4, 40, 18, 216, 'BUY', '2025-12-22', 5.000000, 270.9700, NULL, '2026-12-22 13:43:57' WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5
UNION ALL
SELECT 114, 5, 40, 18, 217, 'BUY', '2025-12-22', 7.000000, 228.4300, NULL, '2026-12-22 13:44:25' WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5;
SET @wa_act = ROW_COUNT();
INSERT INTO `wapps_production_v2`.`UserSequenceT` (UserID, TableName, NextID)
SELECT 40, 'etfActivityT', 5 WHERE @wa_ok=1 AND @wa_cat=1 AND @wa_sym=5 AND @wa_act=5;
SET @wa_seq = ROW_COUNT();
SET @wa_final = IFNULL(@wa_ok=1 AND @wa_cat=1 AND @wa_sym=5 AND @wa_act=5 AND @wa_seq=1,0);
SET @wa_finish_sql = IF(@wa_final=1,'COMMIT','ROLLBACK');
PREPARE wa_finish FROM @wa_finish_sql;
EXECUTE wa_finish;
DEALLOCATE PREPARE wa_finish;
SELECT @wa_final AS Committed, @wa_cat AS CategoryRows, @wa_sym AS SymbolRows, @wa_act AS TransactionRows, @wa_seq AS SequenceRows;
-- BLOCK C: read-only independent post-check. Expect 1,5,5 and sequence 5 for eg.
SELECT 'etfCategoryT' AS TableName, COUNT(*) AS EgRows FROM `wapps_production_v2`.`etfCategoryT` WHERE UserID=40;
SELECT 'etfSymbolT' AS TableName, COUNT(*) AS EgRows FROM `wapps_production_v2`.`etfSymbolT` WHERE UserID=40;
SELECT 'etfActivityT' AS TableName, COUNT(*) AS EgRows FROM `wapps_production_v2`.`etfActivityT` WHERE UserID=40;
-- Do not rerun if any mismatch or uncertain outcome. No credential or AppT changes.
SELECT NextID FROM `wapps_production_v2`.`UserSequenceT` WHERE UserID=40 AND TableName='etfActivityT';
