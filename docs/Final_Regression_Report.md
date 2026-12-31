# CampusConnect 360 — Final Regression Report

- **Date**: `2026-12-31`
- **Target Org**: `CampusConnect` (`00Dbm0000180OwZEAU`, API `68.0`)
- **Branch**: `feature/phase-11-5-migration-hardening` (base `0d34cde`)
- **Live Apex Trigger Check**: `ApplicationTrigger` = **`Active`** (`01qbm00000C25XlAAJ`)
- **Bypass Permission Check**: `Bypass_Validation` `SetupEntityAccess` count = **`0`**

## 1. Live Apex Regression Suite — Run `707bm00001jjxYp`
| Metric | Value |
|---|---|
| Total Tests Executed | `18` (`15` test methods + `3` `@testSetup`) |
| Passed / Failed | **`17` Passed / `1` Failed** (`94%` pass rate) |
| Test-Run Code Coverage | **`94%`** (`497 / 530` lines) |
| Org-Wide Coverage | **`75%`** |

### Failure Found (`DEF-09`, New Regression from Phase 11.5)
- **Method**: `ApplicationFrameworkTest.testFactoryHelpersForRemainingObjects`
- **Error**: `System.DmlException: Insert failed. First exception on row 0; first error: REQUIRED_FIELD_MISSING, Required fields are missing: [Document_Type_Code__c]: [Document_Type_Code__c]`
- **Root Cause**: `TestDataFactory.createDocumentType` (line 124) predated Phase 11.5's live deployment of required field `Document_Type__c.Document_Type_Code__c`.
- **Safe Local Fix Applied (NOT deployed live)**: Added `Document_Type_Code__c = nextCode('DOC')` in `force-app/main/default/classes/TestDataFactory.cls`.
- **Dry-Run Verification**: **`0Afbm00000tu7yPCAQ`** (`checkOnly=true`, `1/1` component) — **`ApplicationFrameworkTest` `5 / 5` PASS** (`0` failures). Awaiting explicit approval to deploy live.

### Per-Class Code Coverage (`707bm00001jjxYp`)
| Class / Trigger | Covered % | Lines Covered / Total |
|---|---:|---:|
| `ApplicationTrigger` | `100%` | `4 / 4` |
| `BacklogRule` | `100%` | `10 / 10` |
| `EligibilityContext` | `100%` | `9 / 9` |
| `EligibilityResult` | `100%` | `28 / 28` |
| `EntranceScoreRule` | `100%` | `12 / 12` |
| `MinimumCgpaRule` | `100%` | `10 / 10` |
| `MinimumQualifyingRule` | `100%` | `14 / 14` |
| `ProgrammeAllowedRule` | `100%` | `10 / 10` |
| `ThresholdRule` | `100%` | `7 / 7` |
| `MeritListJob` | `96%` | `43 / 45` |
| `DriveBoardController` | `95%` | `119 / 125` |
| `EligibilityInvocable` | `95%` | `19 / 20` |
| `AgeLimitRule` | `93%` | `14 / 15` |
| `ProgrammeSeatUtilizationService` | `93%` | `13 / 14` |
| `ApplicationTriggerHandler` | `92%` | `67 / 73` |
| `EligibilityEngine` | `92%` | `46 / 50` |
| `ApplicationSharingService` | `86%` | `63 / 73` |
| `InternationalDocumentRule` | `82%` | `9 / 11` |

## 2. LWC & Browser Testing
- `package.json` includes `sfdx-lwc-jest`, but **0 `__tests__` files** exist under `force-app/main/default/lwc/` (`driveBoard`, `driveFilters`, `studentCard`).
- Browser-level UI smoke testing was **NOT performed** (`DEF-05` remains `OPEN`).

## 3. XML & Migration CSV Validation
- **Project XML files**: **`215` total, `0` invalid**.
- **Migration validation (`validate_migration_idempotency.ps1`)**: Exit `0`, **`391` records** across 7 CSVs, byte-for-byte SHA-256 determinism passed, `0` duplicate keys, `0` orphan references, local upsert simulation Run 1=`391` insert / Run 2=`0` insert + `391` update / `0` unexpected overwrites. *(Local simulation only; live API import NOT performed.)*

## 4. Flow Status
- All 4 deployed Phase 6 Flows remain **`Draft`** (not activated). 5 Flows remain deferred.
