# Independent verification evidence — N06–N08

Environment: Linux container, Node.js v22.16.0. This is not Windows/Node 24 acceptance.

| Examination | Result |
|---|---|
| Original launcher SHA-256 from earlier ZIP | Verified |
| Unified diff replay vs final bytes | PASS |
| 27 environment values and retained OS allowlist | PASS, unchanged |
| Verifier hash embedded in launcher | PASS |
| Syntax: launch.cjs, network-guards.cjs, test fixture | PASS, 3/3 |
| Wrong OS/runtime launcher invocation | Refused before application startup |
| Six negative TCP/listener assertions | PASS |
| Four ordinary subprocess/DNS denial assertions | PASS |
| Permitted DB connect argument delegation (stub, no actual DB) | PASS |
| Listener argument forced to 8080/127.0.0.1, real loopback fixture on ephemeral test port | PASS |
| HTTP fixture CSP, no-referrer and DNS prefetch off headers | PASS |
| Actual Windows PowerShell verifier and UAC | Not executed |
| Real WA startup and local DB authentication with revised guards | Pending |
| Actual browser CSP enforcement and CDN loads | Pending |
| Inbound remote-device test | Not executed |

Fixture output: `PASS: six negative connection/listener assertions; four child/DNS denials; permitted DB argument delegation; actual loopback fixture; three response headers.`

Two development fixture issues were resolved: container port 8080 was occupied, so the fixture verifies the passed 8080/loopback arguments and maps only the test socket to an ephemeral port. Initial blanket DNS denial blocked Node's own literal listener lookup; the final guard permits the literal 127.0.0.1 lookup and denies other names. Final fixture passed. No actual external connections were made by the fixture. No claim of full isolation, real browser acceptance or production readiness. Earlier owner N01–N05 and D05-A accepted results remain unchanged.
