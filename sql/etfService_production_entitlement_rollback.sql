-- Separately authorized reversal after quiescing application writes.
-- Do not run if the ETF entitlement no longer matches the activated candidate.
START TRANSACTION;
UPDATE `wapps_production_v2`.`AppT` SET MinimumPlanID=4, CostCategory='D', DevelopmentAvailable=0
WHERE DATABASE()='wapps_production_v2' AND AppID=8 AND BINARY AppKey='etf_investing'
AND MinimumPlanID=2 AND CostCategory='B' AND Active=1 AND DevelopmentAvailable=1
AND (SELECT COUNT(*) FROM `wapps_production_v2`.`SubscriptionPlanT` WHERE PlanID=4 AND PlanName='Diamond' AND Active=1)=1;
SET @wa_final=IF(ROW_COUNT()=1,1,0);
SET @wa_finish_sql=IF(@wa_final=1,'COMMIT','ROLLBACK');
PREPARE wa_finish FROM @wa_finish_sql;
EXECUTE wa_finish;
DEALLOCATE PREPARE wa_finish;
SELECT @wa_final AS Committed;
SELECT AppID,AppKey,MinimumPlanID,CostCategory,Active,DevelopmentAvailable FROM `wapps_production_v2`.`AppT` WHERE AppID=8;
