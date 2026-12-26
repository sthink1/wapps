# Wonderful Apps etfService — FC-03 Inventory supplement independent review

**December 25, 2026 · Codex, independent reviewer · PASS WITH CONDITIONS**

**Inventory Reconciliation Option A is CLOSED for the reviewed local installation. FR-01 and FR-02 remain CLOSED.** I found no new material blocker in the correction. I recommend advancing to the separately authorized FC-04 staging gate. Production release remains on hold through FC-04, FC-05 and the production approvals below.

## Candidate and provenance

I consulted README §0, the local AGENTS.md, both FC-03 briefs, the approved Core v1.0 and Detailed v0.4.1 (November 12 approval despite the historical filenames), Decision Register v1.0, Delivery Process v1.2 §B.1 (December 10 approval), applicable CLAUDE.md and TechSummary.md guidance, Stage 6 and CD-07 records, both prior FC-03 reports and the Inventory evidence directory. The principal requirements are CS-01/02/06/07/11/12, WA-PRESERVE-001, WA-FORMAT-001, WA-FRONT-001, WA-DATA-001, WA-REVIEW-001 and D13/D14.

The local `WonderfulAppsRender` worktree is on `etfService`. HEAD and the local `origin/etfService` ref are both `a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40`. Local `main` is `904fc714f6cdb87f566bd3be5e8324656d98175f`. Four tracked files form the unstaged December 25 overlays. The worktree also contains untracked evidence, reviews and owner backups. I relied on exact local files and local Git objects. Synchronization to the active Drive authority is owner-reported. Earlier staging acceptance remains tied to `fc3b2ce`.

| Revised path | Exact original SHA-256 | Installed SHA-256 |
|---|---|---|
| `httpdocs/etfActivity.html` | `c62b92be52a321de03deafdc22f3193ebb93b0b3d4ca700d8aaa11fb04225094` | `ba4df3d329166030c28d11019403f2801cf39ee3ea3cab484d3e9880e08343d5` |
| `install/INSTALL.md` | `b82a2fc8dbf52f2a1320e10af0888f5209a1afc5008c53cc606ed74c347032e8` | `7e0bb915dadf0731470131322c464f881f2c3a907b3cb33954e475b86afc0a4e` |

| Prior FC-03 file | Verified unchanged raw SHA-256 |
|---|---|
| `routes/etf.js` | `5238a18d338eb5c1222b678ab2d201c48de2878f6d787cc2497367286a9eabd1` |
| `httpdocs/etfCompare.html` | `a53f1546406f2793859744fdb0cd4b95bb473473594511e0214e652e947a7084` |
| `utils.js` | `cfec2b647d2e84a1c2151dfe7b19cf2b4ad9abfe9940b0a7677b255b4cfc0556` |
| `dbConnection.js` | `461437971246d0c9c32d8d0e314e62df5d367978c59a17261931a07c1cdcfe60` |

## Option A accounting and scope

The local Inventory blobs at `2bc3def`, `904fc71` and `fc3b2ce` are identical. After CRLF-to-LF normalization, the reconstructed CD-04-INV-01 baseline differs from that historical file only in `loadInventory`. The installed correction starts from that exact December 24 baseline and supersedes its partial-total policy.

The six Inventory hunks change the provider warning to neutral language, replace partial-valued performance accumulators with completeness flags, check each holding for finite numeric valuation fields, derive category change and percent from displayed cents, propagate completeness and raw sums to the grand scope, and gate grand reporting with a reason-neutral note. Alignment changes are confined to the revised declarations. The one installer hunk prepends the new scope, verification, acceptance and rollback instructions.

All holdings and their recorded costs are retained. One unavailable or invalid valuation suppresses market value, change and percentage for its category and the grand total. Other complete categories still reconcile. The report rounds scope cost and value with its existing display formatter, computes change in cents, then computes percentage using displayed cost. A zero displayed cost yields N/A for percentage. A finite zero valuation is accepted by the renderer. Grand sums use unrounded inputs, so separately rounded categories can differ by rounding from the grand display. An existing partial flag can show a notice even when fallback produced complete valid prices. Unknown aggregate performance uses neutral styling.

I traced the unchanged authenticated Inventory GET and average-cost calculation in `routes/etf.js`. The route calculates inventory cost, total value and change numerically and emits null price/value/change when no quote is available. The renderer also rejects nonfinite and nonnumeric fields for aggregate completeness. The original grouping, escaped row text, row calculations, initial load, refresh, empty/error paths and Print control are preserved. The correction adds zero requests and leaves the route, provider fallback, auth, DB and other reports intact.

## Strengthened Standard #1 (§B.1)

| Level | Independent result |
|---|---|
| 1. Complete comparison | **PASS.** Reconstructed both exact originals by reversing the seven delivered hunks and reproduced both exact installed files forward. Inventory original matches the local owner backup byte-for-byte and local HEAD after CRLF-to-LF normalization. The cumulative installer preserves the exact FR-01/FR-02 installer as a suffix. Reversing its earlier patch also recovers the exact CD-04 installer, which matches Git after normalization. Reviewed both per-file reports and all changed lines. Zero unexplained differences. |
| 2. Structure and dependencies | **PASS.** Independently ran the structural fixture. All 316 markup events, 48 IDs, 35 handlers and 30 named functions matched. All bytes outside `loadInventory`, including print CSS, external scripts and control markup, matched. The holding-row template is unchanged and the inline script passed syntax validation. Operational checks are N/A for the documentation-only installer. |
| 3. Functional impact | **PASS.** Full-cost reporting, price completeness, cent reconciliation and neutral messaging implement the approved Option A. Numeric totals change only as required by the new policy and rounding. Installation documentation preserves the prior instructions and provides scoped rollback. |
| 4. Functional evidence | **PASS-BOUNDED.** Ran `node --test inventory.test.cjs` on Node 24.22.1 and `python -B structure.py` from the disposable harness with exact final and reconstructed original files selected by `WA_INVFINAL_ROOT` and `WA_INVFINAL_ORIGINAL`. All 18 synthetic tests passed. They exercised complete, mixed and missing prices, order independence, malformed quote fields, zero cost/value, sub-cent amounts, fallback, empty/error, refresh and print invocation. These are independent reruns of the supplied developer fixtures, using mock DOM/fetch and stubbed print. Runtime testing is N/A for the installer. |
| 5. Final artifacts | **PASS for installed files and manifests.** Verified both installed hashes, all 13 Inventory package manifest entries and all 18 earlier FR package entries with the prior installer reconstructed. The Inventory ZIP was unavailable in the checked local locations. Its developer-reported 14 members and SHA-256 `14c6715f5a578673d60693860a1a7550a1de3c33513d308bdc771b288140e70f` remain developer evidence. Verify that archive if used for another installation. |

The owner accepted INV-A–C using localhost browser and print evidence. The recorded PDF shows China cost **$4,920.81** with N/A performance, MagSeven cost **$9,350.71**, value **$9,340.64**, change **−$10.07** and **−0.11%**, and grand cost **$14,271.52** with N/A performance. The individual unavailable holding and explanatory notice were included. I relied on the brief’s record for the PDF and DB postcheck. A fully priced grand total is covered by the isolated test. The owner accepted and deferred the header/footer-only second page observation.

## Preserved findings and remaining release conditions

Both existing FR-01/FR-02 reviews record closure. No regression from this Inventory-only change warrants repeating FC-01 or FC-02. FC-01 retains its actual MariaDB result and the reduced-schema qualification about the fixture-specific duplicate key. Its modeled connection failures remain separate. Preserve Phase 1/2, D01–D07, UI-03, inventory-symbols, CD-01–CD-07, ST-01–ST-03, prior independent dispositions, accepted production schema and SQL/rollback rehearsals within their recorded bounds. CD-04 historical results are preserved with its prior partial-total policy superseded by Option A. Retain the existing browser, cache and quota limits and the deferred lower-membership live denial.

1. **FC-04 and FC-05.** Reconcile both independent Inventory dispositions and owner acceptance. With separate owner authorization, commit only the verified candidate and confirm the exact commit is Live on `wapps-stage6-test`, with the intended environment and `wapps_test_v2`. Confirm the browser receives the corrected Inventory and Compare pages and perform the agreed focused checks. Exclude the two untracked HTML backups under the static web root, `routes/etf_COPY.js`, diagnostics, secrets and unintended review material from publication. Record consolidated acceptance in FC-05.
2. **Production code.** Require separate owner merge/deploy approval, a fresh verified backup, correct production service/origin and database identity, prepared schema and separate production encryption key. Preserve accepted schema preparation. Verify the exact corrected code Live and focused service health with Diamond still in force.
3. **Optional selective import.** Under separate approval, preserve only the previously approved 11 business records plus required sequence state. The later China test fixture is outside that set. Require fresh database/user identity, ID collision and sequence preflight, quiesced writes, exact postchecks and guarded rollback. Exclude test credentials and whole-dump replacement.
4. **Premium activation.** Require separate owner authorization after the corrected code is verified Live and any authorized import is handled. Verify one affected row, the exact entitlement state and focused access checks. Revert entitlement before or with restoration of old code.

The only project write was this new report. The temporary copies were removed. Application files, Git state, databases, providers and hosted services were untouched. This report grants no authorization for commit, deployment, production SQL, entitlement activation or merge.
