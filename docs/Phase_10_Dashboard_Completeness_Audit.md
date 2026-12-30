# CampusConnect 360 — Phase 10 Dashboard Requirements Completeness Audit

- **Branch**: `feature/phase-10-reports-dashboard`
- **Audited HEAD**: `1fda7bb` (validated dry-run **`0Afbm00000tpoj3CAA`**, `9/9` components)
- **Live Data State**: **`0` records** across all 6 custom objects (no demo data invented).
- **Live Security State**: No Phase 7 Permission Sets assigned to the running user (`rahulrajmoori.61e7c27c4c7d@agentforce.com`).

## 1. Seven Required Dashboard Components — Discrepancy Matrix

| # | Required Component | Current Implemented Substitute | Exact Feasibility | Root Cause / Required Remediation |
|---:|---|---|---|---|
| **1** | **Applications This Cycle** | `Metric`: Applications This Cycle (`RowCount` on `Admission_Funnel_by_Campus`) | **Exact Match** | Ready (`0` records until Phase 11 migration). |
| **2** | **Seat Fill %** | `Metric`: Campus Seat Fill Source (`RowCount` on `Seat_Fill_by_Programme_and_Quota`) | **Blocked (Architecture)** | `Application__c.Programme__c` is a **Lookup** (not Master-Detail). Native reporting cannot calculate `Enrolled / Total_Intake__c`. Use Phase 8 `ProgrammeSeatUtilizationService` (Apex aggregate) or a future snapshot field. |
| **3** | **Admission Funnel** | `Bar`: Admission Funnel by Record Type (`CUST_RECORDTYPE`) | **Blocked (FLS)** | `Application__c.Status__c` FLS is not assigned to the running user. Assign `Admissions_Head` and update grouping to `Status__c` with Funnel chart. |
| **4** | **Applications by Country** | `Bar`: Campuses & Programmes | **Blocked (Report Type + FLS)** | Requires Custom Report Type (`Applications with Applicant`) to expose `Contact.MailingCountry` (or `Campus__c.Country__c` with FLS assigned). |
| **5** | **Placement Rate by Programme** | `Bar`: Admissions & Placements by Campus | **Blocked (Data Model)** | Combining `Contact` (enrolled final-year students) and `Drive_Application__c` (selected students) under `Programme__c` risks double-counting. Requires Joined Report or Apex aggregate snapshot. |
| **6** | **Average Offered CTC** | `Bar`: Offer Acceptance Activity (`Placement_Drive__c` count) | **Blocked (Report Type + FLS)** | `CustomEntityCustomEntity$Placement_Drive__c$Drive_Application__c` returned `Report is Obsolete` during dry-run `0Afbm00000tpnJxCAI`, and `Offered_CTC__c` / `Offer_Status__c` FLS are unassigned. Requires Custom Report Type + `Placement_Cell` assigned. Recommended definition: `AVG(Offered_CTC__c)` where `Offer_Status__c IN ('Offered', 'Accepted')`. |
| **7** | **Offers Accepted per Week** | *(Not yet reliably computable)* | **Blocked (Missing Date Field)** | `Drive_Application__c` has **no `Offer_Accepted_Date__c` field**. Grouping by `CreatedDate` or `LastModifiedDate` would produce inaccurate trend data. Add `Offer_Accepted_Date__c` populated by Flow when `Offer_Status__c = 'Accepted'`. |

## 2. Dashboard Filters (`Campus` and `Programme`)
- **Status**: **Deferred** until a common FLS-visible `Campus__c` / `Programme__c` field is exposed across compatible Custom Report Types and assigned to the running user.

## 3. Recommended Resolution Path (Post-Phase 11 / Enhancement Sprint)
1. Assign `Admissions_Head` & `Placement_Cell` Permission Sets to the authorized dashboard running user.
2. Create Custom Report Types for `Applications with Applicant`, `Placement Drives with Drive Applications`, and `Applications with Application Documents`.
3. Add `Drive_Application__c.Offer_Accepted_Date__c` (populated when `Offer_Status__c = 'Accepted'`) for weekly trend reporting.
4. Populate **Seat Fill %** and **Placement Rate by Programme** via Apex aggregate snapshots (`ProgrammeSeatUtilizationService` pattern) to avoid Lookup & double-counting limits.
