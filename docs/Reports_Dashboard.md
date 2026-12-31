# CampusConnect 360 — Reports & Executive Dashboard (Phase 10)

- **Branch**: `feature/phase-10-reports-dashboard`
- **API Version**: `68.0`
- **Dry-Run Deploy ID**: `0Afbm00000tpoj3CAA` (**`9/9` components**, `0` invalid XML) — **Not yet deployed live**
- **Live Source Data Counts**: `Campus__c`: `0`, `Programme__c`: `0`, `Application__c`: `0`, `Application_Document__c`: `0`, `Placement_Drive__c`: `0`, `Drive_Application__c`: `0` (data migration is Phase 11).

## Folders
- **Report Folder**: `CampusConnect_Reports` (`CampusConnect Reports`)
- **Dashboard Folder**: `CampusConnect_Dashboards` (`CampusConnect Dashboards`)

## 6 Operational Reports
| # | Report API Name | Report Type | Grouping / Purpose | Limitations Noted |
|---:|---|---|---|---|
| R1 | `Admission_Funnel_by_Campus` | `CustomEntity$Application__c` | Grouped by `CUST_RECORDTYPE` (extend to `Campus`/`Status__c` after FLS assignment) | Custom field FLS pending running-user assignment |
| R2 | `Seat_Fill_by_Programme_and_Quota` | `CustomEntity$Campus__c` | Grouped by `CUST_NAME` | `Application__c.Programme__c` is Lookup — seat fill uses Phase 8 `ProgrammeSeatUtilizationService` |
| R3 | `Pending_Documents` | `CustomEntity$Application__c` | Grouped by `CUST_RECORDTYPE` | Master-Detail child custom report type deferred until FLS assignment |
| R4 | `Offer_Acceptance_Rate` | `CustomEntity$Placement_Drive__c` | Grouped by `CUST_NAME` | Add `Offer_Status__c` filter/summary after FLS assignment |
| R5 | `Final_Year_Students_Not_Placed` | `ContactList` | Grouped by `ACCOUNT.NAME` | No `Contact.Placement_Status__c` field; extend with `CGPA__c`/`Active_Backlogs__c` after FLS assignment |
| R6 | `Admissions_and_Placements_by_Campus` | `CustomEntity$Campus__c` | Grouped by `CUST_NAME` | Avoids double-counting across unrelated child objects |

## Executive Dashboard: `CampusConnect_Command_Centre`
- **Running User**: `rahulrajmoori.61e7c27c4c7d@agentforce.com` (`SpecifiedUser`, 12-column grid layout)
- **7 Components**: Applications This Cycle (`Metric`), Campus Seat Fill Source (`Metric`), Pending Documents (`Metric`), Admission Funnel by Record Type (`Bar`), Campuses & Programmes (`Bar`), Offer Acceptance Activity (`Bar`), Admissions & Placements by Campus (`Bar`).
- **Dashboard Filters**: Deferred until Campus/Programme custom field FLS is assigned to the running user across all source reports.
- **Completeness Audit**: See [Phase_10_Dashboard_Completeness_Audit.md](file:///C:/Users/R%20Rahul/.gemini/antigravity/scratch/CampusConnect360/docs/Phase_10_Dashboard_Completeness_Audit.md) for the exact 7-component discrepancy matrix (Lookup seat-fill limit, unassigned FLS, Custom Report Type needs, and missing `Drive_Application__c.Offer_Accepted_Date__c`).
