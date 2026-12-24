-- WA etfService Phase 2 -- PRODUCTION SCHEMA PREPARATION ONLY.
-- Owner execution requires separate approval. Use phpMyAdmin on HelioHost.
-- DO NOT import/run the entire file in one action. Execute marked blocks
-- separately, inspecting each result. Stop on any error or mismatch.
-- MySQL/MariaDB DDL implicitly commits; do not blindly rerun after failure.
-- No existing tables are dropped or replaced. No credentials are copied.

-- BLOCK A: READ-ONLY PREFLIGHT. Select wapps_production_v2 first.
SELECT DATABASE() AS SelectedDatabase;
SELECT COUNT(*) AS TableCount FROM information_schema.tables
WHERE table_schema = 'wapps_production_v2' AND table_type = 'BASE TABLE';
SELECT TABLE_NAME FROM information_schema.tables
WHERE table_schema = 'wapps_production_v2'
  AND TABLE_NAME IN ('etfProviderT', 'etfApiTokenT');
SELECT AppID, AppKey, MinimumPlanID, CostCategory, Active, DevelopmentAvailable
FROM `wapps_production_v2`.`AppT` WHERE AppID = 8;
SELECT PlanID, PlanName, PlanLevel, Active
FROM `wapps_production_v2`.`SubscriptionPlanT` WHERE PlanID = 2;
SELECT SettingKey, SettingValue
FROM `wapps_production_v2`.`SystemSettingsT` WHERE SettingKey = 'DevelopmentMode';

-- STOP and inspect: database wapps_production_v2, 74 tables, no new tables,
-- ETF row (8,etf_investing,4,D,1,0), plan (2,Premium,2,1).
-- Confirm fresh backup, expected production baseline and owner authorization.
-- This is a manual execution gate, not an automatic SQL assertion.

-- BLOCK B1: CREATE PROVIDER TABLE. Run only after Block A passes.
CREATE TABLE `wapps_production_v2`.`etfProviderT` (
    `etfProviderID` INT(11) NOT NULL AUTO_INCREMENT,
    `ProviderCode` VARCHAR(30) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `ProviderName` VARCHAR(100) NOT NULL,
    `IsActive` TINYINT(1) NOT NULL DEFAULT 1,
    `IsRequired` TINYINT(1) NOT NULL DEFAULT 1,
    `DisplayOrder` INT(11) NOT NULL,
    `TimeStamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`etfProviderID`),
    UNIQUE KEY `uq_etfProvider_code` (`ProviderCode`),
    CONSTRAINT `ck_etfProvider_flags` CHECK (
        `IsActive` IN (0,1) AND `IsRequired` IN (0,1)
        AND (`IsRequired` = 0 OR `IsActive` = 1)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- BLOCK B2: CREATE CREDENTIAL TABLE. Run only after B1 succeeds.
CREATE TABLE `wapps_production_v2`.`etfApiTokenT` (
    `UserID` INT(11) NOT NULL,
    `etfProviderID` INT(11) NOT NULL,
    `EncryptedToken` VARBINARY(512) NOT NULL,
    `InitializationVector` BINARY(12) NOT NULL,
    `AuthenticationTag` BINARY(16) NOT NULL,
    `EncryptionKeyVersion` SMALLINT UNSIGNED NOT NULL,
    `CredentialStatus` ENUM('VERIFIED','REAUTH_REQUIRED') NOT NULL,
    `CreatedAt` DATETIME NOT NULL,
    `UpdatedAt` DATETIME NOT NULL,
    `VerifiedAt` DATETIME NOT NULL,
    PRIMARY KEY (`UserID`, `etfProviderID`),
    KEY `ix_etfApiToken_provider` (`etfProviderID`),
    CONSTRAINT `fk_etfApiToken_user` FOREIGN KEY (`UserID`)
        REFERENCES `wapps_production_v2`.`UsersT` (`UserID`) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT `fk_etfApiToken_provider` FOREIGN KEY (`etfProviderID`)
        REFERENCES `wapps_production_v2`.`etfProviderT` (`etfProviderID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- BLOCK C: SEED THREE PROVIDERS. Run only after BOTH DDL statements succeed.
-- No credential rows are inserted. Single multi-row insert.
START TRANSACTION;
INSERT INTO `wapps_production_v2`.`etfProviderT`
    (`etfProviderID`, `ProviderCode`, `ProviderName`, `IsActive`, `IsRequired`, `DisplayOrder`)
VALUES
    (1, 'TIINGO', 'Tiingo', 1, 1, 1),
    (2, 'FINNHUB', 'Finnhub', 1, 1, 2),
    (3, 'MASSIVE', 'Massive', 1, 1, 3);
SELECT ROW_COUNT() AS ProviderRowsInserted;
COMMIT;

-- BLOCK D: READ-ONLY POST-CHECKS. Do not proceed on any mismatch.
SELECT COUNT(*) AS TableCount FROM information_schema.tables
WHERE table_schema = 'wapps_production_v2' AND table_type = 'BASE TABLE';
SELECT etfProviderID, ProviderCode, ProviderName, IsActive, IsRequired, DisplayOrder
FROM `wapps_production_v2`.`etfProviderT` ORDER BY DisplayOrder;
SELECT COUNT(*) AS CredentialRows FROM `wapps_production_v2`.`etfApiTokenT`;
SELECT AppID, AppKey, MinimumPlanID, CostCategory, Active, DevelopmentAvailable
FROM `wapps_production_v2`.`AppT` WHERE AppID = 8;
SHOW CREATE TABLE `wapps_production_v2`.`etfProviderT`;
SHOW CREATE TABLE `wapps_production_v2`.`etfApiTokenT`;
-- Expected: 76 tables, three seed rows, zero credential rows, ETF AppT unchanged.
-- Inspect explicit InnoDB/charset/collation, keys, flags CHECK and both FKs.
-- STOP here. No entitlement activation, merge or deployment authorized by this file.
