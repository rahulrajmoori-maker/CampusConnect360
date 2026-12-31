# CampusConnect 360 — Known Limitations & Open Defects

All 8 open items identified in Phase 12 QA (`DEF-01` through `DEF-08`):

| ID | Severity | Area | Description | Business Impact | Recommended Remediation |
|---|---|---|---|---|---|
| **DEF-01** | High | `Drive_Application__c` | Missing `Offer_Accepted_Date__c` | Blocks accurate *Offers Accepted per Week* trend KPI | Add `Date` field populated via Flow on acceptance |
| **DEF-02** | High | Flows & Queues | 4 core Flows remain `Draft`; 3 queues & `International_Office` empty; 5 Flows deferred | No live automated checklist/queue routing/reminders yet | Populate members, add missing fields, activate Flows |
| **DEF-03** | Medium | Data Migration | `Document_Type__c` & `Application__c` lack custom External IDs | Re-running CSV imports `04` & `06` via upsert is not idempotent | Add unique External ID fields before repeated imports |
| **DEF-04** | Medium | Reports & Dashboard | Lookup seat-fill, double-count risk, unassigned FLS on running user | Phase 10 KPIs #2–#7 use baseline substitutes or are deferred | Assign PS, create Custom Report Types, use Apex aggregate snapshots |
| **DEF-05** | Medium | Placement LWCs | No browser or Jest UI test run completed yet | Interactive filtering/toast/shortlist flows unverified in browser | Place LWCs on `Placement_Drive_Record_Page` and run UAT |
| **DEF-06** | Low | Phase 8 Services | `EligibilityEngine`, `MeritListJob`, `ProgrammeSeatUtilizationService` use `SYSTEM_MODE` internally | Does not enforce per-user FLS inside backend services | Expand FLS in PS and migrate queries to `WITH USER_MODE` |
| **DEF-07** | Low | Phase 1 Metadata | 23 fields on `Campus__c` & `Programme__c` lack `<inlineHelpText>` | Minor UX polish gap | Add `<inlineHelpText>` in polish release |
| **DEF-08** | Low | Org Licenses | `Salesforce` license is `4/4` used (`0` free) | Cannot create new full Salesforce test users | Use available `Salesforce Platform` licenses (`0/6` used) |
