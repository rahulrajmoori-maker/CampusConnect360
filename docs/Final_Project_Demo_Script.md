# CampusConnect 360 — Final Project Demo Script (7–10 Minutes)

> Canonical detailed script is in [Demo_Script.md](Demo_Script.md). This quick-run checklist ensures complete honesty during live evaluation.

1. **Overview & Architecture (1 min)**: Show `README.md`, `docs/ERD.md`, and 10-object data model across Admissions, Scholarships & Placements.
2. **Schema & External IDs (1 min)**: Highlight `Campus_Code__c`, `Programme_Code__c`, `Student_ID__c`, `Corporate_Identity_Number__c`, and Phase 11.5 `Document_Type_Code__c` / `Migration_Key__c` (`0Afbm00000tu4PRCAY`).
3. **Validation & Formulas (1 min)**: Show Phase 3 formulas/roll-ups and Phase 5 `Bypass_Validation` (`0` assignments) + 19 active validation rules.
4. **Apex Engine & Testing (2 min)**: Walk through `EligibilityEngine`, `MeritListJob`, `Merit_List_Published__e`, `DriveBoardController` (`USER_MODE`), and live regression test results (`18/18` after `DEF-09` live deploy).
5. **LWC Placement Drive Board (1 min)**: Show `driveBoard`, `studentCard`, `driveFilters`, and `DriveFilterChannel` LMS source code. Honestly state browser UI activation & screenshots are pending Permission Set assignment.
6. **Flows, Security & Reports (2 min)**: Explain 4 deployed `Draft` Flows (+ 5 deferred), 4 unassigned Permission Sets, 3 empty campus queues, Phase 10 dry-run `0Afbm00000tpoj3CAA`, and KPI gaps (`DEF-01`–`DEF-08`).
7. **Migration Readiness & Close (1 min)**: Show deterministic `391`-row CSVs, SHA-256 verification, two-gate execution plan, and honest remaining owner approvals.
