# Wonderful Apps (WA)

**Project:** Wonderful Apps  
**Repository:** `sthink1/wapps`  
**Documentation entry point:** root `README.md`  
**Standards decision date:** November 12, 2026  
**Status:** Production deployed; ongoing development, deferred findings and release-evidence reconciliation remain separate.  
**Current priority:** Production documentation cleanup and efficient, risk-based development; preserve prior accepted results. The November 16 readiness ceiling remains a historical approved planning constraint, not a new budget.

## 0. MANDATORY — Read before any Wonderful Apps development or review

**Every programmer, AI coding assistant, design engineer and reviewer MUST consult the approved WA programming standards before proposing or implementing any change.** Opening a repository or project file does not, by itself, prove that an assistant has read the instructions. Explicitly confirm the documents and versions reviewed in each change proposal.

### Required reading order

1. **`standard/WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md`** — Twelve daily Core Standards. The owner approved the Step 2 approach and content; verify that this particular file has been installed and designated effective before treating its filename as authoritative.
2. **`standard/WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md`** — Detailed technical requirements, contracts, annexes, tests and exceptions. Verify installed name, latest approved version and effective date before use.
3. **`standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md`** — Owner-approved decisions D01–D14. Later approved clarifications, including full Family Tree administrator privileges and mandatory code comparisons, must be consulted alongside the register until formally incorporated.
4. **[`standard/WA_File_Development_and_Delivery_Process.md`](standard/WA_File_Development_and_Delivery_Process.md)** — Approved A → B → C → D workflow (November 19, 2026), including dump-first database review, exact deliverable comparisons, owner installation and targeted acceptance. Version 1.2, §3 B.1 records the December 10, 2026 Standard #1 enhanced functional-preservation verification requirements.
5. **`CLAUDE.md` and `TechSummary.md`** — Project-specific architecture and established coding instructions. Record and resolve any conflicts with approved standards; do not silently rely on outdated administrator wording.
6. **Current authoritative project files and applicable `docs/` testing records** — Inspect the exact files, dependencies and baseline relevant to the requested task.

> **Primary rule — preserve existing functionality and appearance.** Do not change existing behavior, calculations, permissions, navigation, appearance, layout, or data handling except as specifically authorized by the project owner. Necessary changes outside the approved scope require separate approval.

**Mandatory Standard #1 verification:** Follow [Step B.1 of the File Development and Delivery Process](standard/WA_File_Development_and_Delivery_Process.md#b1--standard-1-functional-preservation-verification-approved-december-10-2026) for every revised file affecting WA functionality or appearance. Examine and justify every original-to-final difference, compare applicable structures (including embedded HTML, CSS and JavaScript), evaluate functional impact, independently test affected behavior and verify the exact packaged files. Zero unexplained differences are permitted. Ordinary documentation is excluded from enhanced structural/functional regression testing but retains the existing content, diff, verification-report and checksum requirements.

### Risk-based work and time management

The November 16, 2026 readiness priority and 40-hour planning ceiling applied to the prioritized production-readiness effort; preserve its accepted results and unresolved findings. Do not reopen the comprehensive 124-finding correction program. The production release has since occurred; a deployed commit is not proof of full acceptance or security conformance. Material blockers require evidence-backed disposition and explicit owner approval; preserve the independent-review requirement for affected release decisions.

For current work, verify agreed acceptance criteria, combine related checks, and stop once sufficient evidence exists. Do not repeat accepted tests without a specific regression reason. Routine operations require proportionate outcome checks, not exhaustive validation. Documentation-only changes require document/diff verification, not application regression testing. Keep essential security, privacy, integrity and production safeguards; stop and seek owner reassessment if a critical blocker cannot be resolved within an agreed budget. The prior R16-75 T09/T10 continuation instruction is historical; consult later evidence before selecting any remaining test.

### Mandatory change package and approval gate

For **every revised existing file**, before submitting for approval:

- Identify the authoritative original file and its exact version/hash, and the authorization for the requested change.
- Deliver the **complete** revised file, a complete **original-versus-final unified `.diff`**, and a separate **`.md` change-verification report** accounting for every substantive and formatting difference, even for a one-line change.
- Record and verify the **SHA-256 checksum of the exact final file delivered**. Reconcile any changes to the authoritative original occurring after the baseline was captured.
- Analyze callers, dependencies, shared code, data behavior and appearance; document relevant tests, results, evidence, unresolved risks and rollback/install instructions.
- Obtain explicit owner approval **before installation or execution of changes**. No report or draft is self-authorizing.

**All new source files must be pretty formatted, consistently indented and human-readable.** Revised files must preserve or improve readable formatting without unapproved behavioral changes. Existing whole-file HTML formatting requirements remain applicable; disclose and separately review formatting-only differences when combined with functional changes. Do not submit minified source as the authoritative editable version.

### Authority and read-only operating restrictions

- **One repository, two working folders, one active development authority.** The authoritative WA source is Google Drive `My Drive/WonderfulAppProduction` when `main` is the only active project branch, or `My Drive/WonderfulAppsRender` when a temporary development branch is active. There is exactly one active development authority at a time; confirm the branch, commit and uncommitted candidate changes before use. The production snapshot is a preserved baseline during development, not a second routine development destination. Urgent production work requires separate owner authorization. The folder `standard/` contains standards, decisions and historical audits. Filenames ending in `DRAFT` or `PROPOSAL` must not be mistaken for an effective installation merely because present.
- **ChatGPT and design engineers use Google Drive, GitHub and local WA project files strictly read-only.** Do not edit, create, overwrite, move, rename, delete, commit, push, merge or deploy project contents. Proposals must be separate downloadable files for **manual installation by the owner**.
- No changes to production, staging, Render, databases, credentials, `main`, or native devices without separate, explicit authorization.
- For source conflicts or uncertain policy applicability, identify the conflict and seek an owner decision. Do not resolve a conflict by assuming that newer timestamps imply authority.
- Independent implementation review remains required where applicable under the approved release standards; do not infer that historical review findings were resolved by deployment. Standards approval, file preparation, and bounded test passes do **not** establish implementation conformance.

### AI coding assistant discovery

This README is the **human entrypoint** and must be referenced from tool-specific project instruction files when supported. `CLAUDE.md`, GitHub Copilot instruction files (for example `.github/copilot-instructions.md`), and an `AGENTS.md` file may help compatible tools discover this README and the standards. **Do not assume any tool automatically reads all of them.** Each agent must verify its own instruction-loading behavior and explicitly acknowledge the standards reviewed before work. Creating or revising any AI-instruction file is a **separate approved change**, with an original-to-final comparison if that file already exists.

## 1. Overview

Wonderful Apps is a collection of browser-based applications built on a shared Node.js/Express backend, a MySQL-compatible database, and common authentication and subscription/entitlement controls. The browser interface is written in HTML, CSS, and JavaScript and includes Progressive Web App (PWA) resources.

Principal functional areas represented in the project include:

- Weight and activity tracking
- Interest earned records and calculations
- ETF research, comparisons, and investment activity tracking
- Budget management
- Family Tree, family networking, privacy, and related person/relationship workflows
- Property information, geolocation, amortization, and utility pages
- Notifications, consent preferences, subscriptions, usage tracking, and contact/email features
- Town Notice and its related **Town Notice Native App (TNNA)** Android project

A file's presence does not necessarily mean its functionality is approved for production or that every planned workflow is complete. Consult the current source and the relevant module documentation when determining release status.

## 2. Technology and architecture

| Layer | Implementation |
| --- | --- |
| Browser/PWA | HTML, CSS, vanilla JavaScript, service worker, web manifest |
| Application server | Node.js, Express |
| Authentication | JWT-based access, browser session/refresh services, bcrypt, authorization middleware |
| Persistence | MySQL-compatible database through `mysql2` |
| Email | Resend integration |
| Images/files | S3-compatible object storage integration through `r2Storage.js` where applicable |
| Logging | Morgan and Winston |
| Android | TNNA, a separate Capacitor/Android subproject |

`server.js` mounts application routes and static content. `dbConnection.js` owns the database connection pool. Server-side access controls are implemented in the route and middleware layers; client-side button visibility alone is not an authorization control.

This README is an orientation and standards-discovery document, not a substitute for the complete architecture description in [`TechSummary.md`](TechSummary.md) or project-specific guidance in [`CLAUDE.md`](CLAUDE.md).

## 3. Project directory guide

```text
WonderfulAppProduction/
├── README.md                  # Required project entry point
├── standard/                  # Approved standards, decisions, drafts and review history
├── server.js                  # Express application and route mounting
├── dbConnection.js            # MySQL pool and connection checks
├── routes/                    # Application API endpoints
├── services/                  # Sessions, environment validation, business services
├── middleware/                # Authentication, access and request middleware
├── httpdocs/                  # Browser pages, JS/CSS, PWA assets
├── tests/                     # Automated and controlled test scripts
├── docs/                      # Requirements, plans, acceptance and module documentation
├── sql/                       # SQL resources
├── TNNA/                      # Capacitor/Android project (managed separately)
├── change/                    # Current change verification and checksums
├── install/                   # Current installation instructions
├── logs/                      # Runtime log output; treat as sensitive
├── package.json
├── package-lock.json
├── .node-version
├── .gitignore
├── TechSummary.md
└── CLAUDE.md
```

Historical evidence removed during the December 7, 2026 production cleanup is preserved in [My Drive/WonderfulAppProductionArchive](https://drive.google.com/drive/folders/18THF2fISMMkeIhHQPOvxuUcXEiuO4Zu1?usp=sharing), a separate read-only historical/recovery reference, not current source authority. Use the active project first; resolve historical paths within the archive when needed. Do not copy archived source, tests or configuration into the active project without owner approval.

**Important:** [`docs/README.md`](docs/README.md) is a *Family Tree-specific* document, not the root Wonderful Apps README; do not replace it with this file.

## 4. Branches and environments — December 23, 2026 checkpoint

| Item | Production | Development/test |
|---|---|---|
| Local folder under `C:/AppProjectwDB/` | `WonderfulAppsProduction` (primary `.git` directory) | `WonderfulAppsRender` (linked `.git` file) |
| Google Drive reference under My Drive | `WonderfulAppProduction` (singular App) | `WonderfulAppsRender` |
| Active development authority | Only between projects | Only while a project branch is active (current) |
| Git branch | `main` (sole permanent branch) | `etfService` (temporary project branch) |
| Accepted commit before this correction | `904fc71` | `fc3b2ce` (staging accepted); correction candidate not yet installed |
| Render web service | `wapps-production` | `wapps-stage6-test` |
| Public origin | `https://wonderfulappscompany.com` | `https://wapps-stage6-test.onrender.com` |
| Hosted HelioHost Morty2 database | `wapps_production_v2` | `wapps_test_v2` |
| Local database in either folder | `wapps_test_v2` | `wapps_test_v2` |
| Local startup | `node server.js` | `node server.js` |
| Render instance | Starter (owner confirmed upgrade) | Free |

On December 8 the owner completed repository restructuring: `C:/AppProjectwDB/WonderfulAppsProduction/.git` is independent, with one registered worktree and a clean checked-out `main`. At the initial checkpoint, local and GitHub `main` and `development` all resolved to `548951c3cfec412d7a5253589441c560c72d5f5e`; the four obsolete branches were deleted after recovery verification. The owner subsequently committed and synchronized the initial documentation reconciliation at `0dff1109bc4845bb3dc363dd666a7cc1728d224a`; Render production reported Live at 11:49 AM. Under the final Option D decision, the owner deleted `development` locally and remotely after ancestry checks. The final Git output showed only `main`, tracking `origin/main` at `0dff110`, with a clean working tree. This is a dated checkpoint, not a claim about later commits. The former local `WonderfulAppsRender` was retired reversibly. Its former Drive contents were subsequently replaced by the owner with the new active development snapshot on December 9. The earlier retired local recovery copies remain historical evidence; the new worktree is not that retired copy. Render remains the selected web host; HelioHost remains the database host; Helio web-host migration is deferred. The original `wapps` service was deleted previously. See [the restructuring completion report](docs/WA_Git_Repository_Restructuring_Completion_2026-12-08.md) for dated verification and recovery limitations.

On December 8 the owner reversed only the single-working-folder portion of the earlier arrangement: `main` and `reviseMore` were verified at `ebe68e7`, then `git switch main` and `git worktree add ../WonderfulAppsRender reviseMore` established two clean worktrees sharing the primary production `.git`. Both local servers subsequently started successfully in local mode with verified database identity and UTC, and displayed the home page. Render test reported Live at `ebe68e7`; the later dependency candidates have not been accepted or pushed. On December 9 the owner refreshed the development Drive folder; targeted inspection confirmed the updated package files, not exhaustive snapshot equality. See [current operating procedure](docs/WA_Two_Worktree_Operating_Procedure.md). The December 8 historical restructuring report remains unchanged.

### Project-specific branch lifecycle (December 9 single-active-authority policy)

The owner selected the single-active-authority rule on December 9. When a project branch is active, all routine downloads, installations, tests, commits and Drive synchronization target the development worktree only. When no project branch is active, they target the production worktree on `main` only. Do not duplicate routine documentation installations or commits across both branches.

- `main` is the sole permanent branch. Under owner-approved Option D, no standby branch is maintained. Between projects the retained Render test service is unused, with its previous branch setting left unchanged even after that branch is deleted. Its last deployed instance may remain accessible; do not use it for testing until a valid project branch is assigned and environment isolation verified.
- The owner creates an individually named temporary project branch from an approved `main` baseline only after authorization (`etfService` is active; `oneTreeM` and `refactor` remain separately authorized future projects). Use that branch for Steps A–D; verify clean state, actual branch/commit, Drive snapshot identity and independent environment configuration before work. Ignored `.env`, `.env.test`, signing assets and local configuration do not necessarily change when switching branches. Never use production credentials for testing.
- Owner installs approved files only in the active working folder and synchronizes only its matching Drive authority. Currently this is `WonderfulAppsRender` on `etfService`; `WonderfulAppsProduction` remains unchanged during routine development. Between projects the sole active target is `WonderfulAppsProduction` on `main`. After an approved integration, verify and synchronize the resulting main snapshot before returning authority to production; if the project is abandoned, verify the preserved main snapshot before returning authority to it. Record branch, commit and any uncommitted candidates, clearly distinguishing their approval status. Exclude secrets and generated dependencies. If Drive and Git differ, resolve provenance before relying on them; use read-only GitHub inspection for other tracked baselines as needed.
- Owner authorizes hosted test deployment separately, including switching `wapps-stage6-test` to the project branch and confirming test-only configuration. Auto-Deploy can trigger on branch changes or pushes; do not push or change a service without applicable approval.
- After accepted project testing and separately authorized integration/release into `main`, verify the resulting production baseline, confirm the test service is no longer needed for the completed project, and verify no other material dependency or unique unpreserved history remains. Owner first preserves unique tracked, untracked and ignored worktree material, verifies the development worktree is clean, then removes the linked worktree through Git before deleting the completed project branch locally and on GitHub. See the operating procedure for abandonment and reuse. Leave the test service unused with its existing branch setting until the next authorized project; do not repoint to `main`, recreate a standby branch, or redeploy merely to close a project. Keep production Auto-Deploy On Commit as established; no Render configuration change is required at closure. Preserve branch-exclusive history before deletion where necessary, including squash/abandoned work. Merged history ordinarily remains reachable without retaining a branch.
- Maintain one independent Git repository in `WonderfulAppsProduction` with one linked development worktree in `WonderfulAppsRender` during active projects. Never manually copy or move `.git` metadata; additional concurrent worktrees require separate agreement. Preserve an independent protected recovery backup.

The earlier production release commit `a882d40` identifies the TNNA 1.2 security upgrade and production release. The December 7 production dump `wapps_production_v2_Dump.sql` contains 74 distinct CREATE TABLE definitions (MariaDB 12.3.4, phpMyAdmin 5.2.3). The owner accepted the test refresh by successful import and expected 74-table count; exact row equality was not tested. No further routine refresh testing is required. The test copy contains production data: use approved isolation, session/token handling and email safeguards before live testing. Never use production credentials or database for routine test activity.

**Historical database guard observation and later evidence:** The earlier December 7 Drive observation found `wapps_production_v2` in the non-production allowlist. The December 8 handoff records Group B corrections rejecting that database in local/staging modes and owner-reported 56 passing offline tests. The separate `test-config.js` proposal passed 13/13 independent offline checks; owner-local execution was not confirmed. The handoff does not prove every correction is on `main` or deployed: `reviseLogIn` had one exclusive commit preserved in recovery, not merged during restructuring. Verify exact current branch/source and actual test database identity before relevant testing; never run a test against production. The owner confirmed `wapps-stage6-test` uses `wapps_test_v2` and accepted limited operation after the branch transition. Preserve the earlier finding and bounded evidence; do not infer blanket isolation or release clearance.

**Documentation availability:** The owner restored `docs/`, and the updated active Drive inventory confirms its presence. Historical records removed from active production are retained in the separate archive described in §9. No documentation or security finding is closed merely because production is deployed.

TNNA is a separate Capacitor/Android subproject. Signing assets and native device changes remain excluded from documentation cleanup.

## 5. Stage 6 evidence and continuing priorities

The `reviseLogIn` → `main` production release is no longer a future merge. Preserve all accepted Stage 6 results, including the documented bounded R10/R14/R15 results, R16-75 T12 90/90 offline PASS (November 15), hosted T06 3/3 bounded probes, and selected T11 observations. The November 16 checklist and earlier 70% engineering estimate are historical, not current completeness measurements. Do not infer closure of every R16–R20 item or independent review finding from the production deployment. Reconcile later evidence only when relevant to an actual decision.

The 63-page Codex examination identified 516 source-level candidates and 124 confirmed source-level candidate findings; it was not evidence of 124 separate runtime defects. Preserve the Master Findings Register and reconciliation addendum. Deferred One Tree findings below remain subject to evidence-backed disposition. Preserve the confirmed rollback PWA defect for targeted future discussion; no correction is authorized by this README.

The owner-approved D01–D14 standards and later clarifications remain governing policy, distinct from current implementation. Future source changes follow A → B → C → D. No source, DB, Git, DNS, Render or release action follows automatically from this update.

## 6. Authoritative Stage 6 documents

| File | Purpose |
| --- | --- |
| [`docs/Stage6_OpenItems.md`](docs/Stage6_OpenItems.md) | Current S6 issue register, evidence and unresolved safeguards |
| Archive: `docs/Stage6_Render_TestPlan.md` | Formal R01–R20 acceptance matrix and hosted test observations |
| [`docs/WA_Master_Findings_Register_2026-11-16.xlsx`](docs/WA_Master_Findings_Register_2026-11-16.xlsx) | Owner-approved Codex findings and priority reconciliation; verify installed presence and version |
| Archive: `docs/WA_R16-R20_Testing_Reconciliation_Addendum_2026-11-16.md` | Owner-approved risk-based R16–R20 testing addendum; verify installed presence and version |
| [`docs/WA_Master_Findings_Register_Review_Notes_2026-11-16.md`](docs/WA_Master_Findings_Register_Review_Notes_2026-11-16.md) | Interpretation limits and proposed priorities for the Master Register; verify installed presence |
| Archive: `docs/Stage6_Production_Implementation_Plan.md` | Release gates, migration considerations and rollback planning; plan only |
| Archive: `docs/Stage6_Document_Cleanup_Review_2026-11-03.md` | Documentation consolidation and cleanup history |
| [`TechSummary.md`](TechSummary.md) | Technical architecture and module details; review dated facts against current source |
| [`CLAUDE.md`](CLAUDE.md) | Project development guidance; verify against current implementation |
| [`standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md`](standard/WA_Standards_Decision_Register_v1.0_2026-11-12.md) | Owner-approved D01–D14 policy decisions; verify later clarifications |

Historical H05–H50, Group 5D–5G, and engineering-review records must be preserved for auditability even if a master document also contains their text. A dated README or test script is not automatically a current installation instruction.

## 7. Local development — cautious starting procedure

This project uses npm. Verify the active Node.js version against [`.node-version`](.node-version) and installed dependencies before running commands. The following is descriptive historical guidance, **not authority for an assistant to run commands or change files**:

```powershell
# From the actual local Wonderful Apps repository root, if separately authorized
node --version
npm --version
git branch --show-current
git status --short
npm ci --ignore-scripts
```

`npm ci --ignore-scripts` installs dependencies according to the lockfile while suppressing lifecycle scripts; verify necessary native packages and build behavior before accepting. Review audit findings before authorizing upgrades; do not apply forced fixes as routine setup. It does not configure a database or make an environment safe to run. Before starting any server, confirm that the local test configuration and `services/stage6Environment.js` permit **only** the intended test database and origin.

`package.json` defines:

```powershell
npm run dev   # nodemon server.js
npm start     # node server.js
node server.js # preferred local command after test-only configuration verification
```

Do not use these start commands casually during Stage 6 security testing. A correctly configured test-only environment and verified database identity are prerequisites. The package's default `npm test` command is a placeholder, **not** the Stage 6 acceptance suite. Consult the archived `docs/Stage6_Render_TestPlan.md` for controlled test selection, prerequisites, evidence requirements and safety restrictions. Never run a `--run-live`, database-mutating, installer, or concurrency script merely because it appears under `tests/`.

## 8. Configuration, credentials and backups

- Keep passwords, JWT secrets, API keys, credentials and signing material out of Git, shared screenshots and documentation.
- Both local `.env` files use test-only configuration; `.env.test` remains available. Hosted production and staging maintain independent environment variables. Keep signing assets, `.env*` containing secrets, `.git`, `node_modules`, sensitive logs and SQL dumps out of routine Drive snapshots; protect backups separately. Do not copy production credentials into test environments.
- Treat logs and SQL dumps as potentially sensitive; exclude them from public distribution and follow an approved retention/backup procedure.
- Use fresh, verified backups and migration rehearsals before any production data change. A snapshot in the project directory is not an independent offsite backup.
- Check the active branch and relevant Git state before authorized changes. Preserve unrelated changes and protect production and `main`.

## 9. Documentation and archive policy

The project root `README.md` is the **current general project entry point**. Keep ongoing plans and acceptance requirements in `docs/`. Historical evidence removed during the December 7, 2026 production cleanup is preserved in [My Drive/WonderfulAppProductionArchive](https://drive.google.com/drive/folders/18THF2fISMMkeIhHQPOvxuUcXEiuO4Zu1?usp=sharing), a separate read-only historical/recovery reference, not current source authority. Use the active project first; resolve historical paths within the archive when needed. Do not copy archived source, tests or configuration into the active project without owner approval.

The owner confirmed the separate archive snapshot was created before removing historical material from the active production folder. The active production and development local/Drive pairs have separate purposes; archive records retain their historical context. Keep the archive protected because it includes source, logs and a database dump. Do not use archived instructions as current setup guidance. Preserve accepted evidence and unresolved findings.

## 10. Release verification and database transition record

The December 8 checkpoint above is dated evidence, not certification of current runtime credentials, complete application behavior or database integrity. Use the latest authoritative dump for the intended environment first; request only missing or necessary live information. The November 19 production transition plan is a historical design record; the owner now reports the production v2 database in use and the test v2 refresh complete. Preserve the original transition plan (archive: `docs/WA_Production_Database_Transition_Plan.md`) and migration/rehearsal evidence; do not repeat migration merely to update documentation.

No production or deployment change is authorized by this documentation update.

## Future standards refactoring — planning decision November 19, 2026

Following the completed production merge, the owner retains the planned project-specific branch `refactor`, to be created from approved `main` only when separately authorized. Its long-term objective is implementation of the approved Wonderful Apps programming standards, beginning with **Phase 1: JavaScript shared-function standardization** based on the findings in `download/WA_Shared_Function_Review_Remaining_2026-11-16/`. Existing functionality, design, privacy, security and business behavior remain protected under CS-01; unrelated HTML/CSS and later standards work require separately approved scope.

See `docs/WA_Refractor.md` for the phased approach, controls and acceptance evidence. All development follows `standard/WA_File_Development_and_Delivery_Process.md` (A → B → C → D). Codex in VS Code may inspect local WA source **read-only** and generate proposed replacements and verification packages in a separate directory outside the project; the owner manually installs, tests, and authorizes commits. **This planning decision does not authorize branch creation, source edits, database changes, hosted testing, merges or deployments.** The current production-readiness 40-hour planning ceiling is separate from any future refactoring budget.

## Deferred One Tree merge redesign — planning decision November 21, 2026

**Status: deferred; not implemented or security-cleared.** The owner considers One Tree essential to Family Tree functionality but has directed that further One Tree adjustments **not interrupt unrelated Stage 6 R16–R20 testing**. Resume comprehensive One Tree design and remediation in a new branch, **`oneTreeM`**, planned **before** broader standards refactoring. The production merge has occurred; creation of `oneTreeM` remains a separate decision. Verify actual branch state when work resumes.

**Latest owner-directed functional policy (future design, not current behavior):**

- An authorized ordinary user may change relationships among Persons in their own Family Tree without individual privacy codes; the server must still enforce exact Tree/Person authorization.
- A legitimate cross-tree One Tree merge should be simple and **should not require** membership in both Trees, separate approval by the other Tree's owner, or individual private-Person codes during the merge.
- Within a **legitimate** One Tree review, the owner selected **full Person information** even for private Persons. This does **not** authorize arbitrary access to other Trees, general editing rights, or disclosures outside the review. The eligibility and disclosure boundaries are **unresolved security-design questions**.
- Private status and applicable access protections must survive merging. Exact rules for combined records, permissions, and conflicting privacy settings remain to be defined.
- Future One Tree review must reconcile differences in Person fields **and** parents, partners, children, siblings, and other relationships. Multiple valid partners or additional relatives must not be treated as automatic errors. Preview consequences, protect against incorrect identity consolidation and invalid relationship structures, and support controlled rollback/undo.
- Consider whether **multiple credible Person matches** should be required before a Tree merge, while accommodating legitimate one-match cases and relationships between distinct Persons. **No threshold has been approved.**
- Explicitly review whether, how, and for how long someone may **enter, view, or modify another Tree** before, during, and after a merge; separate limited review access from ordinary membership and mutation permissions.

**Unresolved security findings — not waived:** Codex's independent M03 review on November 20, 2026 was **FAIL**: **M03-C01 Critical** (arbitrary target Tree review/merge without independent eligibility proof), **M03-H02 High** (actual `/relationships` and `/related-person` HTTP paths can bypass exact Person membership validation), **M03-H03 High** (unreviewed extra `same` decisions), and **M03-M04 Medium** (privacy-state concurrency window). The H02 issue affects ordinary relationship routes as well as One Tree. These findings were open at that checkpoint; closure has not been established in this documentation review, and they remain subject to fresh verification and explicit, evidence-backed **release-blocker disposition** (correction, effective server-side restriction, or approved risk decision) before any affected functionality is promoted. **Deferring implementation is not a security PASS and does not itself authorize a commit, merge, or deployment.** A UI-only restriction is not adequate to address server-side authorization defects.

**Historical source observation versus future policy:** On November 21, read-only inspection of the authoritative Google Drive `routes/familyTree.js` confirmed that the existing cross-tree merge path **still enforces privacy authorization for private Persons**. The owner's later decision to remove merge privacy-code prompts was **not installed at that checkpoint**; verify current source before relying on it. Do not describe planned rules as current implementation.

**Superseded package:** `WA_M03_Codex_Four_Finding_Consolidated_Candidate_2026-11-20.zip` is **HOLD — DO NOT INSTALL**; it retains the former privacy-code design and does not fully resolve C01. Preserve previous bounded test evidence, but do not equate passing helper-level tests with complete HTTP or committed merge/undo acceptance.

**Authoritative design and evidence references:**

- [`docs/WA_OneTree_Merge_Deferred_Design_and_Security_Handoff_2026-11-21.md`](docs/WA_OneTree_Merge_Deferred_Design_and_Security_Handoff_2026-11-21.md) — full decisions, open questions, examples, sequencing, and future acceptance outline.
- [`review/WA_M03_Codex_Independent_Security_Review_2026-11-20.md`](review/WA_M03_Codex_Independent_Security_Review_2026-11-20.md) — independent FAIL findings; verify installed location and version before relying on it.
- Root `README.md` §0 and §5 — risk-based readiness, 40-hour planning ceiling, and mandatory disposition of material release blockers.
- `standard/WA_File_Development_and_Delivery_Process.md` — A → B → C → D change process and independent verification requirements.

**Next action for One Tree:** Preserve prior passes and unresolved findings. Address safety disposition separately from deferred feature redesign. The future `oneTreeM` work begins with Step A: review the authoritative source, data model, permissions, matching criteria, conflict-resolution and undo requirements, and the Codex findings; decide requirements before authorizing any build.

**No source change, test execution, database modification, branch creation, merge, or deployment is authorized by this README addendum.**

**Hosting independence and scalability** 
Consider hosting portability and future capacity in current hosting decisions, authorized development and future refactoring. See docs/WA_Hosting_Independence_and_Scalability.md. 
Preserve existing functionality, security, accepted evidence and release priorities. Infrastructure changes, source corrections, migration and deployment require separate approval under the established A → B → C → D process.

Current ETF correction baseline: `main` 904fc71; `etfService` staging fc3b2ce. The December 19 reviseMore project is closed. Production ETF entitlement remains Diamond until the separately approved Premium activation. Correction delivery is not deployment or release approval.
