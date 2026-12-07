'use strict';

const assert = require('node:assert/strict');
const test = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../services/stage6Environment.js'), 'utf8');
const origin = 'https://wapps-stage6-test.onrender.com';
const staging = {
    WA_ENV: 'staging', NODE_ENV: 'production', DB_HOST: 'morty2.heliohost.org',
    DB_PORT: '3306', DB_SSL: 'required', DB_CONNECTION_LIMIT: '5',
    APP_PUBLIC_ORIGIN: origin, PUBLIC_BASE_URL: origin, WA_ALLOWED_ORIGINS: origin
};
const productionOrigin = 'https://production.example.invalid';
const production = {
    ...staging, WA_ENV: 'production', DB_NAME: 'wapps_production_v2',
    DB_USER: 'wapps_production_v2', WA_PRODUCTION_DB_NAME: 'wapps_production_v2',
    WA_PRODUCTION_DB_USER: 'wapps_production_v2', WA_PRODUCTION_RELEASE_GATE: 'owner-authorized',
    APP_PUBLIC_ORIGIN: productionOrigin, PUBLIC_BASE_URL: productionOrigin,
    WA_ALLOWED_ORIGINS: productionOrigin, WA_PRODUCTION_ORIGIN: productionOrigin
};
function load(env) {
    const module = { exports: {} };
    vm.runInNewContext(source, { module, process: { env }, URL }, { timeout: 3000 });
    return module.exports;
}
function deny(env, reason) {
    assert.throws(() => load(env), { message: reason });
}
for (const db of ['wapps_test', 'wapps_test_v2']) {
    const env = { ...staging, DB_NAME: db, DB_USER: db };
    test(`${db}: approved staging identity and secure cookie`, async () => {
        const instance = load(env);
        assert.equal(instance.current.expectedDatabase, db);
        assert.equal(instance.current.mode, 'staging');
        assert.equal(instance.current.secureCookie, true);
        await instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: db, TimeZone: '+00:00' }]] });
        await assert.rejects(instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: 'wapps_production_v2', TimeZone: '+00:00' }]] }), /DATABASE_OR_TIMEZONE_MISMATCH/);
        await assert.rejects(instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: db, TimeZone: 'SYSTEM' }]] }), /DATABASE_OR_TIMEZONE_MISMATCH/);
    });
    for (const [label, patch, reason] of [
        ['wrong user', { DB_USER: 'wrong' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['wrong host', { DB_HOST: 'wrong.invalid' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['wrong port', { DB_PORT: '3307' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['missing TLS', { DB_SSL: '' }, 'GROUP0D_HELIO_TLS_REQUIRED'],
        ['wrong pool', { DB_CONNECTION_LIMIT: '6' }, 'GROUP0D_HELIO_STAGING_POOL_LIMIT_MUST_BE_FIVE'],
        ['missing pool', { DB_CONNECTION_LIMIT: '' }, 'GROUP0D_HELIO_STAGING_POOL_LIMIT_MUST_BE_FIVE'],
        ['wrong Node mode', { NODE_ENV: 'development' }, 'GROUP0D_STAGING_REQUIRES_NODE_ENV_PRODUCTION'],
        ['wrong allowed origin', { WA_ALLOWED_ORIGINS: 'https://wrong.invalid' }, 'GROUP0D_ALLOWED_ORIGINS_MUST_EQUAL_PUBLIC_ORIGIN'],
        ['wrong base URL', { PUBLIC_BASE_URL: 'https://wrong.invalid' }, 'GROUP0D_STAGING_PUBLIC_BASE_URL_MISMATCH']
    ]) test(`${db}: reject ${label}`, () => deny({ ...env, ...patch }, reason));
}
for (const db of ['wapps_production_v2', 'wapps_production', 'wapps_h109_test', 'wapps_R20_production', 'wapps_unapproved']) {
    test(`staging rejects ${db}`, () => deny({ ...staging, DB_NAME: db, DB_USER: db }, 'GROUP0D_TEST_DATABASE_ONLY'));
}
const localOrigin = 'http://localhost:8080';
const local = {
    ...staging, WA_ENV: 'local', NODE_ENV: 'development',
    APP_PUBLIC_ORIGIN: localOrigin, PUBLIC_BASE_URL: localOrigin,
    WA_ALLOWED_ORIGINS: localOrigin
};
for (const db of ['wapps_test', 'wapps_test_v2']) {
    const env = { ...local, DB_NAME: db, DB_USER: db };
    test(`${db}: approved local identity and localhost cookie`, async () => {
        const instance = load(env);
        assert.equal(instance.current.expectedDatabase, db);
        assert.equal(instance.current.mode, 'local');
        assert.equal(instance.current.publicOrigin, localOrigin);
        assert.equal(instance.current.secureCookie, false);
        await instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: db, TimeZone: '+00:00' }]] });
        await assert.rejects(instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: 'wapps_production_v2', TimeZone: '+00:00' }]] }), /DATABASE_OR_TIMEZONE_MISMATCH/);
        await assert.rejects(instance.verifyDatabaseIdentity({ query: async () => [[{ DatabaseName: db, TimeZone: 'SYSTEM' }]] }), /DATABASE_OR_TIMEZONE_MISMATCH/);
    });
    test(`${db}: local retains existing non-hosted pool policy`, () => {
        assert.equal(load({ ...env, DB_CONNECTION_LIMIT: '10' }).current.expectedDatabase, db);
    });
    for (const [label, patch, reason] of [
        ['wrong user', { DB_USER: 'wrong' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['wrong host', { DB_HOST: 'wrong.invalid' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['wrong port', { DB_PORT: '3307' }, 'GROUP0D_HELIO_TEST_IDENTITY_MISMATCH'],
        ['missing TLS', { DB_SSL: '' }, 'GROUP0D_HELIO_TLS_REQUIRED'],
        ['wrong Node mode', { NODE_ENV: 'production' }, 'GROUP0D_LOCAL_CANNOT_USE_PRODUCTION_NODE_ENV'],
        ['wrong public origin', { APP_PUBLIC_ORIGIN: origin }, 'GROUP0D_LOCAL_ORIGIN_MUST_BE_LOCALHOST_8080'],
        ['wrong allowed origin', { WA_ALLOWED_ORIGINS: origin }, 'GROUP0D_ALLOWED_ORIGINS_MUST_EQUAL_PUBLIC_ORIGIN']
    ]) test(`${db}: local rejects ${label}`, () => deny({ ...env, ...patch }, reason));
}
for (const db of ['wapps_production_v2', 'wapps_production', 'wapps_h109_test', 'wapps_R20_production', 'wapps_unapproved']) {
    test(`local rejects ${db}`, () => deny({ ...local, DB_NAME: db, DB_USER: db }, 'GROUP0D_TEST_DATABASE_ONLY'));
}
for (const env of [local, staging]) {
    test(`${env.WA_ENV}: production identity remains rejected even with copied release settings`, () => {
        deny({ ...production, ...env, DB_NAME: 'wapps_production_v2', DB_USER: 'wapps_production_v2' }, 'GROUP0D_TEST_DATABASE_ONLY');
    });
}
test('production accepts approved production_v2', () => assert.equal(load(production).current.expectedDatabase, 'wapps_production_v2'));
test('production requires existing release gate', () => deny({ ...production, WA_PRODUCTION_RELEASE_GATE: '' }, 'WA_PRODUCTION_RELEASE_NOT_AUTHORIZED'));
for (const field of ['DB_NAME', 'DB_USER']) {
    test(`production rejects test_v2 ${field}`, () => deny({ ...production, [field]: 'wapps_test_v2', [field === 'DB_NAME' ? 'WA_PRODUCTION_DB_NAME' : 'WA_PRODUCTION_DB_USER']: 'wapps_test_v2' }, 'WA_PRODUCTION_DB_IDENTITY_NOT_APPROVED'));
}
