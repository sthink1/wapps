# Group B — install and acceptance

Scope: four replacements only; no schema changes, production credentials, or deployment. Owner approved Group B.

Install first into the intended development/test working tree (WonderfulAppsRender), after comparing SHA-256 originals against that tree; the package baseline is WonderfulAppsProduction. If any baseline differs, do not overwrite it; reconcile that file first. Do not install directly on main/production or deploy without separate authorization. Keep owner `_COPY` backups outside active source or in your recovery location.

## Replacement paths

- REPLACE `services/stage6Environment.js`
- REPLACE `tests/p01.migration-environment.offline.test.js`
- REPLACE `tests/r20.environment-compatibility.offline.test.js`
- REPLACE `tests/r20.db-connection.offline.test.js`

Copy the named install/change evidence folders if desired; they are uniquely named to preserve prior evidence. No other files need installation.

## Local acceptance (one offline command from project root)

```powershell
node --test tests/p01.migration-environment.offline.test.js tests/r20.environment-compatibility.offline.test.js tests/r20.db-connection.offline.test.js
```

Expected: all three files pass. These use VM/stub inputs, no live DB. Run with project Node version. No server start, broad regression or database queries required for this local acceptance. No commit, merge or deployment implied. Verify deployment configuration and existing environment restrictions before any separately approved release.

## Rollback

Restore all four exact pre-install files together from your backups; do not revert only the guard while leaving changed tests. A rollback restores the previous production-as-test allowance; do not use it for ordinary tests. No database rollback needed.

## Limits

The obsolete root test-config.js Johnny fixture is outside this agreed four-file scope. Legacy test identities remain supported intentionally. This guard is not a substitute for isolated database grants, distinct credentials, or safe handling of copied production data. The actual live environment was not accessed.
