-- PRIVATE: exact eg import reversal only. Owner must quiesce application writes first.
-- If any check fails, no deletions. Do not force reversal; reconcile manually.
-- Run as a single batch in the selected production database; no continuation on SQL errors.
SET time_zone = '+00:00';
SET @wa_ok=0, @wa_act=-1, @wa_sym=-1, @wa_cat=-1, @wa_seq=-1;
START TRANSACTION;
SET @wa_ok=IFNULL((
 DATABASE() = 'wapps_production_v2'
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UsersT` WHERE UserID=40 AND BINARY UserName='eg')=1
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfCategoryT` WHERE UserID=40)=1
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfCategoryT` WHERE (`etfCategoryID` <=> 18 AND BINARY `category` <=> 'MagSeven' AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:33:57'))=1
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` WHERE UserID=40)=5
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` WHERE (`etfSymbolID` <=> 216 AND BINARY `symbol` <=> 'AAPL' AND BINARY `name` <=> 'Apple Inc.' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:04' AND `listDate` <=> '1980-12-12') OR
  (`etfSymbolID` <=> 217 AND BINARY `symbol` <=> 'AMZN' AND BINARY `name` <=> 'Amazon.Com Inc' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:38' AND `listDate` <=> '1997-05-15') OR
  (`etfSymbolID` <=> 218 AND BINARY `symbol` <=> 'GOOG' AND BINARY `name` <=> 'Alphabet Inc. Class C Capital Stock' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:52' AND `listDate` <=> '2004-08-19') OR
  (`etfSymbolID` <=> 219 AND BINARY `symbol` <=> 'MAGS' AND BINARY `name` <=> 'Roundhill Magnificent Seven ETF' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:36:04' AND `listDate` <=> '2023-04-10') OR
  (`etfSymbolID` <=> 220 AND BINARY `symbol` <=> 'NVDA' AND BINARY `name` <=> 'Nvidia Corp' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:36:41' AND `listDate` <=> '1999-01-22'))=5
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` WHERE UserID=40)=5
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` WHERE (`etfActivityID` <=> 110 AND `UserEtfActivityID` <=> 1 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 218 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 6.000000 AND `PurchaseCost` <=> 311.3300 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:42:12') OR
  (`etfActivityID` <=> 111 AND `UserEtfActivityID` <=> 2 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 220 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 14.000000 AND `PurchaseCost` <=> 183.6900 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:42:57') OR
  (`etfActivityID` <=> 112 AND `UserEtfActivityID` <=> 3 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 219 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 29.000000 AND `PurchaseCost` <=> 67.4900 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:43:31') OR
  (`etfActivityID` <=> 113 AND `UserEtfActivityID` <=> 4 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 216 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 5.000000 AND `PurchaseCost` <=> 270.9700 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:43:57') OR
  (`etfActivityID` <=> 114 AND `UserEtfActivityID` <=> 5 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 217 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 7.000000 AND `PurchaseCost` <=> 228.4300 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:44:25'))=5
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`UserSequenceT` WHERE UserID=40 AND BINARY TableName='etfActivityT' AND NextID=5)=1
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfSymbolT` WHERE etfCategoryID=18)=5
 AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfActivityT` WHERE etfCategoryID=18 OR etfSymbolID IN (216,217,218,219,220))=5),0);
DELETE FROM `wapps_production_v2`.`etfActivityT` WHERE @wa_ok=1 AND ((`etfActivityID` <=> 110 AND `UserEtfActivityID` <=> 1 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 218 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 6.000000 AND `PurchaseCost` <=> 311.3300 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:42:12') OR
  (`etfActivityID` <=> 111 AND `UserEtfActivityID` <=> 2 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 220 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 14.000000 AND `PurchaseCost` <=> 183.6900 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:42:57') OR
  (`etfActivityID` <=> 112 AND `UserEtfActivityID` <=> 3 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 219 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 29.000000 AND `PurchaseCost` <=> 67.4900 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:43:31') OR
  (`etfActivityID` <=> 113 AND `UserEtfActivityID` <=> 4 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 216 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 5.000000 AND `PurchaseCost` <=> 270.9700 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:43:57') OR
  (`etfActivityID` <=> 114 AND `UserEtfActivityID` <=> 5 AND `UserID` <=> 40 AND `etfCategoryID` <=> 18 AND `etfSymbolID` <=> 217 AND BINARY `TransactionType` <=> 'BUY' AND `TransactionDate` <=> '2025-12-22' AND `Shares` <=> 7.000000 AND `PurchaseCost` <=> 228.4300 AND `SalePrice` <=> NULL AND `TimeStamp` <=> '2026-12-22 13:44:25'));
SET @wa_act=ROW_COUNT();
DELETE FROM `wapps_production_v2`.`etfSymbolT` WHERE @wa_ok=1 AND ((`etfSymbolID` <=> 216 AND BINARY `symbol` <=> 'AAPL' AND BINARY `name` <=> 'Apple Inc.' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:04' AND `listDate` <=> '1980-12-12') OR
  (`etfSymbolID` <=> 217 AND BINARY `symbol` <=> 'AMZN' AND BINARY `name` <=> 'Amazon.Com Inc' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:38' AND `listDate` <=> '1997-05-15') OR
  (`etfSymbolID` <=> 218 AND BINARY `symbol` <=> 'GOOG' AND BINARY `name` <=> 'Alphabet Inc. Class C Capital Stock' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:35:52' AND `listDate` <=> '2004-08-19') OR
  (`etfSymbolID` <=> 219 AND BINARY `symbol` <=> 'MAGS' AND BINARY `name` <=> 'Roundhill Magnificent Seven ETF' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:36:04' AND `listDate` <=> '2023-04-10') OR
  (`etfSymbolID` <=> 220 AND BINARY `symbol` <=> 'NVDA' AND BINARY `name` <=> 'Nvidia Corp' AND `etfCategoryID` <=> 18 AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:36:41' AND `listDate` <=> '1999-01-22'));
SET @wa_sym=ROW_COUNT();
DELETE FROM `wapps_production_v2`.`etfCategoryT` WHERE @wa_ok=1 AND ((`etfCategoryID` <=> 18 AND BINARY `category` <=> 'MagSeven' AND `UserID` <=> 40 AND `TimeStamp` <=> '2026-12-22 13:33:57'));
SET @wa_cat=ROW_COUNT();
DELETE FROM `wapps_production_v2`.`UserSequenceT` WHERE @wa_ok=1 AND @wa_act=5 AND @wa_sym=5 AND @wa_cat=1 AND UserID=40 AND BINARY TableName='etfActivityT' AND NextID=5;
SET @wa_seq=ROW_COUNT();
SET @wa_final=IFNULL(@wa_ok=1 AND @wa_act=5 AND @wa_sym=5 AND @wa_cat=1 AND @wa_seq=1,0);
SET @wa_finish_sql=IF(@wa_final=1,'COMMIT','ROLLBACK');
PREPARE wa_finish FROM @wa_finish_sql;
EXECUTE wa_finish;
DEALLOCATE PREPARE wa_finish;
SELECT @wa_final AS Committed, @wa_act AS ActivityRows, @wa_sym AS SymbolRows, @wa_cat AS CategoryRows, @wa_seq AS SequenceRows;
