# CampusConnect 360 — Data Dictionary

Summary of all **10 custom objects**, **3 standard object extensions**, **1 Custom Metadata Type**, and **1 Platform Event** deployed live in `CampusConnect` (`00Dbm0000180OwZEAU`, API `68.0`).

| Object | Type | Record Name | Sharing (Int / Ext) | Key External IDs / Relationships |
|---|---|---|---|---|
| `Campus__c` | Custom | Text | `ReadWrite` / `Read` | `Campus_Code__c` (Ext ID, Unique), `Campus_Director__c` (Lookup `User`), `Total_Intake__c` (Summary SUM) |
| `Programme__c` | Custom | Text | `ControlledByParent` | `Programme_Code__c` (Ext ID, Unique), `Campus__c` (MD `Campus__c`) |
| `Application__c` | Custom | `APP-{000000}` | `Private` / `Private` | `Migration_Key__c` (**Deployed `0Afbm00000tu4PRCAY`**: Ext ID, Unique, Text 80), `Applicant__c` (Req Lookup `Contact`), `Programme__c` (**Lookup** `Programme__c`), `Domestic`/`International` RTs, 9 Phase 3 formula/roll-up fields |
| `Document_Type__c` | Custom | Text | `ReadWrite` / `Read` | `Document_Type_Code__c` (**Deployed `0Afbm00000tu4PRCAY`**: Ext ID, Unique, Text 40, Req), `Required_For__c` (`Domestic`, `International`, `Both`), `Is_Active__c` |
| `Application_Document__c` | Custom | `DOC-{000000}` | `ControlledByParent` | `Application__c` (MD 0), `Document_Type__c` (MD 1), `Status__c`, `Rejection_Reason__c` |
| `Interview__c` | Custom | `INT-{00000}` | `ControlledByParent` | `Application__c` (MD 0), `Interviewer__c` (Lookup `User`), `Total_Score__c` (Formula) |
| `Scholarship__c` | Custom | `SCH-{00000}` | `ControlledByParent` | `Application__c` (MD 0), `Type__c`, `Percentage__c`, `Status__c`, `Justification__c` |
| `Placement_Drive__c` | Custom | `DRV-{0000}` | `ReadWrite` / `Read` | `Company__c` (Lookup `Account`), `Campus__c` (Lookup `Campus__c`), 4 Phase 3 summary/formula fields |
| `Drive_Programme__c` | Custom (Junction) | `DP-{00000}` | `ControlledByParent` | `Placement_Drive__c` (MD 0), `Programme__c` (MD 1) |
| `Drive_Application__c` | Custom | `DA-{000000}` | `ControlledByParent` | `Placement_Drive__c` (MD 0), `Student__c` (Req Lookup `Contact`), `Status__c`, `Offer_Status__c`, `Offered_CTC__c` |
| `Contact` | Standard Ext | Name | Standard | `Student_ID__c` (Ext ID, Unique), `Date_of_Birth__c`, `CGPA__c`, `Active_Backlogs__c`, `Programme__c` (Lookup), `Graduation_Year__c` |
| `Account` | Standard Ext | Name | Standard | `Company` RT, `Corporate_Identity_Number__c` (Ext ID, Unique), `Industry` |
| `User` | Standard Ext | Name | Standard | `Is_Faculty__c` (Checkbox) |
| `Eligibility_Rule_Config__mdt` | CMDT | Label | Public | 7 active rule config records (`MIN_QUALIFYING`, `MIN_ENTRANCE`, `MIN_AGE`, `INTL_DOC_PASSPORT`, `MIN_CGPA`, `MAX_BACKLOGS`, `PROG_ALLOWED`) |
| `Merit_List_Published__e` | Platform Event | — | HighVolume | `Campus_Code__c`, `Programme_Code__c`, `Publication_Status__c`, `Published_At__c`, `Correlation_Id__c`, `Eligible_Count__c` (no PII) |
