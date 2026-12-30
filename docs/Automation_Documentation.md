# CampusConnect 360 — Automation Documentation (Phase 6)

- **Branch**: `feature/phase-06-flow-automation`
- **API Version**: `68.0`
- **Validated Dry-Run**: `0Afbm00000tnZrOCAU` (`4/4`); preflight `0Afbm00000tnsduCAA` (`4/4`)
- **Live Deployment**: **`0Afbm00000toAyzCAE`** (`4/4` core Flows, **`status=Draft`**, NOT activated)
- **Org Dependency Check**: `0` Queues exist in `CampusConnect` (`Group WHERE Type = 'Queue'`).

## 1. Flow Inventory

| Flow API Name | Object | Type / Trigger | Business Purpose | Dependencies / Notes | Validation Status | Runtime Test Status |
|---|---|---|---|---|---|---|
| `Application_Before_Save` | `Application__c` | `RecordBeforeSave` (`CreateAndUpdate`) | Defaults `Quota__c` (`Merit` for `Domestic`, `International` for `International`) when blank | Campus queue assignment deferred until Phase 7 queues exist | Dry-run **Succeeded** (`Draft`) | Pending live deploy |
| `Application_After_Save_Document_Checklist` | `Application__c` | `RecordAfterSave` (`Create`) | Queries active `Document_Type__c` (`Both` or matching `RecordType.DeveloperName`), bulk-inserts `Application_Document__c` (`Pending`); no DML in loops | Only creates applicable rows so `Documents_Required_Count__c` stays accurate | Dry-run **Succeeded** (`Draft`) | Pending live deploy |
| `Application_Document_After_Save` | `Application_Document__c` | `RecordAfterSave` (`Update`, `Status__c IsChanged`) | Moves parent `Application__c` from `Submitted` → `Document Verification` when a document is `Verified`; never auto-advances to `Interview` | Respects `VR_App_Interview_Docs_Verified` | Dry-run **Succeeded** (`Draft`) | Pending live deploy |
| `Walk_In_Application` | Screen Flow | `Flow` (UI) | Captures walk-in applicant details, checks existing `Contact` by Email, creates `Application__c`, shows confirmation/fault screens | Utility bar placement ready once deployed & activated | Dry-run **Succeeded** (`Draft`) | Pending live deploy |
| `Drive_Application_After_Save` | `Drive_Application__c` | Planned (`RecordAfterSave`) | Mark student Contact as placed after offer acceptance | **Blocked**: `Contact` has no `Placement_Status__c` field yet | Deferred | Not started |
| `Pending_Application_Reminder` | `Application__c` | Planned (Scheduled) | Daily reminder for pending applications | **Blocked**: No reminder-tracking field or EmailTemplate/Alert exists (`SingleEmail` limit: 15/day) | Deferred | Not started |
| `Placement_Drive_Reminder` | `Placement_Drive__c` | Planned (Scheduled) | Upcoming placement drive reminder | **Blocked**: No reminder-tracking field or EmailTemplate/Alert exists | Deferred | Not started |
| `Offer_Deadline_Reminder` | `Application__c` | Planned (Scheduled) | Approaching `Offer_Deadline__c` notification | **Blocked**: No reminder-tracking field or EmailTemplate/Alert exists | Deferred | Not started |
| `Scholarship_Approval_Automation` | `Scholarship__c` | Planned (`RecordAfterSave` / Approval) | Scholarship approval workflow | **Blocked**: No Salesforce Approval Process or approver queue configured yet | Deferred | Not started |

## 2. Quality & Safety Notes
- All 4 implemented Flows are saved in `Draft` status for safe review before activation.
- Zero hardcoded record IDs, zero DML inside loops, zero emails sent.
- Fault connectors are configured on all DML/query nodes in `Walk_In_Application`.
