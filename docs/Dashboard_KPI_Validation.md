# CampusConnect 360 — Dashboard KPI Validation Matrix

| # | KPI | Feasibility | Primary Limitation / Dependency |
|---:|---|---|---|
| 1 | Applications This Cycle | **Exact Match** | Ready (`0` records until Phase 11 import) |
| 2 | Seat Fill % | **Blocked (Lookup)** | `Application__c.Programme__c` Lookup — use `ProgrammeSeatUtilizationService` or snapshot |
| 3 | Admission Funnel | **Blocked (FLS)** | Assign `Admissions_Head` to running user for `Status__c` grouping |
| 4 | Applications by Country | **Blocked (CRT + FLS)** | Needs Custom Report Type (`Applications with Applicant`) |
| 5 | Placement Rate by Programme | **Blocked (Data Model)** | Double-count risk without Apex aggregate snapshot or Joined Report |
| 6 | Average Offered CTC | **Blocked (CRT + FLS)** | Needs Custom Report Type + `Placement_Cell` assigned |
| 7 | Offers Accepted per Week | **Blocked (Missing Field)** | Missing `Drive_Application__c.Offer_Accepted_Date__c` (`DEF-01`) |
