# CampusConnect 360 — Security Model (Phase 7)

- **Branch**: `feature/phase-07-security`
- **API Version**: `68.0`
- **Validated Dry-Run**: `0Afbm00000toE6XCAU` (`9/9`); preflight `0Afbm00000toErJCAU` (`9/9`)
- **Live Deployment**: **`0Afbm00000tnaNgCAI`** (`9/9` components, verified via SOQL; `PermissionSets` remaining: `1,489 / 1,500`)

## 1. Live Org License & Capacity Baseline
| License / Limit | Used / Total | Available | Design Impact |
|---|---:|---:|---|
| `Salesforce` | 4 / 4 | **0** | Cannot create new full Salesforce users |
| `Salesforce Platform` | 0 / 6 | **6** | Permission sets are **license-agnostic** (compatible with both Salesforce & Platform) |
| `Chatter Free` | 1 / 5,000 | 4,999 | N/A for custom objects |
| `PermissionSets` | 7 / 1,500 | 1,493 | Healthy |

## 2. Permission Set Matrix (No `ModifyAllData`, No `ViewAllData`, No `Bypass_Validation`)

| Permission Set | Objects Granted | Record Types / Apps | Sensitive FLS |
|---|---|---|---|
| `Admissions_Core` | `Application__c` (CRU), `Application_Document__c` (CRU), `Scholarship__c` (CRU), `Contact` (CRU), `Campus__c` (R), `Programme__c` (R), `Document_Type__c` (R) | `Domestic` RT, `CampusConnect_Admissions` | **Excludes `Passport_Number__c`** |
| `Admissions_Management` | `Application__c` (CRUD), `Campus__c` (CRU), `Programme__c` (CRU), `Document_Type__c` (CRU), `Interview__c` (CRU), `Scholarship__c` (CRU) | `Domestic` & `International` RTs, `CampusConnect_Admissions` | **Includes `Passport_Number__c` (R/W)**, `Merit_Rank__c`, `Scholarship_Amount__c` (R) |
| `Faculty_Interviewer` | `Interview__c` (CRU), `Application__c` (R), `Campus__c` (R), `Contact` (R), `Programme__c` (R) | — | Interview scores (R/W), `Total_Score__c` (R); **excludes `Passport_Number__c` & financials** |
| `Placement_Cell` | `Placement_Drive__c` (CRU), `Drive_Programme__c` (CRUD), `Drive_Application__c` (CRU), `Account` (R), `Contact` (R), `Campus__c` (R), `Programme__c` (R) | `Account.Company` RT, `CampusConnect_Placements` | `Offered_CTC__c`, `Offer_Status__c` (R/W), `CGPA__c`, `Active_Backlogs__c`, `Student_ID__c`, `Corporate_Identity_Number__c` (R) |

## 3. Permission Set Group
- **`Admissions_Head`**: Combines `Admissions_Core` + `Admissions_Management`. Not assigned to any users. Does **not** include `Bypass_Validation`.

## 4. Queues & Public Groups
- **Queues (`Application__c`)**:
  - `Tamil_Nadu_Admissions` (`Tamil Nadu campus → Tamil_Nadu_Admissions`)
  - `Kerala_Admissions` (`Kerala campus → Kerala_Admissions`)
  - `Gujarat_Admissions` (`Gujarat campus → Gujarat_Admissions`)
  - *Note*: Phase 6 `Application_Before_Save` Flow is still in `Draft` without queue assignment — will be linked only after deployment and explicit approval.
- **Public Group**: `International_Office` (empty; `doesIncludeBosses: false`).

## 5. Deferred Security Items & Limitations
- **Roles & Hierarchy**: Deferred to avoid disrupting existing org users/hierarchy when 0 full `Salesforce` licenses are available.
- **Campus Criteria-Based Sharing**: Native criteria sharing cannot traverse Lookup `Application__c.Programme__r.Campus__r.State__c`; **Apex Managed Sharing** (`ApplicationSharingService`) is scheduled for Phase 8.
- **`Bypass_Validation` Custom Permission**: Left **unassigned** (`0` `SetupEntityAccess` records) across all profiles and permission sets.
- **User Assignments**: Zero permission sets, groups, or roles were assigned to users.
- **Phase 9 `DriveBoardController` Remediation**: Every SOQL query (`WITH USER_MODE`) and DML statement (`AccessLevel.USER_MODE`) enforces full CRUD/FLS + `with sharing`. Verified against `Placement_Cell` via `System.runAs()` (dry-run `0Afbm00000tp9ZSCAY`, `5/5` passing, `95.2%` coverage). `Minimum Access - Salesforce` is blocked on all 3 methods; `Standard Platform User` + `Placement_Cell` sees `0` unshared Contacts under `with sharing`.
