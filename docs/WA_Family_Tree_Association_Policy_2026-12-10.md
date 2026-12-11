# Wonderful Apps — Family Tree user-to-Tree association

**Decision date:** December 10, 2026  
**Status:** Owner-confirmed design clarification; no implementation change authorized.  
**Project:** Wonderful Apps — Family Tree; active development branch `reviseMore`.

## 1. Governing interpretation

Family Trees are shared resources, not exclusive membership organizations. An authenticated WA user with applicable Family Tree application access may select a Tree using a valid FamilyTreeCode without obtaining an invitation, approval from its creator, or approval from another user. The application automatically establishes the required user-to-Tree association. Subject to existing Person privacy, authorization and integrity safeguards, eligible users may view, add, edit and delete public Person information; creation of a Tree or Person does not by itself confer exclusive editing rights.

Use the term **user-to-Tree association**, not membership, in future design discussions, testing requirements and documentation. Legacy source identifiers and comments may use membership terminology; that wording must not be interpreted as an exclusive or approval-based access policy.

## 2. Existing implementation retained

- `FTFamilyTreeUserT` records user-to-Tree associations. `IsActive` identifies the current/default Tree, not an authorization flag. An existing association record is still required by ordinary server-side Tree authorization checks; a user without that association must first establish it through the normal selection workflow.
- `FTFamilyTreePersonT` associates Person records with Trees. This is distinct from user association and remains essential to exact Tree/Person scope validation.
- ENTER FAMILY CODE and USE THIS TREE select a Tree through the existing `/familytree/enter-code` route. The backend resolves historical aliases, deactivates other current associations and inserts or reactivates the selected association automatically. Selection does not merge Trees.
- CHANGE TREE ends the current association by clearing `IsActive`; prior association records remain, and no Person or Tree data is deleted by this action.
- Existing authentication, application entitlement, server-side association checks, Person privacy and verified-administrator rules remain in force. A valid Tree code is not a Person privacy key.

## 3. Source basis (read-only examination, December 10, 2026)

| WA-relative source | Relevant evidence |
| --- | --- |
| `routes/familyTree.js` | `userHasTree()` and `requireTree()` (lines 218–264): association required for ordinary users; verified administrator exception. |
| `routes/familyTree.js` | `adoptTreeForUser()` (887–932): automatic association creation/reactivation and current Tree selection, not merging. |
| `routes/familyTree.js` | `/change-tree` and `/enter-code` (1788–1883): normal selection and deselection workflows. |
| `routes/ftPrivacy.js` | `getTree()` and `inTree()` (25–47), `protection()` (237–249): separate user association, Person-to-Tree and privacy checks. |
| `httpdocs/js/FamilyTreePage.js` | `enterCode()` and CHANGE TREE / USE THIS TREE handlers: normal user selection workflow. |

Line references identify the examined source snapshot and may shift with later changes. This is a source/design clarification, not a new runtime security certification.

## 4. Decision and future testing

The owner is satisfied with the current association mechanism. Retain the existing tables, columns, association checks and selection workflow. No schema migration, table renaming, source correction or access-control relaxation is required merely to resolve terminology. The previously discussed option to remove the association authorization gate is not adopted.

For future D07-B testing, a user who has not yet selected a Tree is not an inherently unauthorized user of that Tree. Test normal selection and subsequent public Person access using an eligible ordinary test user; separately test denied access without an association, invalid Tree/Person combinations, absent application entitlement, unauthenticated requests and locked private Persons as appropriate. Do not remove existing safeguards to make a test pass. Actual D07-B results remain outstanding; preserve all accepted picture-management evidence.

## 5. Boundaries

The deferred One Tree merge redesign and its security findings are not resolved by this clarification. Existing cross-tree One Tree restrictions, privacy rules and release gates remain unchanged. iPhone picture-menu acceptance and test Person/R2 cleanup remain separately outstanding. Any future functional or schema change requires the approved A → B → C → D process and explicit owner authorization.

This document records the December 10 owner decision for future reference; it does not authorize modification of WA source, databases, GitHub, Google Drive or hosting.
