'use strict';
// Stage 6 environment identity contract: local, staging, and explicitly gated production.
const TEST_DB = 'sql5838929';
const HELIO_TEST_DB = 'wapps_test';
// Owner-approved Morty2 databases for local development and hosted staging.
const HELIO_DEVELOPMENT_DATABASES = new Set([HELIO_TEST_DB, 'wapps_production_v2', 'wapps_test_v2']);
const HELIO_HOST = 'morty2.heliohost.org';
const VALID_MODES = new Set(['local', 'staging', 'production']);
const LEGACY_CORS_ORIGINS = Object.freeze(['http://localhost', 'http://localhost:8080', 'https://localhost', 'capacitor://localhost', 'https://wapps.helioho.st', 'https://wapps-ypez.onrender.com']);
function config(env=process.env) {
  const mode = env.WA_ENV;
  if (!VALID_MODES.has(mode)) throw new Error('WA_ENV_MODE_NOT_APPROVED');
  const helioTest = HELIO_DEVELOPMENT_DATABASES.has(env.DB_NAME);
  if (mode !== 'production' && env.DB_NAME !== TEST_DB && !helioTest) throw new Error('GROUP0D_TEST_DATABASE_ONLY');
  if (mode !== 'production' && helioTest && (env.DB_HOST !== HELIO_HOST || String(env.DB_PORT) !== '3306' || env.DB_USER !== env.DB_NAME)) {
    throw new Error('GROUP0D_HELIO_TEST_IDENTITY_MISMATCH');
  }
  if (mode !== 'production' && helioTest && env.DB_SSL !== 'required') throw new Error('GROUP0D_HELIO_TLS_REQUIRED');
  if (mode === 'staging' && env.NODE_ENV !== 'production') throw new Error('GROUP0D_STAGING_REQUIRES_NODE_ENV_PRODUCTION');
  if (mode === 'local' && env.NODE_ENV === 'production') throw new Error('GROUP0D_LOCAL_CANNOT_USE_PRODUCTION_NODE_ENV');
  // No production identity is compiled into this test-branch proposal.
  // Final candidate database, user, and origin are separately owner-approved
  // deployment values; the explicit release gate must remain unset in staging.
  if (mode === 'production') {
    if (env.WA_PRODUCTION_RELEASE_GATE !== 'owner-authorized') throw new Error('WA_PRODUCTION_RELEASE_NOT_AUTHORIZED');
    if (env.NODE_ENV !== 'production') throw new Error('WA_PRODUCTION_NODE_ENV_REQUIRED');
    if (env.DB_HOST !== HELIO_HOST || String(env.DB_PORT) !== '3306') throw new Error('WA_PRODUCTION_DB_ENDPOINT_MISMATCH');
    const approvedName = String(env.WA_PRODUCTION_DB_NAME || '');
    const approvedUser = String(env.WA_PRODUCTION_DB_USER || '');
    if (!/^wapps_[a-z0-9_]+$/.test(approvedName) ||
        ['wapps_test', 'wapps_test_v2', 'wapps_production', 'wapps_h109_test', 'wapps_r20_production'].includes(approvedName) ||
        !/^wapps_[a-z0-9_]+$/.test(approvedUser) ||
        ['wapps_test', 'wapps_test_v2', 'wapps_production', 'wapps_h109_test', 'wapps_r20_production'].includes(approvedUser) ||
        env.DB_NAME !== approvedName || env.DB_USER !== approvedUser) {
      throw new Error('WA_PRODUCTION_DB_IDENTITY_NOT_APPROVED');
    }
    if (env.DB_SSL !== 'required') throw new Error('WA_PRODUCTION_DB_TLS_REQUIRED');
    const poolLimit = Number(env.DB_CONNECTION_LIMIT);
    if (!Number.isSafeInteger(poolLimit) || poolLimit < 1 || poolLimit > 5) throw new Error('WA_PRODUCTION_POOL_LIMIT_NOT_APPROVED');
  }

  const publicOrigin = String(env.APP_PUBLIC_ORIGIN || '');
  let url;
  try { url = new URL(publicOrigin); } catch (_) { throw new Error('GROUP0D_INVALID_PUBLIC_ORIGIN'); }
  if (url.origin !== publicOrigin || url.username || url.password || url.pathname !== '/' || url.search || url.hash) {
    throw new Error('GROUP0D_PUBLIC_ORIGIN_MUST_BE_EXACT_ORIGIN');
  }
  if (mode === 'local' && publicOrigin !== 'http://localhost:8080') throw new Error('GROUP0D_LOCAL_ORIGIN_MUST_BE_LOCALHOST_8080');
  if (mode === 'staging' && (url.protocol !== 'https:' || url.hostname === 'localhost' || url.hostname === '127.0.0.1')) {
    throw new Error('GROUP0D_STAGING_REQUIRES_HOSTED_HTTPS_ORIGIN');
  }
  if (mode === 'staging' && publicOrigin !== 'https://wapps-stage6-test.onrender.com') throw new Error('GROUP0D_STAGING_ORIGIN_MUST_BE_STAGE6_TEST');
  if (mode === 'production') {
    const approvedOrigin = String(env.WA_PRODUCTION_ORIGIN || '');
    if (url.protocol !== 'https:' || !approvedOrigin || publicOrigin !== approvedOrigin ||
        ['wapps-stage6-test.onrender.com', 'localhost', '127.0.0.1'].includes(url.hostname) ||
        env.PUBLIC_BASE_URL !== publicOrigin) throw new Error('WA_PRODUCTION_ORIGIN_NOT_APPROVED');
  }
  if (mode === 'staging' && env.PUBLIC_BASE_URL !== publicOrigin) throw new Error('GROUP0D_STAGING_PUBLIC_BASE_URL_MISMATCH');
  if (mode === 'staging' && helioTest && Number(env.DB_CONNECTION_LIMIT) !== 5) throw new Error('GROUP0D_HELIO_STAGING_POOL_LIMIT_MUST_BE_FIVE');
  const allowedOrigins = (env.WA_ALLOWED_ORIGINS || '').split(',').map(s=>s.trim()).filter(Boolean);
  if (allowedOrigins.length !== 1 || allowedOrigins[0] !== publicOrigin) throw new Error('GROUP0D_ALLOWED_ORIGINS_MUST_EQUAL_PUBLIC_ORIGIN');
  return Object.freeze({mode, expectedDatabase: env.DB_NAME, publicOrigin, allowedOrigins:Object.freeze(allowedOrigins), secureCookie:mode==='staging'||mode==='production'});
}
// Fail before user routers, pool creation, or background jobs start.
const current = config();
async function verifyDatabaseIdentity(pool) {
  const [rows] = await pool.query('SELECT DATABASE() AS DatabaseName, @@session.time_zone AS TimeZone');
  if (rows.length !== 1 || rows[0].DatabaseName !== current.expectedDatabase || rows[0].TimeZone !== '+00:00') {
    throw new Error('GROUP0D_CONNECTED_DATABASE_OR_TIMEZONE_MISMATCH');
  }
  return rows[0];
}
module.exports={config,current,verifyDatabaseIdentity,LEGACY_CORS_ORIGINS};
