# CampusConnect 360 — Project Architecture

## 1. Environment Snapshot (Phase 0 Audit)

| Attribute | Value |
|---|---|
| Project directory | `C:\Users\R Rahul\.gemini\antigravity\scratch\CampusConnect360` |
| Org alias | `CampusConnect` (Default Global `target-org`) |
| Org ID | `00Dbm0000180OwZEAU` |
| Org Edition | Salesforce Developer Edition (non-source-tracked) |
| Instance URL | `https://orgfarm-7905073c4e-dev-ed.develop.my.salesforce.com` |
| Username | `rahulrajmoori.61e7c27c4c7d@agentforce.com` |
| API Version (`sfdx-project.json` & Org) | `68.0` |
| Git Branch / HEAD | `master` / `e696f1e` (clean working tree) |
| Existing Org Custom Objects (Unrelated) | `Broker__c`, `Electronics__c`, `Property__c`, `Travel_Expense__c`, `math__c`, `showroom__c` |
| Batch 1 Live Deployment State | **Deployed & Verified** (`0Afbm00000tnk3dCAA`, 25/25 components) |
| Phase 2 Live Deployment State | **Deployed & Verified** (`0Afbm00000tnsvdCAA`, 53/53 components — all 10 custom objects live) |
| Phase 2.5 Standard Extensions | **Deployed & Verified** (`0Afbm00000tnw6PCAQ`, 9/9 components: `Contact`, `Account`, `User`) |
| Phase 3 Formulas & Roll-Ups | **Deployed & Verified** (`0Afbm00000tnj4MCAQ`, 14/14 components: `Application__c` 9, `Placement_Drive__c` 4, `Campus__c` 1) |
| Phase 4 Lightning UI & Apps | **Deployed & Verified** (`0Afbm00000to4dRCAQ`, 21/21 components: 7 tabs, 2 RTs, 3 compact layouts, 2 layouts, 2 paths, 2 apps, 3 FlexiPages incl. Dynamic Forms) |
| Phase 5 Validation Rules | **Deployed & Verified** (`0Afbm00000tnb6oCAA`, 20/20 components: `Bypass_Validation` + 19 active validation rules) |
| Phase 6 Flow Automation | **Deployed & Verified in `Draft`** (`0Afbm00000toAyzCAE`, 4/4 core Flows, NOT activated; 5 reminder/approval/placement Flows documented as blocked) |
| Phase 7 Security Model | **Deployed & Verified** (`0Afbm00000tnaNgCAI`, 9/9 components: 4 PS, `Admissions_Head` PSG, `International_Office` group, 3 campus queues; `Bypass_Validation` count = `0`) |

### Org Limits Snapshot
| Limit | Remaining | Max |
|---|---:|---:|
| `DataStorageMB` | 5 MB | 5 MB |
| `FileStorageMB` | 20 MB | 20 MB |
| `DailyApiRequests` | 14,932 | 15,000 |
| `PermissionSets` | 1,493 | 1,500 |

## 2. Business Architecture (Three Core Modules)

1. **Admissions Management**: Campus & programme setup, student applications (Domestic & International record types), document checklists & verification, faculty interviews, merit ranking, and admission decisions.
2. **Scholarship Management**: Merit, Sports, and Need-based scholarship proposals, approval workflows, and approved scholarship amount calculation.
3. **Placements Management**: Partner company Accounts (`Company` record type), placement drives, eligible student filtering via `driveBoard` LWC, bulk shortlisting, round tracking, and offer acceptance.

## 3. Target Technical Layers

- **Data Layer**: 10 custom objects + extensions on `Contact`, `Account`, and `User`, plus Custom Metadata Types (eligibility thresholds) and `Merit_List_Published__e` Platform Event.
- **Declarative Logic**: Formulas, roll-up summaries (where Master-Detail applies), 5 Validation Rules with `Bypass_Validation` custom permission, and 9 Salesforce Flows with fault paths and recursion/duplicate guards.
- **Programmatic Logic (Apex)**: Bulkified trigger framework (`ApplicationTrigger` / `ApplicationTriggerHandler`), strategy-based `EligibilityEngine` (`IEligibilityRule` implementations), `MeritListJob` async processing, Apex sharing service for faculty interviewers, and `DriveBoardController`.
- **UI Layer**: Two Lightning Apps (`CampusConnect Admissions`, `CampusConnect Placements`), separate Domestic/International layouts, Dynamic Forms, Path, and three LWCs (`driveBoard`, `studentCard`, `driveFilters`) connected via LMS.
- **Security Layer**: Two base profiles (`CampusConnect Base`, `CampusConnect Platform Base`), four permission sets, one permission set group (`Admissions Head`), OWD, role hierarchy, campus queues, International Office group, sharing rules, and Apex sharing.
- **Analytics Layer**: 6 operational reports and the `CampusConnect Command Centre` dashboard with Campus and Programme filters.

## 4. Key Architectural Decision: `Application__c.Programme__c`

`Application__c.Programme__c` **must remain a Lookup**, not Master-Detail, so applications support independent ownership, sharing rules, and faculty interviewer Apex sharing. Because Salesforce does not allow native Roll-Up Summary fields across Lookup relationships, programme seat utilization must be maintained via a bulk-safe Apex aggregation service (triggered on Application changes or scheduled/recalculated cleanly).
