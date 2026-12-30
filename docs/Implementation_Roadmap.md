# CampusConnect 360 — Implementation Roadmap

Every phase follows the strict delivery cycle: **Inspect → Design → Inventory → Small Batch → Validate → Test → Report → Approve → Deploy → Verify → Commit**.

| Phase | Title | Scope | Suggested Branch | Status |
|---:|---|---|---|---|
| **0** | Environment & Architecture Audit | Inspect DX project, Git, org state, limits, write 5 baseline docs | `master` | **Complete (awaiting review)** |
| **1** | Foundation (`Campus__c`, `Programme__c`) | Validate, approve, and deploy Batch 1 (25 components); verify in org | `master` | Local validated (`0Afbm00000tnSBZCA2`), **not deployed** |
| **2** | Remaining Data Model (8 Objects + Standard Extensions) | Create `Application__c`, `Document_Type__c`, `Application_Document__c`, `Interview__c`, `Scholarship__c`, `Placement_Drive__c`, `Drive_Programme__c`, `Drive_Application__c`; extend `Contact`, `Account`, `User` | `feature/phase-02-data-model` | Planned |
| **3** | Formulas & Roll-Up Engine | Merit Score, interview roll-ups (`SUM / COUNT`), doc counts, scholarship calculations, Drive metrics, Campus Total Intake, Apex seat utilization design | `feature/phase-03-formulas` | Planned |
| **4** | Lightning Apps & UI Configuration | Admissions & Placements apps, utility bar, Domestic/International record types & layouts, compact layouts, Path, Dynamic Forms | `feature/phase-04-lightning-ui` | Planned |
| **5** | Validation Rules | VR-01 through VR-05 + `Bypass_Validation` custom permission + negative tests | `feature/phase-05-validation` | Planned |
| **6** | Salesforce Flow Automation | 9 Flows (before-save queue, checklist, doc status sync, offer acceptance, daily reminder, drive reminder, offer deadline, scholarship approval, walk-in screen flow) | `feature/phase-06-flows` | Planned |
| **7** | Security Architecture | Profiles, permission sets, permission set group, OWD, role hierarchy, queues, public groups, sharing rules, Apex sharing | `feature/phase-07-security` | Planned |
| **8** | Apex Business Logic | `EligibilityEngine` + rules + CMDT, Trigger/Handler, `MeritListJob`, `Merit_List_Published__e`, sharing service, `TestDataFactory`, tests | `feature/phase-08-apex` | Planned |
| **9** | Placement Drive Board LWC | `driveBoard`, `studentCard`, `driveFilters`, `DriveBoardController`, LMS channel, bulk shortlist, toast/loading/empty/error states | `feature/phase-09-placement-lwc` | Planned |
| **10** | Reports & Dashboard | 6 reports + `CampusConnect Command Centre` dashboard with Campus/Programme filters | `feature/phase-10-reporting` | Planned |
| **11** | Data Migration | Idempotent external-ID upserts (3 Campuses, 12 Programmes, 6 Doc Types, 150 Applicants, 150 Applications, 10 Companies, 60 final-year students) + duplicate rules | `feature/phase-11-migration` | Planned |
| **12** | Integration & QA | End-to-end journey testing, Apex/Flow/LWC tests, CRUD/FLS/sharing/bulk/governor-limit checks | `feature/phase-12-qa` | Planned |
| **13** | UAT & Final Delivery | Final documentation suite, test/deployment reports, demo script, release tag, UAT evidence | `develop` / `main` | Planned |

## Recommended Immediate Next Step

Approve and execute **Phase 1 live deployment** of Batch 1 (`Campus__c` and `Programme__c`, 25 components), verify both objects and fields in `CampusConnect`, then branch `feature/phase-02-data-model` for the remaining 8 custom objects.
