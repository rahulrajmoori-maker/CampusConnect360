# CampusConnect 360 — Skillwallet Evidence Register

Track only **genuine, verified evidence** captured directly from `CampusConnect` (`00Dbm0000180OwZEAU`) or local project execution. Never add placeholder or fabricated results.

## 1. Evidence Folder Structure

| Folder | Purpose |
|---|---|
| `docs/skillwallet/requirements/` | Official Skillwallet brief, rubrics, and user-provided requirement docs |
| `docs/skillwallet/screenshots/` | Lightning UI, Schema Builder, Dynamic Forms, and app screenshots |
| `docs/skillwallet/apex-tests/` | Raw `sf apex run test` logs and coverage reports |
| `docs/skillwallet/flow-evidence/` | Flow builder diagrams, debug runs, and fault-path evidence |
| `docs/skillwallet/lwc-evidence/` | `driveBoard`, `studentCard`, `driveFilters` UI/interaction captures |
| `docs/skillwallet/security-evidence/` | Profiles, Permission Sets, OWD, queues, sharing rules, `runAs` logs |
| `docs/skillwallet/reports/` | Exported report outputs & `CampusConnect Command Centre` screenshots |
| `docs/skillwallet/demo/` | Demo script and walkthrough artifacts |
| `docs/skillwallet/submission/` | Final packaged deliverables for Skillwallet evaluation |

## 2. Recorded Evidence Index

| Evidence ID | Phase | Category | Description | Reference / Deploy ID | Verified On | Status |
|---|---:|---|---|---|---|---|
| **EV-001** | 0 | Baseline | Pre-deployment Git checkpoint (`master`) | Commit `e696f1e` (41 files) | 2026-12-30 | Verified |
| **EV-002** | 0 | Validation | Batch 1 dry-run validation (`Campus__c` & `Programme__c`, API `68.0`) | Deploy ID `0Afbm00000tnSBZCA2` (25/25) | 2026-12-30 | Verified |
| **EV-003** | 0 | Org Audit | Live org limits & license audit (`DataStorageMB` 5/5 MB, `Salesforce` 4/4 used, `Salesforce Platform` 0/6 used) | `CampusConnect` (`00Dbm0000180OwZEAU`) | 2026-12-30 | Verified |
| **EV-004** | 0 | Docs | Phase 0 architecture suite & closure audit | Commit `7a286ad` (`docs/*.md`) | 2026-12-30 | Verified |
| **EV-005** | 1 | Deployment | Live Batch 1 deployment (`Campus__c`, `Programme__c`, API `68.0`) | Deploy ID `0Afbm00000tnk3dCAA` (25/25) | 2026-12-30 | Verified |
| **EV-006** | 1 | Post-Deploy Audit | Live Metadata API retrieve confirming all 23 custom fields, `Country__c`→`State__c` dependency, `Campus_Director__c` Lookup, `Programme__c.Campus__c` Master-Detail, `ControlledByParent` sharing (hidden fields confirmed FLS-only) | `phase1-retrieve/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-007** | 2 | Validation | Scoped dry-run for 8 remaining custom objects (`Document_Type__c`, `Application__c`, `Application_Document__c`, `Interview__c`, `Scholarship__c`, `Placement_Drive__c`, `Drive_Programme__c`, `Drive_Application__c`) | Deploy ID `0Afbm00000tnXmMCAU` (53/53, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-008** | 2 | Completeness Audit | Field-by-field XML audit across all 10 custom objects (78 XML files, 0 invalid); confirmed relationships, formulas, auto-numbers, and deferred items | `docs/Phase_2_Final_Completeness_Audit.md` | 2026-12-30 | Verified |
| **EV-009** | 2 | Deployment | Live deployment of 8 Phase 2 custom objects (API `68.0`) | Deploy ID `0Afbm00000tnsvdCAA` (53/53) | 2026-12-30 | Verified |
| **EV-010** | 2 | Post-Deploy Audit | Live Metadata API retrieve confirming all 8 objects, 45 custom fields, relationships, formula, AutoNumbers, and sharing models | `phase2-retrieve/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-011** | 2.5 | Validation | Conflict inspection + XML validation + scoped dry-run for `Contact` (6 fields), `Account` (`Company` RT + 1 field), `User` (1 field) | Deploy ID `0Afbm00000tnLy6CAE` (9/9, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-012** | 2.5 | Deployment | Live deployment of 9 standard object extension components (API `68.0`; preflight dry-run `0Afbm00000tnU3iCAE`) | Deploy ID `0Afbm00000tnw6PCAQ` (9/9) | 2026-12-30 | Verified |
| **EV-013** | 2.5 | Post-Deploy Audit | Live Metadata API retrieve confirming all 6 `Contact` fields, `Account.Company` RT (`active: true`), `Account.Corporate_Identity_Number__c`, `Account.Industry` (`picklist`), `User.Is_Faculty__c` (`false`), and `Campus__c`/`Programme__c` unchanged (10 / 13 fields) | `phase25-verify/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-014** | 3 | Validation | XML check + API 68.0 scoped dry-run for 14 Phase 3 formula and roll-up summary fields (`Application__c`: 9, `Placement_Drive__c`: 4, `Campus__c`: 1) | Deploy ID `0Afbm00000tn8pcCAA` (14/14, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-015** | 3 | Deployment | Live deployment of 14 Phase 3 formula & roll-up summary fields (API `68.0`; preflight dry-run `0Afbm00000tnzlpCAA`) | Deploy ID `0Afbm00000tnj4MCAQ` (14/14) | 2026-12-30 | Verified |
| **EV-016** | 3 | Post-Deploy Audit | Live Metadata API retrieve verifying all 9 `Application__c`, 4 `Placement_Drive__c`, and `Campus__c.Total_Intake__c` definitions, roll-up filters, formulas, and `Programme__c` integrity (13 fields, Master-Detail) | `phase3-verify/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-017** | 4 | Validation | XML check + API 68.0 scoped dry-run for 21 Phase 4 UI components (7 tabs, 2 RTs, 3 compact layouts, 2 layouts, 2 paths, 2 Lightning Apps, 3 FlexiPages incl. Dynamic Forms on `Drive_Application_Record_Page`) | Deploy ID `0Afbm00000tn8xeCAA` (21/21, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-018** | 4 | Deployment | Live deployment of 21 Phase 4 UI components (API `68.0`; preflight dry-run `0Afbm00000to4FFCAY`) | Deploy ID `0Afbm00000to4dRCAQ` (21/21) | 2026-12-30 | Verified |
| **EV-019** | 4 | Post-Deploy Audit | Live Metadata API retrieve confirming both Lightning Apps, both active RTs, both active Paths, 3 compact layouts, 3 FlexiPages incl. `Drive_Application_Record_Page` Dynamic Forms `<visibilityRule>` | `phase4-verify/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-020** | 5 | Validation | XML check + API 68.0 scoped dry-run for `Bypass_Validation` custom permission + 19 validation rules across 6 objects | Deploy ID `0Afbm00000tntTWCAY` (20/20, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-021** | 5 | Deployment | Live deployment of `Bypass_Validation` + 19 validation rules (API `68.0`; preflight dry-run `0Afbm00000to7GLCAY`) | Deploy ID `0Afbm00000tnb6oCAA` (20/20) | 2026-12-30 | Verified |
| **EV-022** | 5 | Post-Deploy Audit | Live Metadata API retrieve verifying 19/19 rules `active=True` with `NOT($Permission.Bypass_Validation)` + SOQL confirming `Bypass_Validation` (`0CPbm00000171q1GAA`) has `0` `SetupEntityAccess` assignments | `phase5-verify/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-023** | 6 | Validation | Queue audit (`0` queues in org) + XML check + API 68.0 dry-run for 4 core Flows (`Application_Before_Save`, `Application_After_Save_Document_Checklist`, `Application_Document_After_Save`, `Walk_In_Application`) | Deploy ID `0Afbm00000tnZrOCAU` (4/4, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-024** | 6 | Deployment | Live deployment of 4 core Flows in `Draft` status (API `68.0`; preflight dry-run `0Afbm00000tnsduCAA`) | Deploy ID `0Afbm00000toAyzCAE` (4/4, `Draft`) | 2026-12-30 | Verified |
| **EV-025** | 6 | Post-Deploy Audit | Live Metadata API retrieve verifying all 4 Flows remain `status=Draft`, `apiVersion=68.0`, exact objects & trigger types | `phase6-verify/unpackaged.zip` | 2026-12-30 | Verified |
| **EV-026** | 7 | Validation | Live license/group audit (`Salesforce` 4/4, `Platform` 0/6, `0` existing queues/groups) + XML check + API 68.0 dry-run for 9 Phase 7 security components | Deploy ID `0Afbm00000toE6XCAU` (9/9, 0 invalid XML) | 2026-12-30 | Verified |
| **EV-027** | 7 | Deployment | Live deployment of 9 Phase 7 security components (API `68.0`; preflight dry-run `0Afbm00000toErJCAU`) | Deploy ID `0Afbm00000tnaNgCAI` (9/9) | 2026-12-30 | Verified |
| **EV-028** | 7 | Post-Deploy Audit | Live SOQL verification: 4 PS (`ModifyAllData=false`, `ViewAllData=false`), `Admissions_Head` PSG (2 PS), `International_Office` Regular group, 3 Queues (`Application__c`), `Bypass_Validation` = `0`, `PermissionSets` remaining `1,489/1,500` | `CampusConnect` live SOQL | 2026-12-30 | Verified |
| **EV-029** | 8 | Dry-Run & Apex Tests | Scoped API 68.0 dry-run for 43 Phase 8 components (`EligibilityEngine`, CMDT, Trigger/Handler, `MeritListJob`, `Merit_List_Published__e`, Sharing, SeatFill, Tests); `10/10` passing, **`93.33%`** coverage | Deploy ID `0Afbm00000toILRCA2` | 2026-12-30 | Verified |
| **EV-030** | 8 | Deployment | Live deployment of 43 Phase 8 components with `RunSpecifiedTests` (`EligibilityEngineTest`, `ApplicationFrameworkTest`); `10/10` passing, **`93.33%`** coverage | Deploy ID `0Afbm00000tpeF3CAI` (43/43) | 2026-12-30 | Verified |
| **EV-031** | 8 | Post-Deploy Audit | Live SOQL confirming `ApplicationTrigger` Active, 7 `Eligibility_Rule_Config__mdt` records active, Phase 7 `Bypass_Validation` count = `0`, 4 PS intact | `CampusConnect` live SOQL | 2026-12-30 | Verified |
| **EV-032** | 9 | Dry-Run & Apex Tests | Scoped API 68.0 dry-run for 6 Phase 9 components (`driveBoard`, `studentCard`, `driveFilters`, `DriveFilterChannel`, `DriveBoardController`, test); `4/4` passing, **`95.2%`** coverage | Deploy ID `0Afbm00000tphJNCAY` | 2026-12-30 | Superseded by EV-033 |
| **EV-033** | 9 | Security Remediation | Restored `WITH USER_MODE` / `AccessLevel.USER_MODE` + `with sharing` in `DriveBoardController`; added `System.runAs()` CRUD/FLS denial & sharing tests; **`5/5` passing, `95.2%` coverage** | Deploy ID `0Afbm00000tp9ZSCAY` | 2026-12-31 | Verified |
| **EV-034** | 9 | Deployment | Live deployment of 6 Phase 9 components with `RunSpecifiedTests` (`DriveBoardControllerTest`); **`5/5` passing, `95.2%` coverage** | Deploy ID `0Afbm00000tplV3CAI` (6/6) | 2026-12-31 | Verified |
| **EV-035** | 9 | Post-Deploy Audit | Live org verification confirming `driveBoard`, `driveFilters`, `studentCard`, `DriveFilterChannel`, `ApplicationTrigger` (`Active`), and Phase 7 `Bypass_Validation` count = `0` | `CampusConnect` live metadata | 2026-12-31 | Verified |
| **EV-036** | 10 | Validation | Live record count check (`0` records across custom objects) + XML check + API 68.0 dry-run for 9 Phase 10 analytics components (2 folders, 6 reports, `CampusConnect_Command_Centre` dashboard with 7 components) | Deploy ID `0Afbm00000tpoj3CAA` (9/9, 0 invalid XML) | 2026-12-31 | Verified |
| **EV-037** | 10 | Completeness Audit | Gap analysis of all 7 required dashboard KPIs against live schema, Lookup constraints, FLS, Custom Report Types, and missing `Offer_Accepted_Date__c` | `docs/Phase_10_Dashboard_Completeness_Audit.md` | 2026-12-31 | Verified |
| **EV-038** | 11 | Migration Prep | Generated & validated 7 synthetic CSV datasets (`391` total records, `0` validation/referential errors) + `scripts/data/generate_migration_csvs.ps1` | `data/*.csv`, `docs/Data_Migration_Guide.md` | 2026-12-31 | Verified |
| **EV-039** | 12 | Apex Regression | Live `sf apex run test` across all 3 CampusConnect test classes (`EligibilityEngineTest`, `ApplicationFrameworkTest`, `DriveBoardControllerTest`): **`15/15` passing**, 82%–100% per class | Run ID `707bm00001jcUMb` | 2026-12-31 | Verified |
| **EV-040** | 12 | QA & UAT Docs | Created `QA_Test_Report.md`, `QA_Defect_Register.md` (`8` items), `UAT_Test_Cases.md` | `docs/QA_*.md`, `docs/UAT_Test_Cases.md` | 2026-12-31 | Verified |
| **EV-041** | 13 | Final Delivery & Secret Audit | Created root `README.md` + 7 final delivery docs; secret scan clean (`0` matches across `288` tracked files) | `README.md`, `docs/Release_Summary.md`, `docs/Secret_Scan_Report.md` | 2026-12-31 | Verified |
| **EV-042** | 11.5 | Migration Hardening | Added local External IDs (`Document_Type_Code__c`, `Migration_Key__c`), updated deterministic CSV generator (`391` rows), passed SHA-256 determinism, uniqueness, referential & local upsert idempotency simulation (`0` errors, `0` unexpected overwrites); created execution plan | `scripts/data/validate_migration_idempotency.ps1`, `docs/Data_Migration_Execution_Plan.md` | 2026-12-31 | Verified (Local Only) |
| **EV-043** | 11.5 | Schema Deployment | Live API 68.0 deployment of `Document_Type__c.Document_Type_Code__c` (`00Nbm00004QTi6IEAT`) and `Application__c.Migration_Key__c` (`00Nbm00004QTi6HEAT`); dry-run `0Afbm00000tu465CAA`, retrieved XML & AutoNumber `APP-{000000}` verified; record counts unchanged (`Account=6`, `Contact=5`, custom=`0`) | Deploy ID `0Afbm00000tu4PRCAY` (2/2) | 2026-12-31 | Verified |
| **EV-044** | Final Audit | Regression & Dry-Run | Live Apex regression `707bm00001jjxYp` (`17/18`, caught `DEF-09` in `TestDataFactory`); local fix passed dry-run `0Afbm00000tu7yPCAQ` (`5/5` `ApplicationFrameworkTest`); `215/215` XML valid; `git remote -v` empty (stopped before push) | `docs/Final_*.md` | 2026-12-31 | Verified |
| **EV-045** | Release | `DEF-09` Fix & Full Regression | Deployed `TestDataFactory.cls` live (`0Afbm00000tuCZtCAM`, check-only `0Afbm00000ttkAcCAI`); full live Apex regression **`707bm00001jm2TJ` (`18/18` PASS, `100%`, `94%` test-run / `75%` org-wide)**; `ApplicationTrigger` Active; `Bypass_Validation`=`0`; Phase 10/11 & GitHub readiness docs completed | `docs/Phase_10_Final_Audit.md`, `docs/Migration_*.md`, `docs/GitHub_Publication_Report.md` | 2026-12-31 | Verified |
