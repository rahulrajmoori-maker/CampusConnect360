# CampusConnect 360 — Skillwallet Requirements Traceability

> **Important**: Only project requirements explicitly provided by the user are mapped below. Official external Skillwallet rubric/submission requirements not yet supplied are marked **`UNCONFIRMED`** and must be populated once the official Skillwallet brief is provided.

## 1. Confirmed Project Requirements Traceability

| ID | Requirement / Module | Salesforce Feature | Technical Skill | Phase | Metadata / Source Path | Testing Method | Evidence Required | Status |
|---|---|---|---|---:|---|---|---|---|
| **SW-01** | Admissions — Campus & Programme Foundation | Custom Objects, External ID, Dependent Picklist, Master-Detail | Data Modeling & API 68.0 | 1 | `force-app/main/default/objects/Campus__c`, `Programme__c` | Live deploy + Metadata retrieve | Deploy `0Afbm00000tnk3dCAA`, retrieved XML | **Deployed & Verified** |
| **SW-02** | Remaining 8 Custom Objects | Custom Objects, AutoNumber, Junction, Lookups, Master-Detail, Formula | Relational Data Modeling | 2 | `force-app/main/default/objects/*` (8 objects, 53 XML files) | Live deploy + Metadata retrieve | Deploy `0Afbm00000tnsvdCAA` (53/53), retrieved XML | **Deployed & Verified** |
| **SW-02B** | Standard Object Extensions (`Contact`, `Account`, `User`) | External IDs, Lookup, Record Type, Checkbox | Standard Object Extension | 2.5 | `objects/{Contact,Account,User}` (9 XML files) | Live deploy + Metadata retrieve | Deploy `0Afbm00000tnw6PCAQ` (9/9), retrieved XML | **Deployed & Verified** |
| **SW-03** | Formulas, Roll-Ups & Seat Utilization | Formula fields, Roll-Up Summary (`SUM/COUNT/MAX`), Apex aggregate design | Declarative & Bulk Apex Design | 3 | `objects/{Application__c,Placement_Drive__c,Campus__c}/fields/*` (14 XML files) | Live deploy + Metadata retrieve | Deploy `0Afbm00000tnj4MCAQ` (14/14), retrieved XML | **Deployed & Verified** *(Apex seat-fill deferred to Phase 8; Phase 6 Flow must filter `Required_For__c`)* |
| **SW-04** | Lightning Apps, Layouts & Dynamic Forms | 2 Apps, 7 Tabs, 2 RTs, 2 Layouts, 3 Compact Layouts, 2 Paths, 3 FlexiPages (Dynamic Forms) | Lightning App Builder | 4 | `applications/`, `tabs/`, `layouts/`, `pathAssistants/`, `flexipages/` (21 XML files) | Live deploy + Metadata retrieve | Deploy `0Afbm00000to4dRCAQ` (21/21), retrieved XML | **Deployed & Verified** *(manual UI screenshots & org-default activation pending)* |
| **SW-05** | Validation Rules & Bypass Permission | 19 Validation Rules + `Bypass_Validation` Custom Permission | Declarative Data Integrity | 5 | `customPermissions/`, `objects/*/validationRules/` (20 XML files) | Live deploy + retrieve + SOQL check | Deploy `0Afbm00000tnb6oCAA` (20/20), 19/19 active, 0 bypass assignments | **Deployed & Verified** *(runtime Apex/UI tests pending Phase 8/12)* |
| **SW-06** | Salesforce Flows | 4 core Flows (`Before-Save`, `Checklist`, `Doc Status`, `Walk-In` Screen Flow); 5 reminder/approval Flows documented as blocked | Flow Orchestration | 6 | `force-app/main/default/flows/` (4 XML files), `docs/Automation_Documentation.md` | Live deploy + Metadata retrieve | Deploy `0Afbm00000toAyzCAE` (4/4, `Draft`) | **Deployed & Verified (`Draft`)** *(5 Flows blocked on deps)* |
| **SW-07** | Security & Sharing Model | 4 Permission Sets, `Admissions_Head` PSG, `International_Office` Group, 3 Queues (Roles & Apex sharing documented/deferred) | Salesforce Security | 7 | `permissionsets/`, `permissionsetgroups/`, `groups/`, `queues/` (9 XML files), `docs/Security_Model.md` | Live deploy + SOQL verification | Deploy `0Afbm00000tnaNgCAI` (9/9), `Bypass_Validation` = `0` | **Deployed & Verified** *(no user assignments)* |
| **SW-08** | Apex Business Logic & Platform Event | 13 Eligibility classes, CMDT + 7 records, Trigger/Handler, `MeritListJob`, `Merit_List_Published__e`, Sharing, SeatFill, Tests | Enterprise Apex & Async | 8 | `classes/`, `triggers/`, `customMetadata/`, `objects/{Eligibility_Rule_Config__mdt,Merit_List_Published__e}` (43 components) | Live deploy `RunSpecifiedTests` + SOQL verify | Deploy `0Afbm00000tpeF3CAI` (`43/43`, `10/10`, **`93.33%`** coverage) | **Deployed & Verified** |
| **SW-09** | Placement Drive Board LWC | `driveBoard`, `studentCard`, `driveFilters`, `DriveBoardController`, `DriveFilterChannel` LMS | Lightning Web Components | 9 | `lwc/`, `messageChannels/`, `classes/DriveBoardController*.cls` (6 components) | Live deploy `RunSpecifiedTests` + metadata verify | Deploy `0Afbm00000tplV3CAI` (`6/6`, `5/5`, **`95.2%`** coverage, full `USER_MODE`) | **Deployed & Verified** *(browser UI activation pending)* |
| **SW-10** | Analytics & Command Centre | 6 Reports + `CampusConnect Command Centre` Dashboard (Campus/Programme filters) | Reports & Dashboards | 10 | `reports/`, `dashboards/` | Data verification + filter checks | Report exports & dashboard screenshots | Planned |
| **SW-11** | Controlled Data Migration | External-ID upserts, Contact duplicate/matching rules | Data Management | 11 | `data/` scripts & CSVs | Re-run idempotency test | Storage check, upsert logs | Planned |
| **SW-12** | Integration & QA | End-to-end journey, CRUD/FLS, governor-limit & regression testing | QA & Release Engineering | 12 | `docs/skillwallet/apex-tests/`, test suites | Full test execution | Consolidated QA report | Planned |
| **SW-13** | UAT, Documentation & GitHub Release | Complete docs, demo script, screenshots, authorized release tag | Technical Delivery | 13 | `docs/`, `README.md`, Git tags | Review & sign-off | Submission package | Planned |

## 2. Unconfirmed Official Skillwallet Requirements

| ID | Topic | Status | Action Needed |
|---|---|---|---|
| **SW-U01** | Official Skillwallet problem statement / rubric PDF | `UNCONFIRMED` | Place official brief in `docs/skillwallet/requirements/` |
| **SW-U02** | Minimum required Apex code coverage threshold (Salesforce default is 75%) | `UNCONFIRMED` | Confirm exact Skillwallet target |
| **SW-U03** | Required video / live demo duration and presentation format | `UNCONFIRMED` | Confirm submission guidelines |
| **SW-U04** | Required GitHub repository visibility, naming, and branch submission rules | `UNCONFIRMED` | Confirm owner authorization and repo details |
| **SW-U05** | Mandatory screenshot / PDF report template or naming convention | `UNCONFIRMED` | Confirm evaluation template |
