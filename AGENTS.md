# Wonderful Apps — Agent Entry Instructions

**Before any work, read the project-root `README.md`, beginning with Section 0, then the four governing files in `standard/`:**

- `WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md`
- `WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md`
- `WA_Standards_Decision_Register_v1.0_2026-11-12.md`
- `WA_File_Development_and_Delivery_Process.md`

Verify which versions the project owner has approved as effective; a file with `DRAFT` in its name remains a draft until its approval is confirmed. Review `CLAUDE.md`, `TechSummary.md`, relevant Stage 6 test documents and **current authoritative sources** for the task.

**Non-negotiable preservation rule:** Do not change the function, behavior, layout or appearance of any WA application without explicit owner approval. For every *revised* file, prepare a complete replacement and compare its final bytes against the authoritative original. Include a unified `.diff`, standalone `.md` verification report, exact delivered SHA-256, relevant tests, and approval references. All new source must be pretty formatted. Do not silently reformat unrelated existing code.

**Read-only rule:** Never edit or create files inside Google Drive, GitHub or local WA project directories; never commit, push, merge, change databases/services/configuration, or deploy. Prepare separate proposed files for the owner's manual installation after approval.

**Evidence rule:** Distinguish approved standards from code implementation and actual test results. Preserve bounded Stage 6 testing evidence. Resolve inconsistent instructions with the owner rather than silently guessing.

This file is intended as an instruction-discovery entrypoint for agents that support `AGENTS.md`. Do not assume every tool automatically reads it; explicitly confirm the tool's behavior.

## December 9, 2026 — Current workflow

Use the README for current production/development identities and priorities. Use exactly one active development authority: Google Drive `My Drive/WonderfulAppProduction` when `main` is the only active project branch, or `My Drive/WonderfulAppsRender` when a temporary development branch is active. There is exactly one active development authority at a time; confirm the branch, commit and uncommitted candidate changes before use. Install, commit and synchronize routine changes only in the corresponding local worktree; do not duplicate installations in both. Currently use `WonderfulAppsRender` on `reviseMore`; preserve main as the production baseline. Urgent production work requires separate owner authorization. Verify the represented branch and baseline, and follow the README project-specific branch lifecycle (`main` sole permanent production branch, temporary named project branches, retained Render test service unused between projects under Option D). Use the linked local development worktree and the matching Drive snapshot as described in `docs/WA_Two_Worktree_Operating_Procedure.md`. The separate `My Drive/WonderfulAppProductionArchive` is historical/recovery reference only; see README §9 and never use it as current source authority. Follow the approved A → B → C → D process: agree scope, deliver one verified ZIP, owner installs, then proportionate acceptance and separately authorized commit/release. Include exact WA-relative paths, `install/INSTALL.md`, `change/` evidence and rollback instructions; no `.original` copies. Consult the latest intended-environment dump before requesting database queries. Do not repeat accepted tests without a specific regression reason; combine related checks and stop at sufficient acceptance evidence. Documentation-only revisions do not warrant runtime regression tests. Preserve unresolved security findings, production isolation, and essential safeguards. Never infer that deployment or a historical passing test closes an unresolved finding.
