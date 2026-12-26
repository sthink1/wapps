# Wonderful Apps — etfService Final Independent Engineering Review

**Date:** December 24, 2026  
**Assignment:** Targeted independent closure of the December 22–23 findings and review of the exact corrected release candidate.  
**Intended placement (owner installation):** `WonderfulAppsRender/review/`  
**Release status:** HOLD pending independent engineering disposition and subsequent owner-controlled release gates.

## 1. Assignment and independence

Both original reviewers (Claude and Codex) are requested to independently assess the corrections, not implement new ones. Use your own original report and addendum, and consider the other review's corresponding findings. Do not treat the development team's test evidence as your own execution. Preserve the original reports, accepted results and deferred findings. Record any new material release blocker, but do not reopen a general Wonderful Apps standards or Stage 6 audit.

The owner has accepted the committed files, including the review and migration evidence, remaining in the public repository. The owner confirms that eg's retained 11 ETF records are test data, not the personal records of a non-test user, and wishes to retain them. The repository-visibility decision is deferred. This resolves that specific owner decision; it is not a general waiver of confidentiality, credential protection, authorization or safe logging. Identify any actual secrets or other unintended sensitive material, without reproducing them.

## 2. Baselines and reviewer-specific access

| Role | Authoritative material and permitted access |
|---|---|
| Claude | Read-only Google Drive, `My Drive/WonderfulAppsRender`. [Active development folder](https://drive.google.com/drive/folders/1osH7zfyd06cZM6Zs8WEWPTJo1o46HEA9); [review folder](https://drive.google.com/drive/folders/1a82IPZj_dTa0_IVMeUzN2F11boxbS-4L). Use the Drive files, source comparisons and SHA-256 evidence. Do not assume access to Windows, GitHub, Render or live databases. |
| Codex | Read-only local VS Code worktree `C:\AppProjectwDB\WonderfulAppsRender` and GitHub `sthink1/wapps`. Production worktree `C:\AppProjectwDB\WonderfulAppsProduction` is protected. Compare the exact committed Git objects, local files and evidence manifests. Do not assume access to Google Drive, Render or live databases. |

- Original production/main baseline: `904fc714f6cdb87f566bd3be5e8324656d98175f`.
- Previously reviewed candidate and earlier accepted staging deployment: `fc3b2ce11fbe740966a5884e00ad43a38e539b8c`.
- Corrected candidate: `a47f4ea92e7666b78f8df8c7fb0b240a06b7cb40` (`a47f4ea`), branch `etfService`.
- Owner's December 24 PowerShell output confirms local HEAD and recorded origin/etfService at this exact SHA and a clean worktree. The coordinator's read-only GitHub comparison confirms the corrected SHA is one commit ahead of fc3b2ce. This is not evidence that the corrected commit is already Live on Render.
- Phase 1/2 and original ST-01–ST-03 acceptance remain historical evidence. CD-01–CD-06 are accepted local correction tests. CD-07 has been committed; it is consolidated evidence, not independent closure.

Claude: check actual Drive files against the final manifests and CD-07 list of 15 corrected paths. Use raw bytes/Drive SHA-256 metadata when available; distinguish missing or inaccessible evidence from a mismatch. Use the stored diffs and verification reports to assess changes. The owner-reported Git identity is contextual evidence only; do not certify local/GitHub equality from Drive alone.

Codex: confirm branch, HEAD, recorded remote refs, clean state and main baseline. With optional Git index writes disabled, use read-only commands such as:

```powershell
$env:GIT_OPTIONAL_LOCKS = '0'
git status --short --branch
git rev-parse HEAD
git rev-parse origin/etfService
git rev-parse origin/main
git diff --name-status fc3b2ce a47f4ea
git diff --no-ext-diff fc3b2ce a47f4ea
git diff --name-status 904fc71 a47f4ea
```

Inspect precise committed blobs and working file SHA-256s. Check GitHub by read-only connector/view if available and distinguish remote state from local tracking refs. Account for approved documentation, review and SQL files in the commit as well as application paths; the owner has accepted their inclusion. If Windows/Git line-ending conversion explains a byte difference, prove the transformation rather than ignoring it. Report unexpected differences and any untracked report as such; do not repair or alter the worktree.

## 3. Required reading

Read the root README.md in your assigned development folder first (not docs/README.md). Follow the required order and identify exact versions in your report:

1. Core Programming Standards v1.0, Detailed Technical Standards v0.4.1, Standards Decision Register v1.0 (installed filenames in standard/).
2. `standard/WA_File_Development_and_Delivery_Process.md`, v1.2, Section B.1 (all five enhanced Standard #1 levels).
3. CLAUDE.md and TechSummary.md, applicable current code and dependent callers.
4. In `review/`:
   - `WA_etfService_Claude_Independent_Engineering_Review_2026-12-22.md`
   - `WA_etfService_Codex_Independent_Engineering_Review_2026-12-22.md`
   - `WA_etfService_Claude_Independent_Engineering_Review_Addendum_2026-12-22.md`
   - `WA_etfService_Codex_Independent_Engineering_Review_Addendum_2026-12-23.md`
   - `WA_etfService_CD07_Consolidated_Acceptance_and_Verification_2026-12-24.md`
   - Original review instructions dated December 22 (historical).
5. Inspect these evidence directories (actual complete files, diffs, reports, checksums, test fixtures and any available ZIPs):
   - `change/WA_etfService_Independent_Review_Correction_2026-12-23/`
   - `change/WA_etfService_CD03_Snapshot_Retry_Correction_2026-12-24/`
   - `change/WA_etfService_CD04_INV01_Inventory_Totals_Correction_2026-12-24/`
   - `change/WA_etfService_Private_Migration_Correction_2026-12-23/`
   - Prior Phase 1/2, UI, and inventory-symbol evidence only where relevant.

The CD-07 report predates the final commit and the owner's public-repository decision. Apply the updated baseline and decision above without rewriting the historical report. The report's 15 corrected paths and 67/67 reported isolated test executions are developer evidence, not your independent results.

## 4. Targeted finding closure — both reviewers

Use actual final source and relevant dependencies. For each finding retain original IDs, severity, prior evidence, exact corrected-file location, new evidence, and disposition (CLOSED, OPEN, or CONDITIONAL with specific unmet criterion). Cite source lines or unambiguous functions/sections, and explain any disagreement.

| Finding | Required examination |
|---|---|
| Claude F-01 / Codex ETF-IR-001 | Database pool saturation on provider rejection. Verify provider calls outside held transaction leases; no nested pool acquisition, bounded parallelism, safe timeout and revision-bound rejection update; inspect rejection/replace races and release of resources. Model or exercise pool sizes 1 and 5 with concurrent definitive rejection and outage. |
| Claude P-01 | Sequence allocation and transaction integrity in ETF, Weights, Activities and Budget. Verify use of existing connection, unique IDs, rollback, concurrent sales and over-sale refusal. Inspect actual CD-03 snapshot retry helper and callers: retry only narrowly qualified ER_CHECKREAD from callback, successful rollback before bounded replay, avoid replay after uncertain commit or unrelated errors, preserve legacy transaction helper and unrelated callers; check replay safety/no duplicate external effects. Preserve CD-01–03 results, including cleanup. |
| F-02 / ETF-IR-002 | Compare and Inventory partial data, per-symbol provider failures/quota/plan denial, Tiingo fallback, correct safe messages; fatal credential errors vs nonfatal data availability; do not cache incomplete results as successful complete responses. Review CD-04-INV-01: N/A row stays visible; subtotal/grand total ignore only unavailable contributions, preserve valid purchase cost/value/gain semantics and percentage denominators, explanatory note, on-screen/print consistency. |
| F-03 / ETF-IR-003 | Compare safe customer-facing errors, no credential/provider payload exposure. |
| F-04 / ETF-IR-004 | Inactive provider with saved key is visible/remove-only; same-user deletion scoped, no cross-user impact; provider restoration and saved readiness. Preserve CD-06 A–F. |
| F-05 / ETF-IR-005 | Premium entitlement sequencing, app display/dev availability, server gates; existing financial records accessible without keys; provider operations blocked unless all active required credentials verified. No production activation before corrected code Live and expressly approved. |
| F-06 / ETF-IR-006 | Editor setting restored to intended main/Drive behavior; determine actual remaining diff. |
| ETF-IR-007 | README/CLAUDE.md/TechSummary.md consistency with corrected implementation; distinguish historical passages. |
| F-07 / residual quota | 60-minute per-user server cache kept by owner decision, key/context isolation and invalidation after credential change, browser coverage, clearing on user/session change, inventory-symbol-only path avoids unnecessary provider calls, bounded work and no incomplete-cache pollution. CD-05 browser request counts are not provider call counts or actual TTL expiry. Preserve residual quota risks; do not redesign. |
| ETF-IR-008 / M-01–03 / ETF-SQL-001–002 | Migration/rollback review and isolated rehearsal below. |
| O-01 | Record owner decision to retain public repository and test-only eg records. Preserve unrelated One Tree findings and all credential/privacy restrictions. |

Also assess the affected credential encryption/key versioning, ownership/AAD, compare/replace/remove, server-only decryption, API error/no-store paths, no key fallback to WA's shared environment provider credentials, and session/user isolation as relevant to corrections. Do not disclose keys, account credentials, or decrypted data. No deliberate request flooding or live provider limit exhaustion.

### Independent tests and evidence

Use isolated scratch locations outside WA directories, synthetic credentials and fixtures, mock provider responses and bounded timeouts. Inspect test scripts before executing; do not load the real .env, connect to real databases/providers or alter WA files. Claude may independently reason or use isolated test capability if available; Codex may perform independent offline code tests with read-only source copied to scratch. Neither must claim test execution if unavailable. Preserve previously accepted tests and only rerun those affected by the corrections or required to substantiate a finding. Use a distinct reproduction or add a meaningful negative/boundary case rather than merely paraphrasing the developer test report.

Document fixture, exact candidate/hash, stimulus, expected and actual result, time/environment and limitations. Distinguish source inspection, simulation, actual MariaDB, real-browser, and owner-reported live evidence. If a necessary facility is unavailable, state precisely what remains instead of silently closing the finding.

## 5. Selective production migration review

Review actual files in `sql/` and associated verification evidence. The schema migration has already been executed and accepted (owner-reported 76 tables and three provider rows); **do not rerun it**. Review source only for compatibility and dependencies.

- `etfServicePhase2_production_schema.sql`
- `etfServicePhase2_production_entitlement.sql`
- `etfService_eg_production_records.sql` (corrected)
- `etfService_eg_production_records_rollback.sql`
- `etfService_production_entitlement_rollback.sql`

The owner intends to retain eg's specific test data (1 category, 5 symbols, 5 activities). Verify the added sequence row, correct key/owner mapping, exact pre/post guards, fully transactional insert, expected sequence value 5 and next normal allocation 6; verify collision refusal, duplicate import refusal, wrong DB/user/sequence refusal, rollback refuses changed/import-dependent records, FK relationships and row counts, no import of encrypted test credentials or other records. Review entitlement activation and rollback guard/affected-row semantics, sequencing and collision/transaction failure behavior. Inspect the latest environment-specific authoritative dumps first if needed; never treat a test dump as evidence of production state. Do not expose dump details.

The developer's logical SQLite tests do not establish MariaDB behavior. Where an isolated disposable MariaDB is available, independently rehearse the exact reviewed SQL using synthetic fixtures derived from the relevant schema, with no real network/database connection, and demonstrate next ID 6, failure atomicity and guarded rollback. Because the SQL targets a production-named schema, execute only in a dedicated disposable database server/process with an unmistakable isolated identity and no WA production/test connection or credentials. Verify isolation before any SQL writes. If no such facility is available, do not substitute a real WA DB or claim rehearsal complete; report the outstanding gate and a narrowly scoped reproducible plan for owner authorization. Do not execute migration or rollback against wapps_test_v2 or wapps_production_v2.

## 6. Standard #1 — independent consolidated verification

Separately disposition each level for the corrected application candidate and migrations as applicable:

1. Complete original-to-final source examination, all hunks/authorizations; identify unexpected changes. Compare the three correction packages in sequence from fc3b2ce and account for final cumulative changes, referencing prior baseline-to-fc3b2ce review.
2. Structural comparisons (JS/HTML/CSS/config/SQL, calls and dependencies), trace any removed/relocated component.
3. Functional impact (including shared allocation and transaction helper, security, UI/report calculations).
4. Independent functional/regression evidence, targeted for corrected findings.
5. Exact final artifact/candidate identity, manifests, per-file verification, archive checks when possible.

State the number of paths compared and what you actually verified. Do not certify zero unexplained differences if material gaps remain. Documentation-only files require appropriate content/diff checks, not unrelated regression testing. Review the actual 15-path union, not a naïve sum of repeated replacements; report separately on SQL files, evidence, and any unexpected branch differences.

## 7. Required independent report and permissions

Prepare a new standalone Markdown report; do not edit or overwrite any prior review, source or evidence.

- Claude: `WA_etfService_Claude_Final_Independent_Engineering_Review_2026-12-24.md`
- Codex: `WA_etfService_Codex_Final_Independent_Engineering_Review_2026-12-24.md`

Include actual date of review if later than the assignment date, reviewer identity/independence, verified authority and candidate, access limits, standards consulted, executive recommendation **PASS / PASS WITH CONDITIONS / FAIL-HOLD**, finding closure table, targeted independent evidence, Standard #1 five-level results, migration/rollback disposition, remaining blocking versus nonblocking conditions, and precise next actions. Do not combine an application release pass with unconditional SQL import approval when rehearsal or safeguards remain outstanding.

The owner previously authorized these independent reviewers to place their own review report in the review folder. Limit that authorization to the single new report only: Claude may deliver it for owner placement in the Google Drive review folder (or save there if the owner explicitly enables that report-only write); Codex may deliver it for owner placement in the local review folder (or save only that report there under the owner's explicit report-only authorization). If permissions prevent report placement, return a downloadable Markdown file for manual installation. Do not modify any other file. No commit, push, fetch/pull, branch change, deployment, Render configuration, environment variable, production/test DB change, or source implementation is authorized. Do not sign off on behalf of the other reviewer.

## 8. Subsequent release gates (not authorized by this brief)

1. Owner/coordinator reconciliation of both independent reports, including any conflicting findings or outstanding rehearsal. Obtain specific correction approval if needed.
2. Confirm corrected exact commit Live on wapps-stage6-test, staging/database identity and focused regression checks for materially changed paths. Prior ST-01–ST-03 acceptance at fc3b2ce remains preserved.
3. Separate owner authorization for merge/deploy: fresh production backup and verify correct production service, separate production encryption key without exposing it, production database identity and prepared schema. Deploy corrected code while retaining old entitlement, then verify exact Live release and health.
4. Separately owner-authorized eg selective import after independent migration review/rehearsal, fresh production preflight, collision/sequence checks, quiesced writes and backup/rollback. Never copy test encrypted API tokens or replace production with the test dump.
5. Separately authorize and execute guarded entitlement activation only after required release checks. Confirm expected row change and targeted production acceptance, retain rollback plan.
6. Only after acceptance and explicit owner decision, close etfService and resume the deferred ServicePlanT / ServicePlanResourceT tracking project. Preserve Stage 6, One Tree, D08 and other previously deferred findings.

An independent PASS is a recommendation, not release or database execution authority.
