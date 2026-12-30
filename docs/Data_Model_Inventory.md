# CampusConnect 360 — Data Model Inventory

## 1. Custom Objects (10 Total)

| # | API Name | Record Name | Org Status | Local Status | Primary Relationships |
|---:|---|---|---|---|---|
| 1 | `Campus__c` | Text (`Campus Name`) | Not deployed | Validated (11 files) | Lookup(`User`) via `Campus_Director__c` |
| 2 | `Programme__c` | Text (`Programme Name`) | Not deployed | Validated (14 files) | **Master-Detail(`Campus__c`)** via `Campus__c` |
| 3 | `Application__c` | AutoNumber `APP-{000000}` | Not deployed | Planned (Phase 2) | Required Lookup(`Contact`) `Applicant__c`; **Lookup(`Programme__c`)** `Programme__c` |
| 4 | `Document_Type__c` | Text | Not deployed | Planned (Phase 2) | Root lookup/config object |
| 5 | `Application_Document__c` | AutoNumber `DOC-{000000}` | Not deployed | Planned (Phase 2) | Master-Detail(`Application__c`); Master-Detail(`Document_Type__c`) |
| 6 | `Interview__c` | AutoNumber `INT-{00000}` | Not deployed | Planned (Phase 2) | Master-Detail(`Application__c`); Lookup(`User`) `Interviewer__c` |
| 7 | `Scholarship__c` | AutoNumber `SCH-{00000}` | Not deployed | Planned (Phase 2) | Master-Detail(`Application__c`) |
| 8 | `Placement_Drive__c` | AutoNumber `DRV-{0000}` | Not deployed | Planned (Phase 2) | Lookup(`Account`) `Company__c`; Lookup(`Campus__c`) `Campus__c` |
| 9 | `Drive_Programme__c` | AutoNumber / Text | Not deployed | Planned (Phase 2) | Master-Detail(`Placement_Drive__c`); Master-Detail(`Programme__c`) |
| 10 | `Drive_Application__c` | AutoNumber `DA-{000000}` | Not deployed | Planned (Phase 2) | Master-Detail(`Placement_Drive__c`); Required Lookup(`Contact`) `Student__c` |

## 2. Standard Object Extensions (Phase 2.5 — Local Validated, Dry-Run `0Afbm00000tnLy6CAE`)

| Standard Object | Customizations Implemented (9 Files) | Org Status |
|---|---|---|
| `Contact` | `Student_ID__c` (`Text(30)`, Unique Ext ID), `Date_of_Birth__c` (`Date`), `CGPA__c` (`Number(4,2)`), `Active_Backlogs__c` (`Number(3,0)`), `Programme__c` (`Lookup(Programme__c)`), `Graduation_Year__c` (`Number(4,0)`) | Local Validated (`9/9`), Not Deployed |
| `Account` | `Company` Record Type (`active: true`), `Corporate_Identity_Number__c` (`Text(30)`, Unique Ext ID), standard `Industry` supported | Local Validated (`9/9`), Not Deployed |
| `User` | `Is_Faculty__c` (`Checkbox`, default `false`) | Local Validated (`9/9`), Not Deployed |

> Existing org sample fields (`Contact`: `Languages__c`, `Level__c`; `Account`: `Active__c`, `CustomerPriority__c`, `NumberofLocations__c`, `SLAExpirationDate__c`, `SLASerialNumber__c`, `SLA__c`, `UpsellOpportunity__c`) were left completely untouched. Zero naming conflicts.

## 3. Dependency Order for Phase 2 Deployment

1. **Batch 2A**: `Document_Type__c` + `Account` extensions (`Company` RT, `Corporate_Identity_Number__c`) + `User.Is_Faculty__c`
2. **Batch 2B**: `Contact` extensions (depends on `Programme__c` from Phase 1)
3. **Batch 2C**: `Application__c` (depends on `Contact`, `Programme__c`)
4. **Batch 2D**: `Application_Document__c` (depends on `Application__c`, `Document_Type__c`), `Interview__c` (depends on `Application__c`, `User`), `Scholarship__c` (depends on `Application__c`)
5. **Batch 2E**: `Placement_Drive__c` (depends on `Account`, `Campus__c`), `Drive_Programme__c` (depends on `Placement_Drive__c`, `Programme__c`), `Drive_Application__c` (depends on `Placement_Drive__c`, `Contact`)

## 4. Existing Batch 1 Local Field Inventory (25 Metadata Files)

- **`Campus__c` (10 fields)**: `Campus_Code__c` (Unique Ext ID), `Country__c` (Picklist: India), `State__c` (Dependent Picklist: Tamil Nadu, Kerala, Gujarat), `Campus_Director__c` (Lookup `User`), plus retained optional fields `City__c`, `Address__c`, `Email__c`, `Phone__c`, `Website__c`, `Is_Active__c`.
- **`Programme__c` (13 fields)**: `Programme_Code__c` (Unique Ext ID), `Degree__c` (B.Tech, M.Tech, MBA, BBA), `Annual_Fee__c`, `Total_Intake__c`, `Merit_Seats__c`, `Management_Seats__c`, `International_Seats__c`, `Minimum_Qualifying_Percentage__c`, `Campus__c` (Master-Detail `Campus__c`), plus retained optional fields `Department__c`, `Duration_Years__c`, `Is_Active__c`, `Description__c`.
- **Unrelated Org Custom Objects (Untouched)**: `Broker__c`, `Electronics__c`, `Property__c`, `Travel_Expense__c`, `math__c`, `showroom__c`.
