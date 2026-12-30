# CampusConnect 360 — Apex Architecture (Phase 8)

- **Branch**: `feature/phase-08-apex-framework`
- **API Version**: `68.0`
- **Dry-Run Deploy ID**: `0Afbm00000toILRCA2` (`43/43`, `10/10`, `93.33%`)
- **Live Deployment ID**: **`0Afbm00000tpeF3CAI`** (**`43/43` components**, **`10/10` tests passing**, **`93.33%` overall coverage**, `ApplicationTrigger` Active, 7 CMDT records verified)

## Components Created
- **Custom Metadata Type**: `Eligibility_Rule_Config__mdt` + 7 default records (`MIN_QUALIFYING`, `MIN_ENTRANCE`, `MIN_AGE`, `INTL_DOC_PASSPORT`, `MIN_CGPA`, `MAX_BACKLOGS`, `PROG_ALLOWED`).
- **Platform Event**: `Merit_List_Published__e` (`HighVolume`, `PublishAfterCommit`, zero student PII).
- **Eligibility Engine (13 classes)**: `EligibilityResult`, `EligibilityContext`, `IEligibilityRule`, `ThresholdRule`, `MinimumQualifyingRule`, `EntranceScoreRule`, `AgeLimitRule`, `InternationalDocumentRule`, `MinimumCgpaRule`, `BacklogRule`, `ProgrammeAllowedRule`, `EligibilityEngine`, `EligibilityInvocable`.
- **Trigger Framework**: `ApplicationTrigger` + `ApplicationTriggerHandler` (before insert/update eligibility evaluation, after insert/update sharing sync, static `processedAfterIds` recursion guard).
- **Async & Platform Event**: `MeritListJob` (`Queueable`, deterministic tie-break on `Merit_Score__c DESC, CreatedDate ASC, Id ASC`, publishes `Merit_List_Published__e`).
- **Managed Sharing**: `ApplicationSharingService` (`Manual` RowCause on `Application__Share` mapped to campus queues; safe no-op when queues have 0 members).
- **Seat Utilization**: `ProgrammeSeatUtilizationService` (`AggregateResult` grouped by `Programme__c` and `Quota__c`, preserving `Application__c.Programme__c` as Lookup).
- **Phase 9 Controller**: `DriveBoardController` + `DriveBoardControllerTest` (**Deployed & Verified `0Afbm00000tplV3CAI`**, `5/5` tests, `95.2%` coverage, full `WITH USER_MODE` / `AccessLevel.USER_MODE` + `with sharing`).

## Security Mode Note
Because optional Phase 7 Permission Sets are not assigned to live org users yet and some fields (e.g., `Contact.Date_of_Birth__c`, `Programme__c.Is_Active__c`) are not granted in `Admissions_Core`, backend trigger/sharing/service queries execute with `WITH SYSTEM_MODE` / `AccessLevel.SYSTEM_MODE` so core automation and tests remain reliable. Future hardening can tighten `EligibilityEngine.evaluateApplications` and `ProgrammeSeatUtilizationService` to `WITH USER_MODE` once full FLS is added and assigned.
