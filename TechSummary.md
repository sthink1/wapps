# TechSummary.md – WonderfulApps Architecture & Technical Summary

**Current status note — December 7, 2026 (authority reconciled December 8):** `README.md` is the authoritative entry point for current environment and release status, project authority, risk-based testing and A → B → C → D. This guide preserves detailed prior technical descriptions; unless explicitly verified in the December 7 update, implementation details and historical testing observations are dated reference material, not proof of current behavior. Check relevant current source before use. Do not treat a legacy name or configuration example as an instruction to connect to that environment. The production database reference is `wapps_production_v2_Dump.sql` (74 tables); use the latest environment-specific dump first for test work. The TNNA 1.2 production release is recorded in commit `a882d40`; earlier V1.1 validation is historical. Current runtime version/configuration beyond inspected source requires verification only when material.


**Last updated:** December 7, 2026 — documentation and external archive reconciliation; prior technical descriptions and test evidence retained as dated reference.
**Project:** WonderfulApps (WA)  
**Database reference:** `wapps_production_v2_Dump.sql` (December 7, 2026); consult the correct environment-specific dump first.

---

## November 12, 2026 — Approved Standards and Current Verification Boundaries

**Status:** Owner-approved policy and documentation reconciliation; **not** a certification of code compliance or a deployment authorization. The pre-existing architectural and historical descriptions below are retained unless expressly corrected here.

### Mandatory development and source-control hierarchy

Before any design, test plan, or source revision, review the project-root `README.md` Section 0, `AGENTS.md` and/or `.github/copilot-instructions.md` as applicable, and the following documents in `standard/`:

- `WA_Core_Programming_Standards_DRAFT_v1.0_2026-11-12.md` — twelve Core Programming Standards, expressly approved by the owner on November 12, 2026.
- `WA_Detailed_Technical_Standards_DRAFT_v0.4.1_3A-3C_2026-11-12.md` — detailed technical requirements, expressly approved by the owner on November 12, 2026.
- `WA_Standards_Decision_Register_v1.0_2026-11-12.md` — D01–D14 approved design policies and unresolved implementation items.

The approved status is based on the owner's explicit November 12 approval; legacy `DRAFT` filenames do not override the approval record. If documents conflict, surface the conflict for resolution; source files are evidence of implemented behavior, not authority to override approved policy. For database structure use a **fresh schema/export of the actual intended environment**; historic dumps named in this guide may not reflect its current schema.

### Preservation, change-package and `change/` folder

**CS-01:** Do not alter existing WA functionality, appearance, business rules, database behavior, API contracts, or application-specific behavior outside expressly approved scope. For **every revised file**, identify the exact current authoritative original and deliver the **complete final proposed file** with a unified original-to-final `.diff`, a standalone `.md` change-verification summary, SHA-256 of the exact delivered file, affected-dependency analysis, and risk-based test evidence. Account separately for formatting-only changes, including existing whole-file HTML pretty-formatting requirements. All newly created source files must be pretty formatted and human-readable. Recheck if the authoritative original changes.

Store **documentation artifacts** such as `.diff` comparisons and change-specific `.md` verification reports in the project-root `change/` folder after owner installation. New/revised source files belong in their actual source directories, **not** `change/`. Historical `README_*.md`, `INSTALL_*.md`, test evidence and design records must not be moved automatically based on extension or age; identify dependencies first.

**Historical archive:** See root `README.md` §9 for the separate production archive and its non-authoritative status.

**Authority and installation:** Use Google Drive `My Drive/WonderfulAppProduction` when `main` is the only active project branch, or `My Drive/WonderfulAppsRender` when a temporary development branch is active. There is exactly one active development authority at a time; confirm the branch, commit and uncommitted candidate changes before use. Install and synchronize only the active worktree; the other worktree is not a routine change destination. Urgent production work requires separate owner authorization; GitHub and the WA local project are strictly read-only for ChatGPT. Create downloadable proposals only. The owner alone authorizes and installs any replacement. Do not modify Render, databases, deployed environments, or `main` merely because documentation was approved.

### Administrator policy and current implementation discrepancy

**Current approved administrator identity and access policy (November 12, 2026; D01 and approved Step 3B-01):** The administrator is verified centrally through `services/administratorAccess.js`, using the authenticated user's current `UsersT` row. The row must have `IsAdministrator = 1` **and** its `UserName` must match the configured `ADMIN_USERNAME` after trimming and case-insensitive comparison. An absent configuration, missing record, failed verification or either failed condition cannot grant administrator status. A hard-coded `UserID`, a username-only match, a JWT assertion or subscription level is insufficient. After successful verification, the administrator has **full Family Tree authority** to view private data, create and modify records, delete records, manage privacy settings/codes, and transfer Family Tree record ownership, without ordinary-user ownership or privacy-code barriers; all essential validation, relationship integrity, transactions, audit safeguards and approved administrator-transfer workflow remain in force. This Family Tree authority does not automatically confer unrelated system permissions. The subscription override is downstream of verified administrator status, not an alternative identity test. **Current-source limitation:** the November 12 Drive copy of `routes/ftPrivacy.js` contained a local hard-coded `sthink` username check (`isAdmin`); that route has not been certified as conforming, and no source-code correction is authorized by this documentation update.

### Stage 6 authentication, API, privacy and compatibility policy

- **D02:** Retain the pending / cancellation / completion administrator-account transfer procedure; preserve its identity checks, one-time authorization, transaction boundaries and rollback requirements. **Administrator-account transfer is different from administrator-initiated ownership transfer of Family Tree records.**
- **D03 / D04 / D05:** Intentionally created safe client errors use the shared `services/stage6ExpectedClientError.js` `WeakSet` provenance mechanism. Unexpected errors must yield generic client responses even if assigned an HTTP 4xx status. Future API errors use flat `{ "error": "message", "code": "CODE" }` under a gradual, compatibility-tested migration. The November 12 prepare-only/paused status is historical; consult later acceptance records before assessing the central handler. Policy approval alone does not prove implementation.
- **D06:** Family Tree privacy codes retain a minimum of four characters, need not be hashed or encrypted, and must remain recoverable as the **same code** through properly verified registered-email recovery. This is the approved design policy; it does not certify a working recovery endpoint. Preserve brute-force precautions and avoid logging codes.
- **D07:** Support current Chrome, Edge, Firefox and DuckDuckGo on Windows; Safari on macOS and iPhone/iPad; Chrome on Android. Maintain fail-closed coordinated browser refresh when safe Web Locks support is absent; do not invent a fallback.
- **D08 / D09:** Browser token-storage modernization is a staged future design choice, **not** an already deployed architecture. Preserve multiple-device sessions, refresh rotation and replay protection, race safety and account-switch behavior while requiring tests before migration; failed verification must not revoke an existing valid remembered session.
- **D10:** Preserve native TNNA's eight-hour access JWT, 180-day rotating refresh credential and conditional up-to-30-day offline continuity, without imposing a new absolute lifetime cap. Native Android Keystore protection remains separate from browser storage design.
- **D11:** Preserve existing public `/api/geocode/reverse` and Contact Us `/send-email` behavior; extra endpoint validation, throttling, caching and timeout hardening remains **explicitly deferred**, notwithstanding engineering findings.
- **D12–D14:** Use the twelve-rule Core Standards plus detailed annexes; record every change's compliance, tests and approval; preserve reviewer read-only restrictions and owner-controlled release decisions.

**Evidence status:** The authoritative Drive `services/administratorAccess.js` source was checked for dual-gate logic; the November 12 `routes/ftPrivacy.js` snapshot had username-only recognition. Current project-wide compliance, latest deployed SHA, fully reconciled endpoint inventory, and full Stage 6 acceptance were **not** established by this documentation-only change. Preserve prior bounded R10/R14/R15/R16 PASS evidence but do not elevate it to overall certification. Independent engineering review remains required as applicable to release decisions; deployment does not establish closure of earlier findings.

---

## Executive Summary

WonderfulApps is a Node.js/Express web application and PWA containing multiple functional applications behind a shared user, authentication, and subscription system.

The current system includes:

- Weight and activity tracking
- Interest earned records/calculations
- ETF research and tracking
- Usage analytics
- Property/geolocation tools
- Amortization and utility pages
- Contact/email functionality
- **A multi-table Budget application**
- **A multi-table Family Tree application with Family Networking**
- **A hierarchical Subscription / Entitlement system with separate administrator grants**
- **A centralized Notification / Consent system**
- **Family Tree One Tree Merge with snapshot-based Undo One Tree Merge**
- **Family Networking with consent verification and blood-relative search**
- **Town Notification Native App (TNNA) for Android (1.2 production release; earlier V1.1 feature baseline) with secure WA login, persistent native sessions, offline local town/city detection, foreground-service background location monitoring, Android TTS announcements, and server-driven update checking**

The earlier schema grouped tables as follows (historical counts; current complete inventory is in §4):

- **8 subscription / entitlement tables**
- **6 notification / consent tables**
- **13 Budget tables**
- **18 Family Tree tables**
- **4 TNNA account/device/version tables**

The current Family Tree implementation includes explicit `FTSiblingT` relationships, snapshot-based One Tree Merge history/Undo support through `FTTreeMergeT` and extended `FTPersonMergeT` records, plus Family Networking through `FTNetworkT` and `FTNetworkVerificationT`.

The frontend follows project-wide standards for:

- reusable free-text input sanitization;
- safe rendering of user-, database-, and API-derived output;
- safe dynamic URL handling;
- light-mode browser compatibility;
- readable, pretty-formatted HTML;
- continuity of those controls in future PWA/native/WebView packaging.

---

## 1. Technology Stack

### Frontend

- HTML5
- CSS
- Vanilla JavaScript
- PWA service worker and manifest
- Browser `localStorage` for client-side state such as authentication tokens where currently used
- DOMPurify-backed client-side sanitization on applicable pages
- Shared sanitization helper: `httpdocs/js/inputSanitizer.js`

### Native Android / TNNA

- Capacitor `8.5.2`
- Android application ID `com.wonderfulapps.townnotification`
- Native Java Capacitor plugins/services for secure account storage and foreground location monitoring
- Android `LocationManager` GPS + network-provider updates
- Android `TextToSpeech` using navigation-guidance audio attributes
- Android Keystore AES/GCM protection for the persisted refresh token
- Local packaged boundary lookup through `BoundaryIndex`

### Backend

- Node.js
- Express `^5.1.0`
- `mysql2` `^3.14.1`
- `express-validator` `^7.2.1`
- JWT authentication via `jsonwebtoken` `^9.0.2`
- bcrypt `^6.0.0`
- Multer `^2.0.1`
- Morgan `^1.10.0`
- Winston `^3.17.0`

### Supporting services/libraries

- Axios `^1.13.5`
- Resend `^6.4.2`
- Yahoo Finance 2 `^2.13.4`
- AWS S3 SDK `3.750.0`
- S3 request presigner `3.750.0`
- Sharp `0.33.5`
- Dotenv `^16.5.0`

### Database

- MySQL
- Current SQL dump generated from MySQL **5.5.62**
- Schema uses InnoDB and `utf8mb4`
- Application SQL must remain compatible with the deployed database unless an intentional migration occurs

---

## 2. High-Level Architecture

```text
Browser / PWA                         Native Android TNNA (Capacitor)
    |
    | HTML + CSS + JavaScript              | Web UI + native Java plugins/services
    | input sanitization + safe output      | local boundary lookup + Android TTS
    | subscription-aware UI                 | secure refresh token in Android Keystore
    | JSON / multipart HTTP requests        | HTTPS account/version requests
    | Authorization: Bearer <JWT>           | TNNA access JWT / rotating refresh token
    +----------------------+-----------------+
                           v
Express server (server.js)
    |
    +-- authentication / subscription middleware
    |     +-- authenticateToken()
    |     +-- requireAppAccess(appKey)
    |
    +-- routes/
    |     +-- users
    |     +-- subscriptions
    |     +-- notifications
    |     +-- weights
    |     +-- activities
    |     +-- weightActivities
    |     +-- interestEarned
    |     +-- etf
    |     +-- budget
    |     +-- familyTree
    |     +-- track
    |     +-- tnna
    |     +-- geocode
    |
    +-- services/
    |     +-- notificationService.js
    |     +-- subscriptionService.js
    |
    +-- shared utilities / database helpers
    |
    v
MySQL
    |
    +-- 74 production snapshot tables

Family Tree image/file workflow may also use:
Express -> r2Storage.js -> S3-compatible object storage
```

Frontend controls are defense-in-depth only. Backend authentication, authorization, ownership enforcement, subscription enforcement, validation, and parameterized SQL remain authoritative.

---

## 3. Server Routing and Access Enforcement

Current `server.js` mounts:

| API prefix | Module | Access model |
|---|---|---|
| `/users` | `routes/users.js` | Registration/login/verification |
| `/subscriptions` | `routes/subscriptions.js` | Authenticated subscription functions |
| `/notifications` | `routes/notifications.js` | Preferences plus public token unsubscribe and Family Network verification flows |
| `/track` | `routes/track.js` | Existing general usage tracking |
| `/tnna` | `routes/tnna.js` | Native TNNA login/session/device/version/update APIs |
| `/weights` | `routes/weights.js` | JWT + `weigh_in` |
| `/activities` | `routes/activities.js` | JWT + `weigh_in` |
| `/weightActivities` | `routes/weightActivities.js` | JWT + `weigh_in` |
| `/interestEarned` | `routes/interestEarned.js` | JWT + `interest_earned` |
| `/budget` | `routes/budget.js` | JWT + `budget` |
| `/familytree` | `routes/familyTree.js` | JWT + `family_tree` |
| `/etf` | `routes/etf.js` | JWT + `etf_investing` |
| `/api/geocode` | `routes/geocode.js` | Current existing route behavior |

`POST /send-email` is defined directly in `server.js`.

The root `/` serves `httpdocs/home.html`.

HTML responses are configured for revalidation (`no-cache`) so frontend development changes are not hidden by ordinary static caching.

### Subscription API endpoints

User endpoints:

```text
GET  /subscriptions/status
GET  /subscriptions/access/:appKey
POST /subscriptions/promo
POST /subscriptions/usage
```

Administrator endpoints:

```text
GET    /subscriptions/admin/promos
POST   /subscriptions/admin/promos
PUT    /subscriptions/admin/promos/:promoCodeId
GET    /subscriptions/admin/user/:userId
GET    /subscriptions/admin/grants
POST   /subscriptions/admin/grant
PUT    /subscriptions/admin/grants/:grantId
DELETE /subscriptions/admin/grants/:grantId
```

All subscription API endpoints pass through `authenticateToken()`. Administrator endpoints additionally pass an administrator check.

---

## 4. Database Inventory

**Verified December 7 production snapshot:** `wapps_production_v2_Dump.sql` contains 74 distinct table definitions. This alphabetical inventory is extracted directly from the SQL CREATE TABLE statements; it does not establish current live row counts or test equality. The owner accepted the test refresh by import and 74-table count. The former 56/60-table inventories are superseded.

```text
ActivitiesT
AdminTransferAuditT
AdminTransferStateT
AppT
BudgetCardT
BudgetDescriptionT
BudgetEstimateAllowanceT
BudgetInT
BudgetLeaseRentT
BudgetLoanT
BudgetMyInvestmentT
BudgetMyMoneyT
BudgetOutT
BudgetRecurrenceMonthlyDayT
BudgetRecurrenceT
BudgetRecurrenceWeeklyDayT
BudgetSubscriptionT
ConsentTextVersionsT
etfActivityT
etfCategoryT
etfSymbolT
FamilyTreeT
FTContactEmailVerificationT
FTContactT
FTEventPersonT
FTEventT
FTFamilyTreeActivityT
FTFamilyTreePersonT
FTFamilyTreeUserT
FTImageT
FTNetworkT
FTNetworkVerificationT
FTNotificationT
FTParentT
FTPartnerT
FTPersonMergeT
FTPersonPrivacyT
FTPersonT
FTPetT
FTPrivacyAttemptT
FTPrivacyRequestT
FTPrivacyUnlockT
FTRecordArchiveT
FTSiblingT
FTTreeMergeT
InterestEarnedT
LoginIpRateT
LoginRateT
LoginVerificationT
NotificationConsentHistoryT
NotificationHistoryT
NotificationPreferencesT
NotificationSuppressionT
PasswordResetRateT
PasswordResetT
PromoCodeT
PromoRedemptionT
SubscriptionPlanT
SystemSettingsT
TNNADeviceT
TNNARefreshTokenT
TNNAUserT
TNNAVersionT
TrackUsageT
UserAgreementHistoryT
UserSecurityT
UserSequenceT
UsersT
UserSubscriptionT
UserUsageT
WebRefreshTokenT
WebSessionT
WeightActivitiesT
WeightsT
```

### 4.1 UTC date/time standard

WA standardizes database/application instants on UTC:

- `dbConnection.js` configures the `mysql2` pool with `timezone: 'Z'` so JavaScript `Date` values are interpreted and written as UTC.
- Every new MySQL connection executes `SET time_zone = '+00:00'`, so session functions such as `NOW()` and `CURRENT_TIMESTAMP` and `TIMESTAMP` conversion operate in UTC.
- API timestamps should be transmitted as UTC/ISO-8601 values. Normal JSON serialization of JavaScript `Date` objects produces UTC ISO-8601 timestamps.
- Browser pages may convert those UTC instants to the viewer's local timezone for presentation, such as `new Date(value).toLocaleString()`.
- `APP_TIMEZONE` remains a business/reporting timezone where a provider API requires a calendar timezone; it does not control database storage.
- Existing `TIMESTAMP` history is not rewritten as part of this change. Any migration of existing `DATETIME` data requires a separate field-by-field review before conversion.

### 4.2 TNNA (4)

```text
TNNADeviceT
TNNARefreshTokenT
TNNAUserT
TNNAVersionT
```

The earlier four-table TNNA design extends the existing WA `UsersT` identity for the native application. `TNNARefreshTokenT.TokenHash` stores the SHA-256 server representation of refresh credentials; device-side plaintext refresh tokens are encrypted by the native Android account plugin. `TNNAVersionT` is the server source for native update availability.

---

## 5. Database Relationship Strategy

The SQL dump contains database-enforced foreign keys for many core, subscription, Budget, ETF, login, tracking, weight, and activity relationships.

Important patterns include:

- Many user-owned tables reference `UsersT.UserID`.
- Most such relationships use `ON DELETE CASCADE`.
- `WeightActivitiesT` links `WeightsT` and `ActivitiesT`.
- Budget recurrence day tables reference `BudgetRecurrenceT`.
- Subscription app definitions reference minimum plans.
- User subscriptions reference users, plans, and optionally promo codes.
- Promo-redemption records link users to promo codes.
- Subscription usage can link usage rows to `AppT`.
- `UserSequenceT` is deleted with its owning user.

The Family Tree schema contains both database-enforced and application-managed relationship rules. Application code must not assume the database alone enforces all Family Tree integrity.

---

## 6. Subscription / Entitlement Subsystem

### 6.1 Purpose

The subscription layer controls whether an authenticated user may use a particular WA application.

The server is authoritative. Frontend button state is only a convenience.

### 6.2 Hierarchical plans

`SubscriptionPlanT` currently defines:

| PlanName | PlanLevel |
|---|---:|
| Standard | 1 |
| Premium | 2 |
| Platinum | 3 |
| Diamond | 4 |

Access is cumulative by level: a higher plan satisfies a lower application's minimum-plan requirement.

### 6.3 Application catalog

`AppT` stores:

```text
AppID
AppKey
AppName
MinimumPlanID
CostCategory
Active
DevelopmentAvailable
```

Current seeded applications are:

| AppKey | Name | Minimum plan | Category | Development |
|---|---|---|---|---|
| `loan_payment` | Loan Payment | Standard | A | Available |
| `property_info` | Property Info | Standard | A | Available |
| `town_notice` | Town Notice | Standard | A | Available |
| `weigh_in` | Weigh In | Premium | B | Available |
| `interest_earned` | Interest Earned | Premium | B | Available |
| `budget` | My Money My Budget | Premium | B | Available |
| `family_tree` | Family Tree | Platinum | C | Available |
| `etf_investing` | ETF Investing | Diamond (production); Premium (approved candidate) | D → B | Not available in production development mode until separately activated; available in candidate |

### 6.4 Development entitlement lifecycle

After credentials are accepted, WA still requires email verification.

On successful `/users/verify-code`:

```text
verify code
    |
    v
getOrCreateDevelopmentTrial(UserID)
    |
    +-- existing subscription? -> preserve it
    |
    +-- no subscription?
           |
           +-- AllowNewDevelopmentTrials = 1
                   |
                   +-- create Platinum DEVELOPMENT_TRIAL
                   +-- duration = DevelopmentTrialDays
    |
    v
issue final JWT (8 hours)
    |
    +-- newly created or expired -> subscription.html
    +-- active returning user -> home.html
```

Current development settings are stored in `SystemSettingsT`:

```text
DevelopmentMode
AllowNewDevelopmentTrials
DevelopmentTrialDays
DevelopmentEntitlementEndDate
```

`DevelopmentEntitlementEndDate`, when populated, can shorten all `DEVELOPMENT_TRIAL` entitlements to a common development cutoff.

Project rule:

> After development, all free development entitlements expire.

### 6.5 Subscription status calculation

`services/subscriptionService.js` contains the subscription business logic.

Key functions include:

```text
getCurrentSubscription()
getEffectiveEndDate()
buildSubscriptionStatus()
getOrCreateDevelopmentTrial()
getAppAccess()
getStatusWithApps()
redeemPromoCode()
recordUsage()
```

An application may be denied because of:

```text
APP_NOT_CONFIGURED
APP_INACTIVE
NOT_AVAILABLE_DURING_DEVELOPMENT
SUBSCRIPTION_EXPIRED
PLAN_TOO_LOW
```

### 6.6 Promo-code system

`PromoCodeT` contains the promo definition, including:

```text
StartDate
EndDate
Active
MaxUses
Uses
```

`PromoRedemptionT` prevents a user from redeeming the same promo more than once.

`redeemPromoCode()` executes within a database transaction and:

1. locks/reads the promo;
2. validates date, active state, and use limit;
3. checks prior use by the same user;
4. creates or improves the user's entitlement;
5. inserts the redemption row;
6. increments `PromoCodeT.Uses`;
7. commits all changes together.

A promo may extend the end date or increase plan level, but should not downgrade a user's existing access.

### 6.7 Administrator identity, privilege scope and subscription override — approved November 12, 2026

**Current approved administrator identity and access policy (November 12, 2026; D01 and approved Step 3B-01):** The administrator is verified centrally through `services/administratorAccess.js`, using the authenticated user's current `UsersT` row. The row must have `IsAdministrator = 1` **and** its `UserName` must match the configured `ADMIN_USERNAME` after trimming and case-insensitive comparison. An absent configuration, missing record, failed verification or either failed condition cannot grant administrator status. A hard-coded `UserID`, a username-only match, a JWT assertion or subscription level is insufficient. After successful verification, the administrator has **full Family Tree authority** to view private data, create and modify records, delete records, manage privacy settings/codes, and transfer Family Tree record ownership, without ordinary-user ownership or privacy-code barriers; all essential validation, relationship integrity, transactions, audit safeguards and approved administrator-transfer workflow remain in force. This Family Tree authority does not automatically confer unrelated system permissions. The subscription override is downstream of verified administrator status, not an alternative identity test. **Current-source limitation:** the November 12 Drive copy of `routes/ftPrivacy.js` contained a local hard-coded `sthink` username check (`isAdmin`); that route has not been certified as conforming, and no source-code correction is authorized by this documentation update.

The application can grant an administrator a subscription/entitlement override only **after** centralized verification. The approved Family Tree authority includes data and ownership operations, not just subscription entitlement. The current `routes/ftPrivacy.js` username-only local recognition must be corrected in a **separately authorized source-code package**; documentation approval does not establish deployed compliance.

### 6.8 Administrator subscription grants / Sub Control

`AdminSubscriptionGrantT` is a separate overlay entitlement table. It preserves the user's underlying `UserSubscriptionT` row while allowing an administrator to grant a selected plan through a specified end date.

The administrator UI is `httpdocs/SubControl.html`. Its current functions include promo-code maintenance, user subscription lookup, grant listing, grant creation, grant editing, and soft revocation.

`AdminSubscriptionGrantT` records:

```text
AdminSubscriptionGrantID
UserID
PlanID
GrantStartDate
GrantEndDate
Active
GrantedByUserID
CreatedDate
ModifiedDate
ModifiedByUserID
RevokedDate
RevokedByUserID
```

Current semantics:

- the effective access type is `ADMIN_GRANT`;
- any plan, including Diamond, may be granted;
- edits may change the plan and end date;
- revocation retains audit metadata rather than deleting the row;
- expiration/revocation allows an otherwise-valid underlying development/promo entitlement to become effective again.

### 6.9 Subscription usage

`UserUsageT` stores subscription-related events.

Allowed event types currently include:

```text
APP_OPEN
RECORD_CREATE
RECORD_UPDATE
API_CALL
EMAIL_SENT
FILE_UPLOAD
```

`UserUsageT` is separate from the pre-existing `TrackUsageT`. Their purposes should remain distinct unless a deliberate redesign is made.

### 6.10 Current Plans monitoring

The administrator Track Activity page now presents **Current Plans** rather than the earlier Free Tier terminology.

Current endpoint:

```text
GET /track/current-plans
```

Compatibility endpoint retained for older callers:

```text
GET /track/free-tier-usage
```

Both are administrator-only and currently report plan/capacity information for:

- FreeSQLdatabase;
- Resend;
- Render;
- Cloudflare R2.

The historical FreeSQLdatabase row represented the paid MySQL Full plan starting at 100 MB and `$21.15/year`. The provider-plan constants in `routes/track.js` are marked reviewed on `2026-09-20`; provider pricing/limits are time-sensitive and should be re-verified when updated.

### 6.11 Payment state

Payment processing is not yet implemented. The subscription UI explicitly indicates that payment subscriptions will be available later.

There is currently no production payment-provider workflow.

---

## 7. Notification / Consent Subsystem

The centralized notification system is implemented by `routes/notifications.js`, `services/notificationService.js`, registration logic in `routes/users.js`, and notification-aware application code such as Family Tree.

### 7.1 Categories and preference model

Current categories are:

```text
ACCOUNT
SUBSCRIPTION
APP_NOTICE
FAMILY_TREE
MARKETING
```

`ACCOUNT` and `SUBSCRIPTION` are required categories. `MARKETING`, `APP_NOTICE`, and `FAMILY_TREE` are optional categories governed by preference/suppression rules.

`NotificationPreferencesT` stores the current user settings for marketing email, marketing SMS, Family Tree email, and application-notice email.

### 7.2 Consent and agreements

Registration requires Terms of Use and Privacy Policy acceptance and records explicit marketing email/SMS choices. Versioned consent text is stored in `ConsentTextVersionsT`; notification consent actions are retained in `NotificationConsentHistoryT`; Terms/Privacy acceptance history is stored in `UserAgreementHistoryT`.

The current registration route continues to require `Phone1`.

### 7.3 Delivery history and suppression

`NotificationHistoryT` records central notification attempts, outcomes, unsubscribe tokens, and failure details. `NotificationSuppressionT` stores destination/category/channel suppressions so opt-out state can persist independently of a specific delivery.

`routes/notifications.js` exposes:

```text
GET  /notifications/preferences
PUT  /notifications/preferences
GET  /notifications/unsubscribe/:token
POST /notifications/unsubscribe/:token
GET  /notifications/network-verification/:token
POST /notifications/network-verification/:token
```

The preference routes require authentication. The token unsubscribe routes and Family Network verification routes are public by design; Family Network verification is protected by expiring random tokens whose hashes are stored in `FTNetworkVerificationT`, plus current-email and participation checks.

`PUBLIC_BASE_URL` is used to build public links. Production and local test environments must use the correct origin.

### 7.4 Family Tree integration

Family Tree edit/delete notices use the central notification service while `FTNotificationT` continues to hold Family Tree-specific notification records. This keeps application-level audit information while honoring the centralized preference/suppression model.

---

## 8. Budget Subsystem

The Budget application is a first-class WA module.

### Main data domains

- `BudgetMyMoneyT` – money/account records
- `BudgetMyInvestmentT` – investment records
- `BudgetInT` – income
- `BudgetOutT` – outgoing items
- `BudgetDescriptionT` – descriptions/categories
- `BudgetRecurrenceT` – recurrence definition
- `BudgetRecurrenceWeeklyDayT` – selected weekdays
- `BudgetRecurrenceMonthlyDayT` – selected monthly days
- `BudgetLoanT` – loans
- `BudgetCardT` – credit/debit card records
- `BudgetLeaseRentT` – lease/rent records
- `BudgetSubscriptionT` – subscriptions
- `BudgetEstimateAllowanceT` – estimated allowances

Architectural notes:

- Budget data is user-scoped.
- Many Budget tables cascade when the owning user is deleted.
- Recurrence is normalized into dedicated recurrence tables.
- Credit-card handling has dedicated statement, due-date, minimum-payment, and alternative-payment fields.
- The Budget API is now guarded by the `budget` subscription app key.

---

## 9. Family Tree Subsystem

The Family Tree application is a first-class WA module with a large dedicated backend route module.

### Main data domains

- `FamilyTreeT` – tree-level records
- `FTPersonT` – people
- `FTFamilyTreePersonT` – people associated with a tree
- `FTFamilyTreeUserT` – users associated with a tree
- `FTParentT` – parent relationships
- `FTPartnerT` – partner relationships
- `FTSiblingT` – explicit sibling relationships
- `FTEventT` – events
- `FTEventPersonT` – people associated with events
- `FTContactT` – contact records
- `FTImageT` – image metadata
- `FTNetworkT` – Person-level Family Networking profile and search/verification state
- `FTNetworkVerificationT` – Family Network consent verification requests/history
- `FTNotificationT` – notifications
- `FTFamilyTreeActivityT` – activity/audit-style data
- `FTPersonMergeT` – person-merge data
- `FTRecordArchiveT` – archived records

### Family Networking

Family Networking is a Family Tree subsystem implemented through `routes/familyTree.js`, `routes/notifications.js`, `FTPerson.html` / `FTPerson.js`, `FTNetwork.html` / `FTNetwork.js`, and `networkVerification.html`.

#### Data model

`FTNetworkT` stores one profile per Person and includes participation/search consent state, Network note/preferred contact type, ten Networking choices, verification status, verified email, verification timestamps, and create/update audit fields.

The ten current Network choices are:

```text
BusinessSeekingVendor
VendorSeekingBusiness
SeekingProfessionalServices
ProfessionalOfferingServices
CustomerSeekingBusiness
BusinessSeekingCustomers
PeopleNeedJobs
JobsNeedPeople
SeekingRelativesInArea
SeekingSchoolConnection
```

`FTNetworkVerificationT` records token-based verification attempts with:

```text
NetworkVerificationID
PersonID
FamilyTreeID
EmailAddress
TokenHash
RequestedByUserID
RequestedAt
ExpiresAt
RespondedAt
Response
```

The token stored in the database is a SHA-256 hash, not the raw verification token.

#### API surface

Authenticated profile/search APIs:

```text
GET    /familytree/persons/:id/network
PUT    /familytree/persons/:id/network
DELETE /familytree/persons/:id/network
GET    /familytree/network/search
```

Public verification APIs:

```text
GET  /notifications/network-verification/:token
POST /notifications/network-verification/:token
```

The public verification page allows the recipient to confirm approval or decline without a WA login. Verification requests currently expire after seven days.

#### Search eligibility and privacy rules

Family Network search is not a public people directory. It begins from a focal Person in an authorized Family Tree and returns only qualifying biological blood relatives in that same Tree.

The blood-line calculation uses:

- non-adopted `FTParentT` parent relationships; and
- explicit biological sibling edges in `FTSiblingT`.

It includes descendants of biological ancestors and explicit sibling branches while avoiding spouses/co-parents that are connected only through partnership/shared-child relationships. The focal Person is removed from their own result set.

A result candidate must:

- belong to the selected Family Tree;
- fall within the focal Person's calculated blood line;
- be living;
- have `FTNetworkT.IncludeInSearch=1`;
- have effective `VerificationStatus='VERIFIED'`; and
- still have an Email contact matching `FTNetworkT.VerifiedEmail`.

Changing or removing the verified Email contact invalidates effective verification and requires a new verification before the Person can be returned by search.

#### Matching model

The first eight choices are complementary pairs:

```text
BusinessSeekingVendor        <-> VendorSeekingBusiness
SeekingProfessionalServices  <-> ProfessionalOfferingServices
CustomerSeekingBusiness      <-> BusinessSeekingCustomers
PeopleNeedJobs               <-> JobsNeedPeople
```

The last two are mutual matches:

```text
SeekingRelativesInArea       <-> SeekingRelativesInArea
SeekingSchoolConnection      <-> SeekingSchoolConnection
```

`FTNetwork.html` permits multiple criteria per search and returns the Person plus one or more "Why Matched" explanations.

#### Verification and notification workflow

When `IncludeInSearch` is enabled, `routes/familyTree.js` obtains the Person's current Email contact. If no Email exists, the Network profile is saved but remains unverified. Otherwise the route creates/supersedes a verification request as needed and sends the verification email through the centralized notification service using the `FAMILY_TREE` category.

Approval requires that the Person is still marked for search and that the email being verified is still a current Email contact. Approval sets `VerificationStatus='VERIFIED'`, stores `VerifiedEmail`, and records `VerifiedAt`. Decline clears `IncludeInSearch`, sets `VerificationStatus='DECLINED'`, and records `DeclinedAt`.

Network create/edit/delete operations are logged to Family Tree activity and use Family Tree notification handling. The current design treats Network as one logical change item for notifications rather than creating separate notification categories for individual Networking attributes.

Networking is not available for deceased Persons. This restriction is enforced in both frontend behavior and backend profile/search routes.

### One Tree Merge and Undo One Tree Merge

The One Tree Method can consolidate a newer/source Tree into an older/surviving Tree. The current implementation records a Tree-level merge event in `FTTreeMergeT` and can link person-level merge history through `FTPersonMergeT.TreeMergeID`.

`FTTreeMergeT` records:

```text
TreeMergeID
SourceFamilyTreeID
SurvivingFamilyTreeID
MergedByUserID
MergedAt
Status
BridgeJSON
DecisionsJSON
MergeSnapshot
CreatedR2KeysJSON
UndoneByUserID
UndoneAt
UndoNote
```

Undo-related person merge data in `FTPersonMergeT` includes `TreeMergeID`, the source and surviving person snapshots, the surviving-person post-merge snapshot, and undo audit fields.

Current backend endpoints are:

```text
GET  /familytree/one-tree/undo-options
GET  /familytree/one-tree/undo-review/:treeMergeID
POST /familytree/one-tree/undo
```

The undo operation is snapshot-based and transactional. Its purpose is to structurally reverse a recorded One Tree Merge: reactivate the source Tree, return source memberships/relationships to it, keep the older surviving Tree intact, and preserve the merge/undo audit history.

The current implementation also includes the MySQL-5.5-compatible `moveComponentToTree()` membership-copy fix that avoids the earlier ambiguous `OriginFamilyTreeID` self-insert/update form.

A September 2026 end-to-end test successfully merged a seven-person newer Tree into an older Tree and then restored the newer Tree through Undo; the seven people were present in the restored Tree and absent from the older Tree afterward.

### Current Tree and persistent separated-tree behavior

The Family Tree subsystem distinguishes **membership** from the user's **current/default Tree**.

Current implementation rules:

- `FTFamilyTreeUserT.IsActive=1` identifies the current/default Tree, not the complete authorization set.
- A user can remain a member of separated Trees while one original Tree stays current.
- `ENTER FAMILY CODE` / `USE THIS TREE` changes the current Tree only; it does not merge Trees.
- One Tree Merge is the exclusive merge workflow.
- `POST /familytree/change-tree` clears the current association without deleting Family Tree data.
- A delete that disconnects a Tree may create/reactivate separate branches. The original/first-created branch remains current.
- `GET /familytree/split-view` derives the current Tree and related separated Trees from persisted memberships and `OriginFamilyTreeID`.
- The split view therefore survives browser refresh, logout/login, and loss of session-storage state.
- Opening/viewing a person in a separated Tree does not silently change the current Tree.

This behavior is important to both authorization and UI design: Person List may display multiple related FamilyTreeCodes while only one is marked current.

### Explicit sibling relationships

`FTSiblingT` adds a first-class explicit sibling relationship:

```text
SiblingRelationshipID
FamilyTreeID
PersonID
SiblingPersonID
Notes
CreatedByUserID
CreatedAt
UpdatedByUserID
UpdatedAt
```

The unique relationship key is based on:

```text
FamilyTreeID + PersonID + SiblingPersonID
```

Application code normalizes sibling IDs so one logical sibling pair is stored consistently.

Family Tree relationship calculations can determine biological siblings from either:

1. a shared recorded biological parent; or
2. an explicit `FTSiblingT` relationship.

This permits sibling information to be entered before parents are known.

Merge/move logic in `routes/familyTree.js` now carries sibling relationships with the other Family Tree relational data. Code that moves, merges, archives, deletes, or remaps people must account for `FTSiblingT`.

### Other architectural notes

- Relationship integrity often depends on route logic in addition to SQL constraints.
- Merge and archive features are data-integrity-sensitive operations.
- Image/profile upload requests use Family Tree-specific multipart handling.
- `r2Storage.js`, AWS S3-compatible libraries, presigned URLs, and `sharp` support image/file workflows.
- Family Tree HTML pages and companion `FT*.js` rendering modules must follow the same sanitization and safe-output standards as the rest of WA.
- The Family Tree API is now guarded by the `family_tree` subscription app key.

---


## 10. Town Notification Native App (TNNA)

### 10.1 Purpose and native architecture

TNNA is the Android-native Town Notification application under `TNNA/`. Capacitor packages the UI from `TNNA/public/`, while native Java components implement capabilities that a normal browser page cannot reliably provide during a ride:

```text
TNNA/public/index.html
    |
    +-- TnnaAccount plugin -> device UUID + Android Keystore encrypted refresh token
    |
    +-- TownLocation plugin -> runtime permission checks + service control/status
                                |
                                v
                        TownLocationService
                                |
                                +-- GPS / network LocationManager updates
                                +-- BoundaryIndex local named-area lookup
                                +-- Android TextToSpeech
                                +-- foreground TN status notification
```

Current release identifiers:

```text
applicationId = com.wonderfulapps.townnotification
versionCode   = 2
versionName   = 1.1
historical V1.1 config version = 1.1.0 (not current release authority)
apiBaseUrl     = https://wonderfulappscompany.com
```

The native monitoring service uses GPS plus the network location provider when available. A cached last-known position is used only when it is no more than 30 seconds old. Monitoring runs as an Android foreground location service and is designed to continue when Ride with GPS or another application is in front and while the screen is off.

The service retains legacy `LocationListener` callbacks required by Android 8. Those callbacks are part of the supported-device compatibility baseline.

### 10.2 Local boundary lookup and speech

Named-area determination is local to the installed app through `BoundaryIndex`. TNNA does not need a ride-time reverse-geocoding API call to determine the current town/city. When the named area changes, native TTS speaks:

```text
You have entered: <area>
```

When no named town/city is found, monitoring continues silently. The earlier V1.1 design did not announce counties; verify the current native code if relevant.

Speech uses Android `TextToSpeech` with `USAGE_ASSISTANCE_NAVIGATION_GUIDANCE` and `CONTENT_TYPE_SPEECH`. The service tracks TTS initialization, queue/start/completion, retry, and error status for display in the UI. Bluetooth/Android Auto output still depends partly on Android/car audio routing and should be tested on target hardware after speech-related changes.

### 10.3 WA account integration and persistent login

TNNA shares the existing Wonderful Apps account system:

```text
POST /users/register            optional new account creation
POST /users/login               username/password + send 6-digit email code
POST /tnna/verify-code          finish TNNA login; create native session
POST /tnna/refresh              rotate refresh token; issue new access JWT
POST /tnna/logout               revoke refresh token
GET  /tnna/me                   current TNNA account information
PUT  /tnna/update-email-preference
```

The TNNA access JWT lasts 8 hours. Refresh tokens are configured for 180 days and are rotated after every successful refresh. MySQL stores only a SHA-256 token hash. The native plaintext refresh token is AES/GCM-encrypted with a key in `AndroidKeyStore`; JavaScript/localStorage does not store the refresh credential. A generated UUID identifies the device and is checked during refresh.

If the refresh call cannot reach the server, TNNA can continue in offline authenticated mode for up to 30 days from the last successful online authentication. A server HTTP 401 is treated differently: the invalid/expired saved login is cleared and the user must authenticate again.

Explicit Log Out attempts server revocation and clears the local secure refresh token and offline identity state.

### 10.4 Server-side TNNA data

TNNA adds four database tables:

- `TNNAUserT` — WA user linkage, update-email opt-in, first registration, last seen;
- `TNNADeviceT` — device ID, user, platform, app/version information, first/last seen;
- `TNNARefreshTokenT` — hashed rotating refresh tokens, expiry/use/revocation state;
- `TNNAVersionT` — current version code/name, minimum supported code, download URL, release notes/date.

The native location service is intentionally local. Account/device/version data are sent to WA; precise ride coordinates and ride history are not part of the TNNA server data model.

### 10.5 Version detection and update path

`GET /tnna/version` exposes the current server release metadata. After login/session restore, the native UI checks this endpoint. If the returned `versionCode` is higher than the installed `TNNA_CONFIG.versionCode`, an update panel is shown and **Download Update** opens the configured `TownNotice.html` download page.

A release must keep four pieces synchronized:

```text
TNNA/android/app/build.gradle     versionCode + versionName
TNNA/public/config.js             version + versionCode
TNNAVersionT                      server current-version metadata
httpdocs/downloads/tnna/...apk    signed downloadable APK
```

The package ID and permanent signing key must remain unchanged for Android to perform an in-place update. `keystore.properties` and signing passwords remain local/ignored.

### 10.6 Update notifications and administration

TNNA includes a specific opt-in for important native-app update emails. The preference can be selected during TNNA verification or changed later. Changes flow through the central notification consent history.

Administrator endpoints:

```text
GET  /tnna/admin/users
POST /tnna/admin/send-update
```

The user listing includes device/version information. The send-update endpoint emails eligible TNNA users who opted in and links them to the current `TNNAVersionT.DownloadUrl`.

### 10.7 Historical V1.1 tested baseline

As of October 9, 2026, V1.1 has been tested on Android 15 and Android 8. The validation baseline includes email verification, persistent login after app close and full phone restart, foreground/background location monitoring, spoken town announcements, and road testing while Ride with GPS is also used. Android recognized the signed V1.1 APK as an update to V1.0.

---
## 11. Authentication and Frontend Security

Typical authenticated flow:

```text
User login
   |
   v
POST /users/login
   |
   +-- validate credentials
   +-- bcrypt comparison
   +-- send email verification code
   v
POST /users/verify-code
   |
   +-- verify code
   +-- create development entitlement once, if eligible
   +-- issue JWT (8h)
   +-- return redirect destination
   v
Browser stores token
   |
   v
Protected request
Authorization: Bearer <token>
   |
   +-- authenticateToken
   +-- requireAppAccess(appKey), when applicable
   +-- route-specific ownership / validation
   v
Database operation
```

Security requirements:

- Passwords are never stored in plaintext.
- JWT secrets and other credentials remain in environment variables.
- User-owned queries must be filtered/validated by `UserID`.
- Subscription access does not replace ownership checks.
- SQL must be parameterized.
- Sensitive values must not be written to logs.
- File/image access must respect Family Tree/user authorization rules.
- Frontend controls supplement but do not replace backend security.

### Input sanitization

Applicable WA pages use DOMPurify and:

```text
httpdocs/js/inputSanitizer.js
```

Sanitize reusable free-text values where applicable. Do not sanitize passwords.

### Safe output rendering

Treat data as potentially untrusted when it originates from:

- user input;
- the database;
- backend/API responses;
- third-party/external APIs.

Prefer:

```text
plain text -> DOM element -> textContent
```

If structured markup is necessary, escape or sanitize untrusted interpolated values.

Raw untrusted values must not be inserted directly into:

```text
innerHTML
outerHTML
insertAdjacentHTML
document.write
```

Dynamic `src` and `href` values must also be constrained or validated.

---

## 12. Request Processing

A subscription-controlled API request follows:

```text
Browser / PWA / native WebView
  -> frontend input sanitization where applicable
  -> CORS
  -> body parsing / multipart handling
  -> authenticateToken
  -> requireAppAccess(appKey)
  -> route-specific authorization and validation
  -> database operation / transaction
  -> JSON response
  -> safe frontend rendering
  -> logging/error handling
```

Family Tree multipart uploads remain a special case: `server.js` bypasses the general no-file multipart parser for matching `/familytree/` multipart requests so the Family Tree route can use its own upload middleware.

---

## 13. Transaction Guidance

Transactions should be used whenever multiple writes form one logical operation.

Important examples include:

- Promo-code redemption
- Weight plus activity-link inserts
- Budget parent/recurrence/detail changes
- Family Tree person/relationship changes
- Family Tree sibling/parent/partner migration during merges
- Merge operations
- Archive operations
- Multi-table deletes

The transaction boundary should cover the complete logical unit of work.

---

## 14. HTML / Frontend Source Standard

### Pretty formatting is mandatory

All `.html` files in WonderfulApps must remain **pretty formatted and human-readable**.

Required standard:

- Consistent indentation throughout the file
- Prefer 2 spaces per nesting level unless an existing page uses another consistent convention
- Nested HTML tags on readable separate lines
- Correct indentation of child elements
- Readable attribute layout
- Properly formatted embedded CSS
- Properly formatted embedded JavaScript
- No minified source HTML/CSS/JavaScript
- No long single-line page markup
- When an HTML page is edited, format the whole file before completion

Formatting must never change element IDs, `name` attributes, route URLs, script behavior, event bindings, payload names, or selectors used by JavaScript.

### Light-mode compatibility

Every WA HTML page should retain:

```html
<meta name="color-scheme" content="only light">
```

and:

```css
:root {
  color-scheme: only light;
}
```

This prevents browser-generated dark-mode recoloring from altering the intended design.

---

## 15. Frontend Design and API Contract

- Preserve existing page appearance unless redesign is requested.
- Use current WA navigation/header/footer patterns where practical.
- Preserve exact API parameter names and expected response shapes.
- Use the current JWT mechanism for authenticated calls.
- Subscription-aware pages should call the subscription API rather than independently re-implementing plan logic.
- Disabled frontend controls do not replace backend entitlement checks.
- Maintain safe rendering for subscription plan names, app names, promo responses, and other database-derived content.
- Maintain page-name capitalization used by existing links.

---

## 16. Current Package Baseline

Current `package.json` identifies WonderfulApps version `1.0.0`.

Important dependencies include:

| Package | Version expression |
|---|---:|
| Express | `^5.1.0` |
| mysql2 | `^3.14.1` |
| jsonwebtoken | `^9.0.2` |
| bcrypt | `^6.0.0` |
| express-validator | `^7.2.1` |
| cors | `^2.8.5` |
| dotenv | `^16.5.0` |
| axios | `^1.13.5` |
| multer | `^2.0.1` |
| winston | `^3.17.0` |
| morgan | `^1.10.0` |
| resend | `^6.4.2` |
| sharp | `0.33.5` |
| yahoo-finance2 | `^2.13.4` |
| @aws-sdk/client-s3 | `3.750.0` |

Check `package.json` before changing dependency assumptions.

---

## 17. Deployment and Environment

See `README.md` §4 for current production/test checkpoints and hosting strategy. The inspected `.node-version` is `24.22.1`; `package.json` declares `npm start` as `node server.js`, `npm run dev` as `nodemon server.js`, and a placeholder `npm test`. These are not authorization to start servers or run live tests.

The inspected `services/stage6Environment.js` requires explicit environment mode, exact origin, and for production a release gate, approved database/user, TLS and bounded pool size. Local/staging allowlist includes legacy `wapps_test`, `wapps_test_v2` **and `wapps_production_v2`**. This is a source observation requiring separate disposition; use isolated test credentials and explicitly verify intended database identity before testing. Production uses the approved public origin, staging requires `https://wapps-stage6-test.onrender.com`, and local requires `http://localhost:8080`. The source also defines legacy CORS origins; those are not current public deployment URLs or proof of active CORS behavior. Inspect actual route/middleware usage if relevant.

Keep DB credentials, JWT secrets, `ADMIN_USERNAME`, Resend/API and storage credentials in environment-specific configuration, never in committed source or browser JavaScript. The inspected `package.json` includes Resend; HTTPS-based email is the established hosting-independent design. Verify actual email implementation only when affected. Subscription and development entitlement data belong in the database under the existing architecture.

## 18. Static Files and Caching

`server.js` serves `httpdocs/` as static content.

Current behavior includes:

- ordinary static assets may be cached;
- HTML files use `Cache-Control: no-cache`;
- service-worker content is served in a way intended to avoid stale development behavior;
- manifest content type is set appropriately.

When diagnosing apparent frontend inconsistency, distinguish:

- browser cache;
- service-worker cache;
- stale deployed file;
- stale backend deployment;
- current subscription/API state.

---

## 19. Project Structure

```text
WonderfulAppProduction/
├── server.js
├── dbConnection.js
├── utils.js
├── logger.js
├── morgan.js
├── send_email.js
├── r2Storage.js
├── package.json
├── package-lock.json
├── wapps_production_v2_Dump.sql
├── subscription_schema.sql
├── CLAUDE.md
├── TechSummary.md
├── routes/
│   ├── activities.js
│   ├── budget.js
│   ├── etf.js
│   ├── familyTree.js
│   ├── notifications.js
│   ├── geocode.js
│   ├── interestEarned.js
│   ├── subscriptions.js
│   ├── track.js
│   ├── users.js
│   ├── weightActivities.js
│   └── weights.js
├── services/
│   ├── notificationService.js
│   └── subscriptionService.js
├── middleware/
│   ├── auth.js
│   ├── handleValidationErrors.js
│   └── subscriptionAccess.js
├── httpdocs/
│   ├── home.html
│   ├── login.html
│   ├── register.html
│   ├── subscription.html
│   ├── SubControl.html
│   ├── track.html
│   ├── FTAncestor.html
│   ├── FTPerson.html
│   └── js/
│       ├── inputSanitizer.js
│       ├── FTPerson.js
│       └── FTOneTreeMerge.js
├── TNNA/
│   ├── public/
│   │   ├── config.js
│   │   └── index.html
│   └── android/
├── docs/
├── logs/
└── skills/
```

This is intentionally a high-level architecture view rather than a complete inventory.

---

## 20. Development Checklist

```text
[ ] Read current source files before editing
[ ] Check exact table/column names in the current intended-environment dump
[ ] Identify whether the feature is subscription-controlled
[ ] Check the correct AppT.AppKey and plan requirement
[ ] Check UserID ownership rules
[ ] Check backend validation
[ ] Use parameterized SQL
[ ] Use a transaction for multi-write operations
[ ] Preserve Family Tree sibling/parent/partner integrity where applicable
[ ] For split/current-tree changes, test refresh and logout/login persistence
[ ] Confirm viewing a separated Tree does not implicitly switch or merge Trees
[ ] Preserve input sanitization
[ ] Preserve safe output rendering
[ ] Preserve light-mode declarations
[ ] Pretty-format the entire edited HTML file
[ ] Test allowed and denied subscription paths
[ ] Test expired entitlement behavior where relevant
[ ] Test promo-code limits/duplicate redemption when promo logic changes
[ ] Refresh the appropriate environment-specific reference dump after authorized schema changes (SQL dumps are Git-ignored)
[ ] For TNNA releases, synchronize build.gradle, public/config.js, TNNAVersionT, and the signed APK
[ ] Preserve the TNNA package ID and permanent signing key for in-place updates
[ ] Re-test Android 8 after native location-service changes
[ ] Verify persistent login survives app close/reopen and device restart
[ ] Update CLAUDE.md / TechSummary.md for architectural changes
```

---

## 21. Current Documentation Principles

1. Current executable code is authoritative for behavior.
2. the latest environment-specific SQL dump is a historical/Drive database schema reference, not proof of the current intended environment schema; verify a fresh authoritative export/inspection before designing changes. Database dumps are not automatically Git-tracked deployable migration files.
3. `subscription_schema.sql` documents/creates the subscription subsystem, but does not replace the full SQL dump as database authority.
4. Subscription access is server-enforced.
5. Plan hierarchy is data-driven through `SubscriptionPlanT.PlanLevel`.
6. First-login development entitlement must only be created once.
7. Free development entitlements must be capable of ending globally after development.
8. Promo redemption is a transactional operation.
9. Family Tree sibling relationships are first-class data and must survive relationship-sensitive operations.
10. Family Tree current/default status (`IsActive`) is distinct from retained membership in separated Trees.
11. Entering/viewing a separated Tree must not be treated as a merge operation.
12. User ownership remains separate from subscription eligibility.
13. Frontend sanitization and safe rendering are mandatory defense-in-depth controls.
14. HTML source remains pretty formatted.
15. WA currently uses an intentional light visual design.
16. Native/WebView packaging must preserve the same security rules.
17. TNNA uses the existing WA identity with an 8-hour access JWT plus rotating device-bound refresh credentials; plaintext refresh tokens belong only in Android Keystore-protected storage.
18. TNNA town/city lookup and ride monitoring are local; do not add server GPS/ride-history collection without an explicit architecture/privacy decision.
19. TNNA release version metadata must stay synchronized across Android build configuration, `public/config.js`, `TNNAVersionT`, and the signed downloadable APK.
20. Keep the TNNA package ID/signing key stable for ordinary in-place updates.
21. Record major architecture changes in both `CLAUDE.md` and `TechSummary.md`.
22. Instructions for Budget global Description dropdown values: Budget global Description dropdown values are controlled by BudgetDescriptionT. Before changing global Budget descriptions, review docs/ BudgetDescription_Global_List.sql. Do not hard-code global Description values in HTML forms.
23. HTML Formatting Standard: All new or revised HTML files must be saved in readable, pretty-formatted form. Do not minify or compact HTML, CSS, or inline JavaScript. Formatting changes must preserve existing functionality, IDs, classes, event handlers, script references, and page structure.

---


## Family Tree Phase 1 and Phase 2 — October 2026 Implementation Record

**Source of truth:** Google Drive current `httpdocs/`, `httpdocs/js/`, `routes/`, `server.js`, and the latest environment-specific SQL dump. The phase headings here refer specifically to the October 10–12 Family Tree work, not older Family Networking or One Tree Merge development.

### Phase 1 — Favorite Pets and introductory Family Tree labels

- `home.html` Family Tree button includes **with Networking**, **Privacy Locks**, and **Favorite Pets**. Contact Us button includes **Suggestions, Comments, Inquiries**. Those introductory button/text adjustments require no database or backend migration.
- `httpdocs/FTPerson.html` contains a **FAVORITE PETS** section between PERSON and BIOLOGICAL PARENTS; UI describes a **four-pet limit** and displays picture, birth/death, age, name/edit, and comment fields.
- `httpdocs/js/FTPets.js` implements the pet-related client interactions; `routes/familyTree.js` contains the pet list/create/update/delete endpoints and picture upload/removal endpoints (`/persons/:id/pets` and `/persons/:id/pets/:petID/picture`).
- `FTPetT` in the latest environment-specific SQL dump stores `PersonID`, pet name, birth/death details, a **varchar(500)** comment, picture storage key, and auditing fields. The interface limits pictures to **one per pet** and comments to 500 characters.
- **Follow-up verification:** exercise pet associations and picture-storage lifecycle across Person moves, tree splits, merges, and deletes; do not claim these pathways fully tested based solely on the pet CRUD implementation.

### Phase 2 — Person Privacy Locks

- The controls use **GO PRIVATE** as a toggle; unchecking means **GO PUBLIC**. Avoid adding a separate `Public` checkbox or contradicting the user-facing instructions.
- The request flow in `httpdocs/js/FTPrivacy.js` and `routes/ftPrivacy.js` supports requesting a privacy-state change, approval/decline by the verified primary contact email, and private-person key entry. Privacy does not change just because the request was submitted.
- Approval requests have a **24-hour** expiration in the current route. A valid private key is required for **each fresh private Person-page opening**; a prior unlock is not a permanent bypass. The route creates a per-visit page token, and server-side protected data access must enforce that token rather than trusting client controls or a direct URL.
- An administrator exception exists in the current backend; maintain it without bypassing the normal protections for other users. Incorrect key attempts are logged.
- Current implementation files include `routes/ftPrivacy.js`, `httpdocs/js/FTPrivacy.js`, `httpdocs/FTPrivacyVerification.html`, `httpdocs/FTPerson.html`, and `server.js` routing.
- The schema already includes `FTPersonPrivacyT`, `FTPrivacyRequestT`, `FTPrivacyAttemptT`, and `FTPrivacyUnlockT`. **No SQL schema changes are requested or generated for this documentation update.** Do not store private keys in a browser or expose them through unrestricted endpoints; verify this remains true when changing the implementation.
- **Test checklist:** anonymous/direct URL behavior, signed-in non-administrator access, private key rejection/acceptance, close-and-reopen requiring a fresh code, request approval/decline/expiration, protected API calls without a valid page token, administrator access, and person/tree ownership rules. Existing code evidence does not substitute for completed end-to-end test results.

### Shared animated development notices (October 13)

- The accepted Draft 6 design places **Under Construction** at left and **Development Stage** at right in lightly red-backed labels above the existing page title.
- CSS-only, **10-second repeating stepped animation**: initially large/bold/visible; shrinks and fades during the first five seconds, then grows/brightens over the next five. Mobile labels scale smaller; hold header geometry stable and keep the gap immediately below the labels tight (Draft 6 corrected excess space).
- `home.html` was the approved prototype; the same design was prepared for `weighIn.html`, `amortization.html`, `propertyInfo.html`, `InterestEarned.html`, `TownNotice.html`, `etf.html`, `budget.html`, `FamilyTree.html`, `FamilyTree2.html`, `subscription.html`, `notificationPreferences.html`, and `ContactUs.html`.
- Changes are presentation-only. Preserve existing main titles, form controls, JavaScript and routing; do not infer production deployment from prepared replacement files alone.

---

*End of TechSummary.md*
