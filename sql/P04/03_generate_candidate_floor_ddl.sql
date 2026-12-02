-- OFFLINE read-only. Review output before executing on same isolated instance.
-- For each shared AUTO_INCREMENT, preserve source floor and candidate next value.
SELECT CONCAT('ALTER TABLE `wa_p04_candidate`.`',s.TABLE_NAME,'` AUTO_INCREMENT = ',GREATEST(COALESCE(s.AUTO_INCREMENT,1),COALESCE(c.AUTO_INCREMENT,1)),';') AS ReviewedDDL
FROM information_schema.TABLES s JOIN information_schema.TABLES c ON c.TABLE_NAME=s.TABLE_NAME AND c.TABLE_SCHEMA='wa_p04_candidate'
WHERE s.TABLE_SCHEMA='wa_p04_source' AND s.AUTO_INCREMENT IS NOT NULL AND c.AUTO_INCREMENT IS NOT NULL
  AND c.AUTO_INCREMENT < s.AUTO_INCREMENT ORDER BY s.TABLE_NAME;
