# CampusConnect 360 (`campusconnect360`)

**Enterprise Salesforce Student Admissions, Scholarships & Placements Management System**  
API Version: **`68.0`** | Platform: **Salesforce Developer Edition** | Org Alias: **`CampusConnect`**

---

## Project Overview

CampusConnect 360 unifies three core university lifecycle modules on Salesforce Lightning Experience:

1. **Admissions Management**: Campuses, Programmes, Domestic & International Applications, Document Checklists, Faculty Interviews, Eligibility Engine, Merit Ranking, and Decisions.
2. **Scholarship Management**: Merit, Sports, and Need-based scholarship proposals, validation-enforced justifications, and automated fee-waiver calculation.
3. **Placements Management**: Partner Company Accounts, Placement Drives, `driveBoard` LWC with LMS filtering, bulk shortlisting, round tracking, and offer management.

## Live Deployment Status Summary

| Phase | Scope | Deploy / Run ID | Status |
|---|---|---|---|
| **0** | Environment & Architecture Audit | Commit `7a286ad` | Complete |
| **1** | `Campus__c` & `Programme__c` (25 components) | `0Afbm00000tnk3dCAA` | **Deployed & Verified** |
| **2** | 8 Remaining Custom Objects (53 components) | `0Afbm00000tnsvdCAA` | **Deployed & Verified** |
| **2.5** | `Contact`, `Account`, `User` Extensions (9 components) | `0Afbm00000tnw6PCAQ` | **Deployed & Verified** |
| **3** | 14 Formula & Roll-Up Summary Fields | `0Afbm00000tnj4MCAQ` | **Deployed & Verified** |
| **4** | 21 UI Components (Apps, Tabs, RTs, Layouts, Paths, Dynamic Forms) | `0Afbm00000to4dRCAQ` | **Deployed & Verified** *(activation/screenshots pending)* |
| **5** | `Bypass_Validation` + 19 Active Validation Rules (20 components) | `0Afbm00000tnb6oCAA` | **Deployed & Verified** (`0` bypass assignments) |
| **6** | 4 Core Salesforce Flows | `0Afbm00000toAyzCAE` | **Deployed in `Draft`** *(not activated; 5 deferred)* |
| **7** | 4 Permission Sets, `Admissions_Head` PSG, `International_Office` Group, 3 Queues (9 components) | `0Afbm00000tnaNgCAI` | **Deployed & Verified** *(unassigned)* |
| **8** | `EligibilityEngine`, CMDT, Trigger, `MeritListJob`, `Merit_List_Published__e`, Sharing, SeatFill (43 components) | `0Afbm00000tpeF3CAI` | **Deployed & Verified (`10/10`, `93.33%`)** |
| **9** | `driveBoard`, `studentCard`, `driveFilters`, `DriveFilterChannel`, `DriveBoardController` (6 components) | `0Afbm00000tplV3CAI` | **Deployed & Verified (`5/5`, `95.2%`, `USER_MODE`)** |
| **10** | 2 Folders, 6 Reports, `CampusConnect_Command_Centre` Dashboard (9 components) | Dry-run `0Afbm00000tpoj3CAA` | **Validated — Not Deployed** |
| **11** | 7 Synthetic CSV Datasets (`391` records, `0` errors) | Local `data/*.csv` | **Prepared — Not Imported** |
| **12** | Live Apex Regression & QA Audit | Test Run `707bm00001jcUMb` | **PASS (`15/15`, 82%–100% per class)** |
| **13** | Final Documentation & Security Audit | Branch `feature/phase-13-final-delivery` | **Complete (No GitHub push yet)** |

## Architecture Highlights
- **10 Custom Objects**: `Campus__c`, `Programme__c` (MD → `Campus__c`), `Application__c` (Lookup → `Programme__c`, Private sharing), `Document_Type__c`, `Application_Document__c`, `Interview__c`, `Scholarship__c`, `Placement_Drive__c`, `Drive_Programme__c` (junction), `Drive_Application__c`.
- **Apex**: Strategy-based `EligibilityEngine` (`Eligibility_Rule_Config__mdt`), bulkified `ApplicationTrigger`/`Handler`, `MeritListJob` (`Queueable`) emitting `Merit_List_Published__e`, `ApplicationSharingService`, `ProgrammeSeatUtilizationService`, and `DriveBoardController` (`with sharing` + `WITH USER_MODE` / `AccessLevel.USER_MODE`).
- **LWC & LMS**: `driveBoard`, `studentCard`, and `driveFilters` communicating via `DriveFilterChannel`.
- **Security**: Least-privilege Permission Sets (`Admissions_Core` excludes `Passport_Number__c`), `Admissions_Head` PSG, 3 campus queues, empty `International_Office` group, unassigned `Bypass_Validation` custom permission.

## Quick Setup & Testing
```powershell
# Authenticate
sf org login web --alias CampusConnect --instance-url https://login.salesforce.com --set-default

# Run live Apex regression tests
sf apex run test --class-names EligibilityEngineTest --class-names ApplicationFrameworkTest --class-names DriveBoardControllerTest --code-coverage --result-format human --target-org CampusConnect --wait 10
```

## Documentation Index
- [Project Overview](docs/Project_Overview.md) | [Architecture](docs/Project_Architecture.md) | [ERD](docs/ERD.md) | [Data Dictionary](docs/Data_Dictionary.md)
- [Apex Architecture](docs/Apex_Architecture.md) | [LWC Architecture](docs/LWC_Architecture.md) | [Automation](docs/Automation_Documentation.md) | [Security Model](docs/Security_Model.md)
- [Reports & Dashboard](docs/Reports_Dashboard.md) | [Dashboard Completeness Audit](docs/Phase_10_Dashboard_Completeness_Audit.md) | [Data Migration Guide](docs/Data_Migration_Guide.md)
- [QA Test Report](docs/QA_Test_Report.md) | [Defect Register](docs/QA_Defect_Register.md) | [UAT Test Cases](docs/UAT_Test_Cases.md)
- [Deployment Guide](docs/Deployment_Guide.md) | [Demo Script](docs/Demo_Script.md) | [Known Limitations](docs/Known_Limitations.md) | [Release Summary](docs/Release_Summary.md) | [Secret Scan Report](docs/Secret_Scan_Report.md)

## Screenshots
> *Placeholder*: Manual browser screenshots of Admissions App, Placements App, Domestic vs. International layouts, Dynamic Forms, and `driveBoard` LWC are pending capture into `docs/skillwallet/screenshots/`.

## Known Limitations
See [docs/Known_Limitations.md](docs/Known_Limitations.md) (`DEF-01` through `DEF-08`).
