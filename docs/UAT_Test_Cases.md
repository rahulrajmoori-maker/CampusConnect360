# CampusConnect 360 — UAT Test Cases

| TC ID | Journey | Precondition / Action | Expected Result | Status |
|---|---|---|---|---|
| **UAT-01** | Domestic Admission | Insert Domestic `Application__c` with `Entrance_Score__c=85`, `Qualifying_Exam_Percentage__c=82`, age 20 | `Merit_Score__c=83.80`, `Eligibility_Result__c` starts with `ELIGIBLE` | **PASS (Apex: `EligibilityEngineTest`)** |
| **UAT-02** | International Admission (`VR-02`) | Save International `Application__c` without `Passport_Number__c` or wrong `Quota__c` | Blocked by `VR_App_Int_Passport_Quota` | **Pending UI/Apex VR test** |
| **UAT-03** | Interview Gate (`VR-01`) | Move `Application__c.Status__c` to `Interview` when `Ready_for_Interview__c = false` | Blocked by `VR_App_Interview_Docs_Verified` | **Pending UI/Apex VR test** |
| **UAT-04** | Merit List Ranking & Event | Run `MeritListJob` with high/mid/ineligible applications | High=`Rank 1`, Mid=`Rank 2`, Ineligible=`null`; `Merit_List_Published__e` published (no PII) | **PASS (Apex: `ApplicationFrameworkTest`)** |
| **UAT-05** | Placement Bulk Shortlist | Call `DriveBoardController.bulkShortlist` with eligible, duplicate, `Selected`, and ineligible students | Eligible inserted/updated; duplicates ignored; `Selected` preserved; ineligible skipped with error | **PASS (Apex: `DriveBoardControllerTest`)** |
| **UAT-06** | Unauthorized Access Denial | Call `DriveBoardController` methods as `Minimum Access - Salesforce` user | All 3 methods blocked by `WITH USER_MODE` / `AccessLevel.USER_MODE` | **PASS (Apex: `DriveBoardControllerTest`)** |
| **UAT-07** | Placement Drive Board UI | Open `Placement_Drive__c` in browser, filter via `driveFilters`, select cards, shortlist | Filtered list updates via LMS, toast appears, list refreshes | **Pending Browser UAT** |
| **UAT-08** | Document Checklist Flow | Activate `Application_After_Save_Document_Checklist` and insert Domestic/International Applications | Only applicable `Document_Type__c` rows created (`Pending`) | **Pending Flow Activation** |
