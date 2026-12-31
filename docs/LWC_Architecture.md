# CampusConnect 360 — LWC Architecture (Phase 9)

- **Branch**: `feature/phase-09-placement-lwc`
- **API Version**: `68.0`
- **Dry-Run Deploy ID**: `0Afbm00000tp9ZSCAY` (`6/6`, `5/5`, `95.2%`)
- **Live Deployment ID**: **`0Afbm00000tplV3CAI`** (**`6/6` components**, **`5/5` tests passing**, **`95.2%` `DriveBoardController` coverage**, full **`WITH USER_MODE` / `AccessLevel.USER_MODE` + `with sharing`**)

## Components
- **`DriveBoardController.cls`**: `with sharing` Apex controller exposing `getDriveSummary(Id)`, `getEligibleStudents(Id)` (typed DTOs, excludes accepted-offer students, enforces `Drive_Programme__c`, `Minimum_CGPA__c`, `Maximum_Active_Backlogs__c`), and `bulkShortlist(Id, List<Id>)` (re-checks eligibility, deduplicates, protects `Selected`/`Round 1 Cleared`/`Rejected` statuses, partial-success DML).
- **`DriveBoardControllerTest.cls`**: 4 test methods covering summary, eligibility filtering, duplicate prevention, status protection, invalid/empty inputs, and drives with no linked programmes (**`4/4` passing, `95.2%` coverage**).
- **`DriveFilterChannel`**: Exposed Lightning Message Channel (`programme`, `minCgpa`, `maxBacklogs`, `applicationStatus`).
- **`driveBoard`**: Main Placement Drive Record/App Page LWC with `@api recordId`, LDS/wire `getDriveSummary` & `getEligibleStudents`, LMS subscriber (with `unsubscribe` in `disconnectedCallback`), imperative `bulkShortlist`, `refreshApex`, Toast notifications, loading/empty/error + retry states.
- **`studentCard`**: Accessible child card displaying student name, ID, programme, CGPA, backlogs, eligibility badge, application status; fires `selectionchange` CustomEvent. No PII (DOB/Passport) exposed.
- **`driveFilters`**: Filter panel publishing validated filter payloads over `DriveFilterChannel` with Reset support.

## Known Limitations
- `Contact` has no dedicated `Placement_Status__c` field; placed students are excluded via `Drive_Application__c WHERE Offer_Status__c = 'Accepted'`.
- `DriveBoardController` queries/DML now enforce **`WITH USER_MODE` / `AccessLevel.USER_MODE`** alongside `with sharing`. All required object/field permissions match `Placement_Cell`; users without `Placement_Cell` are blocked cleanly.
- Browser/Jest interactive LWC testing is pending post-deployment activation.
