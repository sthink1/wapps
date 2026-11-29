# Step B independent test evidence — November 27, 2026

Environment: Linux container, Node.js v22.16.0. No Windows PowerShell or MariaDB 12.3.4 server available here. No production or staging queries, no local owner-machine execution, no browser execution. These are build-time checks only.

- Exact schema extraction comparison against both authoritative dumps: PASS (66 CREATE + 164 ALTER; 74 CREATE + 178 ALTER).
- Exact original-to-final diff generation and final SHA-256 verification for the three new adapted rehearsal scripts: PASS. Originals are from the accepted N06–N08 delivery; none are being replaced.
- Node syntax checks: PASS, rehearse.cjs, launch.cjs, network-guards.cjs and offline-test.cjs.
- Offline static/unit checks: PASS, 10/10 (actual output below).

```
PASS 66 source, 74 target, 75 distinct, 65 common
PASS 63 explicit copy mappings; only two excluded shared tables
PASS 17 unique synthetic IDs; 10 updates, two inserts, five preserve
PASS approved charter/61 entitlement and dswim/55 trial
PASS unchanged recovery baseline classified cleanly
PASS representative weight and session changes allowed in bounded replay
PASS subscription and privacy mutations block bounded recovery
PASS same row count does not hide changed contents
PASS schema files contain no exported data statements
PASS embedded verifier hash matches delivered file
10/10 independent static/unit checks PASS (no database or WA startup).
```

## Outstanding validation

Windows scripts, new instance initialization, live MariaDB schema import, fixture inserts, foreign keys, transformations, recovery merge, application startup and all real-browser/TNNA API acceptance remain unexecuted. The recovery classifier is unit-tested; the SQL transaction and actual replay are not. Exact production backup/restore, genuine logical relationships and all-table nonempty data coverage, hosted security headers and TLS, and complete rollback of arbitrary post-cutover changes remain separate release gates. An additional MariaDB process, not a change to the existing service, is the chosen isolation design; this needs local verification. A failed setup or migration may leave a disposable partial schema; do not rerun automatically. No readiness or production approval inferred.
