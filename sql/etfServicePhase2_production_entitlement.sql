-- WA etfService Phase 2 -- PRODUCTION ENTITLEMENT ACTIVATION ONLY.
-- DO NOT run before new production application is LIVE and database identity,
-- separate production key configuration, schema preparation and review accepted.
-- Execute Block A separately, inspect and stop on mismatch. Owner authorization
-- is required. SQL cannot verify Render deployment; that is a manual gate.

-- BLOCK A: READ-ONLY PREFLIGHT. Select wapps_production_v2.
SELECT DATABASE() AS SelectedDatabase;
SELECT COUNT(*) AS TableCount FROM information_schema.tables
WHERE table_schema = 'wapps_production_v2' AND table_type = 'BASE TABLE';
SELECT AppID, AppKey, MinimumPlanID, CostCategory, Active, DevelopmentAvailable
FROM `wapps_production_v2`.`AppT` WHERE AppID = 8;
SELECT PlanID, PlanName, PlanLevel, Active
FROM `wapps_production_v2`.`SubscriptionPlanT` WHERE PlanID = 2;
SELECT etfProviderID, ProviderCode, ProviderName, IsActive, IsRequired, DisplayOrder
FROM `wapps_production_v2`.`etfProviderT` ORDER BY DisplayOrder;

-- STOP: require production identity, 76 tables, original ETF row,
-- active Premium plan and three exact active required provider rows.
-- Confirm new production commit Live and explicit activation approval.

-- BLOCK B: Single guarded update. No subscription assignments are changed.
-- Zero affected rows means guard refused, not success; inspect before retry.
START TRANSACTION;
UPDATE `wapps_production_v2`.`AppT` AS a
JOIN `wapps_production_v2`.`SubscriptionPlanT` AS p
    ON p.PlanID = 2 AND p.PlanName = 'Premium' AND p.PlanLevel = 2 AND p.Active = 1
SET a.MinimumPlanID = p.PlanID, a.CostCategory = 'B', a.DevelopmentAvailable = 1
WHERE a.AppID = 8 AND a.AppKey = 'etf_investing' AND a.MinimumPlanID = 4
    AND a.CostCategory = 'D' AND a.DevelopmentAvailable = 0 AND a.Active = 1
    AND DATABASE() = 'wapps_production_v2'
    AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfProviderT`) = 3
    AND (SELECT COUNT(*) FROM `wapps_production_v2`.`etfProviderT`
         WHERE IsActive = 1 AND IsRequired = 1
           AND ((etfProviderID = 1 AND ProviderCode = 'TIINGO' AND DisplayOrder = 1)
             OR (etfProviderID = 2 AND ProviderCode = 'FINNHUB' AND DisplayOrder = 2)
             OR (etfProviderID = 3 AND ProviderCode = 'MASSIVE' AND DisplayOrder = 3))) = 3;
SELECT ROW_COUNT() AS ETFAppRowsChanged;
COMMIT;

-- BLOCK C: READ-ONLY POST-CHECK. Expect ETFAppRowsChanged = 1 and
-- ETF row (8,etf_investing,2,B,1,1); no other AppT row is targeted.
SELECT AppID, AppKey, MinimumPlanID, CostCategory, Active, DevelopmentAvailable
FROM `wapps_production_v2`.`AppT` WHERE AppID = 8;
