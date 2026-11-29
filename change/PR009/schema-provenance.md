# Authoritative schema provenance

Read-only November 27 snapshots (owner confirmed no activity since dumps):

- `wappsHelioProductionDump.sql`: SHA-256 `0baba6ca68a2ea941fb590c9a7f4a2c8e998d0eabfcf574e71afd695c531fcff` — 66 CREATE TABLE, 164 ALTER TABLE.
- `wappsHelioTestDump.sql`: SHA-256 `fc852ac30c7289b2b9dff803b0d90d36277bfd44124694b03e6410b0b82f4154` — 74 CREATE TABLE, 178 ALTER TABLE.

All CREATE and ALTER statements extracted verbatim in original ordering (CREATE group then ALTER group); added only session timezone/character-set initialization and explanatory comment. No INSERT or exported row statements, real account credentials or hosted secrets. All 75 distinct table names match the approved M02 matrix. Explicit mapping for 63 shared copy tables; LoginVerificationT and FTPrivacyUnlockT initialized empty, nine new security tables initialized by policy, retired grant absent in target. Copy uses explicit source-column mapping with FK dependency ordering and no FOREIGN_KEY_CHECKS bypass. Destination auto-increment floors are raised before DML, checked against source and largest migrated ID. Recovery separately maintains applicable candidate floors. No production source mutation.

Reference-data recheck: AppT, SystemSettingsT, SubscriptionPlanT, ConsentTextVersionsT and TNNAVersionT exported INSERT statements match across both snapshots. PromoCodeT differs: code ID2 production Uses=2 vs staging Uses=3; ID1 usage=4 both. Preserve production usage counts and codes, not staging test usage. Actual code strings omitted. Recheck references and all genuine data at final cutover. Fixture contains authored synthetic reference rows and matching numeric plan IDs, not actual dumped data.

Consulted root README and approved file development process, standards and register, CLAUDE/TechSummary, November 19 transition plan, November 22 migration reconciliation, November 26 PR010 acceptance plan, approved M02 and November 27 decisions. GitHub main and reviseLogIn verified respectively at d92ef54428f3d6cea6e4b28eaa5237a53c3b913e and 927bb3330218f4a5c763e827796e331ef4cfe1db. Lock blob identical bba92e54cd13462e2a17d307d8afa1c04c8a98bc. Existing WA files remain read-only.
