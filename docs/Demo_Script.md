# CampusConnect 360 — Demo Script (7–10 Minutes)

1. **Introduction (1 min)**: Overview of CampusConnect 360 covering Admissions, Scholarships, and Placements on Salesforce API `68.0`.
2. **Data Model (1 min)**: Walk through the 10 custom objects ([ERD.md](ERD.md)), highlighting `Programme__c.Campus__c` (Master-Detail) vs. `Application__c.Programme__c` (Lookup for independent sharing).
3. **Admissions & Eligibility Engine (2 min)**: Show `Domestic` vs. `International` record types/layouts (`Passport_Number__c` isolated), `VR-01`/`VR-02` validation rules, and `Eligibility_Rule_Config__mdt` + `EligibilityEngine`.
4. **Documents, Interviews & Scholarships (1.5 min)**: Show `Application_After_Save_Document_Checklist` Flow (`Draft`), `Interview__c.Total_Score__c`, `Merit_Score__c`, `Average_Interview_Score__c`, and `Scholarship_Amount__c`.
5. **Async Merit Ranking & Event (1 min)**: Explain `MeritListJob` (`Queueable`) deterministic ranking + `Merit_List_Published__e` (zero PII).
6. **Placements & LWC Board (1.5 min)**: Walk through `driveBoard`, `studentCard`, `driveFilters`, `DriveFilterChannel` LMS, and `DriveBoardController` (`with sharing` + `WITH USER_MODE`, `95.2%` coverage).
   - *Honest note*: Mention browser UI activation & live demo data import are pending approval.
7. **Security & QA (1 min)**: Show 4 least-privilege Permission Sets, `Admissions_Head` PSG, unassigned `Bypass_Validation`, and live regression run `707bm00001jcUMb` (`15/15` passing).
8. **Future Improvements (0.5 min)**: `Offer_Accepted_Date__c` field, Custom Report Types for full KPIs, Flow activation, and full `USER_MODE` hardening of Phase 8 services.
