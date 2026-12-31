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

## 2. Standard Object Extensions (Phase 2.5 — Deployed & Verified, Deploy ID `0Afbm00000tnw6PCAQ`)

| Standard Object | Customizations Implemented (9 Files) | Org Status |
|---|---|---|
| `Contact` | `Student_ID__c` (`Text(30)`, Unique Ext ID), `Date_of_Birth__c` (`Date`), `CGPA__c` (`Number(4,2)`), `Active_Backlogs__c` (`Number(3,0)`), `Programme__c` (`Lookup(Programme__c)`), `Graduation_Year__c` (`Number(4,0)`) | **Deployed & Verified** |
| `Account` | `Company` Record Type (`active: true`), `Corporate_Identity_Number__c` (`Text(30)`, Unique Ext ID), standard `Industry` (`picklist`) verified | **Deployed & Verified** |
| `User` | `Is_Faculty__c` (`Checkbox`, default `false`) | **Deployed & Verified** |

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

## 5. Phase 3 Formulas & Roll-Up Summary Fields (14 Fields — Deployed & Verified, Deploy ID `0Afbm00000tnj4MCAQ`)

- **`Application__c` (9)**:
  - `Merit_Score__c` (`Formula Number`): `(0.6 * BLANKVALUE(Entrance_Score__c, 0)) + (0.4 * (BLANKVALUE(Qualifying_Exam_Percentage__c, 0) * 100))`
  - `Interview_Count__c` (`Summary COUNT` of `Interview__c.Application__c`)
  - `Total_Interview_Score__c` (`Summary SUM` of `Interview__c.Total_Score__c`)
  - `Average_Interview_Score__c` (`Formula Number`): `IF(Interview_Count__c = 0, 0, Total_Interview_Score__c / Interview_Count__c)`
  - `Documents_Verified_Count__c` (`Summary COUNT` of `Application_Document__c` where `Status__c = 'Verified'`)
  - `Documents_Required_Count__c` (`Summary COUNT` of `Application_Document__c` — *every checklist row is treated as required because `Document_Type__c` has no `Is_Optional__c` flag; **Phase 6 checklist-generation Flow must generate only applicable rows based on `Document_Type__c.Required_For__c`**.*)
  - `Ready_for_Interview__c` (`Formula Checkbox`): `AND(Documents_Required_Count__c > 0, Documents_Verified_Count__c = Documents_Required_Count__c)`
  - `Approved_Scholarship_Percentage__c` (`Summary MAX` of `Scholarship__c.Percentage__c` where `Status__c = 'Approved'`)
  - `Scholarship_Amount__c` (`Formula Currency`): `BLANKVALUE(Programme__r.Annual_Fee__c, 0) * BLANKVALUE(Approved_Scholarship_Percentage__c, 0)` *(no `/100`; Salesforce stores Percent as decimal)*
- **`Placement_Drive__c` (4)**: `Applicants_Count__c` (`COUNT`), `Shortlisted_Count__c` (`COUNT` `Status__c = 'Shortlisted'`), `Selected_Count__c` (`COUNT` `Status__c = 'Selected'`), `Selection_Rate__c` (`Formula Percent`: `IF(Applicants_Count__c = 0, 0, Selected_Count__c / Applicants_Count__c)`).
- **`Campus__c` (1)**: `Total_Intake__c` (`Summary SUM` of `Programme__c.Total_Intake__c`).
- **Deferred to Phase 8 (`Programme__c` Seat Fill)**: `Application__c.Programme__c` remains a `Lookup`, so native roll-up summary is unsupported. Seat utilization will be calculated via bulk-safe Apex aggregation (`AggregateResult` grouped by `Programme__c` and `Quota__c`) in Phase 8.

## 6. Phase 4 UI Metadata (21 Components — Deployed & Verified, Deploy ID `0Afbm00000to4dRCAQ`)
- **Custom Tabs (7)**: `Campus__c`, `Programme__c`, `Application__c`, `Document_Type__c`, `Scholarship__c`, `Placement_Drive__c`, `Drive_Application__c`.
- **`Application__c` Record Types (2)**: `Domestic` (`Merit`/`Management`), `International` (`International`).
- **`Application__c` Layouts (2)**: `Domestic Application Layout` (excludes `Passport_Number__c`), `International Application Layout` (includes `Passport_Number__c`).
- **Compact Layouts (3)**: `Application_Compact_Layout`, `Drive_Application_Compact_Layout`, `Placement_Drive_Compact_Layout`.
- **Paths (2)**: `Application_Domestic_Path`, `Application_International_Path` (`Submitted → Document Verification → Interview → Offered → Accepted → Enrolled`).
- **Lightning Apps (2)**: `CampusConnect_Admissions`, `CampusConnect_Placements`. Utility bar Walk-in Flow deferred until Phase 6 Flow exists.
- **FlexiPages (3)**: `Application_Record_Page`, `Placement_Drive_Record_Page`, `Drive_Application_Record_Page` (**Dynamic Forms** visibility rule: `Offer_Status__c` & `Offered_CTC__c` shown only when `Status__c EQUAL Selected`).

## 7. Phase 5 Validation Rules & Bypass Permission (20 Components — Deployed & Verified, Deploy ID `0Afbm00000tnb6oCAA`)
- **Custom Permission**: `Bypass_Validation` (not assigned to any user/profile yet; intended for future controlled admin/automation permission set).
- **`Application__c` (6)**: `VR_App_Entrance_Score_Range` (0–100), `VR_App_Qualifying_Pct_Range` (0–1 decimal), `VR_App_Positive_Merit_Rank` (>0), `VR_App_Require_Programme`, `VR_App_Int_Passport_Quota` (`VR-02`), `VR_App_Interview_Docs_Verified` (`VR-01`). *(No Offer Date field exists — not invented.)*
- **`Application_Document__c` (2)**: `VR_Doc_Reject_Requires_Reason`, `VR_Doc_No_Reason_If_Not_Rejected`.
- **`Interview__c` (4)**: `VR_Int_Comm_Score_Range`, `VR_Int_Subject_Score_Range`, `VR_Int_Attitude_Score_Range` (0–10), `VR_Int_Score_Requires_Date` (`VR-03`).
- **`Scholarship__c` (2)**: `VR_Sch_Percentage_Range` (>0% and ≤100%), `VR_Sch_Decision_Requires_Just`.
- **`Placement_Drive__c` (3)**: `VR_Drive_CGPA_Range` (0–10), `VR_Drive_Backlogs_NonNegative`, `VR_Drive_CTC_NonNegative`.
- **`Drive_Application__c` (2)**: `VR_DA_Offered_CTC_NonNegative`, `VR_DA_Offer_Requires_Selected` (`VR-05`).
- All 19 rules check `NOT($Permission.Bypass_Validation)`. `VR-04` (country-specific mobile) deferred until a mobile field design is finalized.
