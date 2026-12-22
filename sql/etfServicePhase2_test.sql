-- WA etfService Phase 2; TEST DATABASE ONLY.
-- Execute only with separate owner approval, after confirming the preflight
-- in install/INSTALL.md. MySQL DDL commits implicitly; stop on any error.
-- All object names are explicitly test-qualified, including foreign keys.

CREATE TABLE `wapps_test_v2`.`etfProviderT` (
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

CREATE TABLE `wapps_test_v2`.`etfApiTokenT` (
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
        REFERENCES `wapps_test_v2`.`UsersT` (`UserID`) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT `fk_etfApiToken_provider` FOREIGN KEY (`etfProviderID`)
        REFERENCES `wapps_test_v2`.`etfProviderT` (`etfProviderID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;
INSERT INTO `wapps_test_v2`.`etfProviderT`
    (`etfProviderID`, `ProviderCode`, `ProviderName`, `IsActive`, `IsRequired`, `DisplayOrder`)
VALUES
    (1, 'TIINGO', 'Tiingo', 1, 1, 1),
    (2, 'FINNHUB', 'Finnhub', 1, 1, 2),
    (3, 'MASSIVE', 'Massive', 1, 1, 3);

-- The dump confirms B is Premium cost category; P is not the existing convention.
UPDATE `wapps_test_v2`.`AppT` AS a
JOIN `wapps_test_v2`.`SubscriptionPlanT` AS p
    ON p.PlanID = 2 AND p.PlanName = 'Premium' AND p.PlanLevel = 2 AND p.Active = 1
SET a.MinimumPlanID = p.PlanID, a.CostCategory = 'B', a.DevelopmentAvailable = 1
WHERE a.AppID = 8 AND a.AppKey = 'etf_investing' AND a.MinimumPlanID = 4
    AND a.CostCategory = 'D' AND a.DevelopmentAvailable = 0 AND a.Active = 1;
SELECT ROW_COUNT() AS ETFAppRowsChanged;
COMMIT;

SELECT AppID, AppKey, MinimumPlanID, CostCategory, Active, DevelopmentAvailable
FROM `wapps_test_v2`.`AppT` WHERE AppID=8 AND AppKey='etf_investing';
SELECT etfProviderID, ProviderCode, ProviderName, IsActive, IsRequired, DisplayOrder
FROM `wapps_test_v2`.`etfProviderT` ORDER BY DisplayOrder;
SELECT COUNT(*) AS TableCount FROM information_schema.tables
WHERE table_schema='wapps_test_v2' AND table_type='BASE TABLE';
