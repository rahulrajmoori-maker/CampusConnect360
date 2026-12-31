# CampusConnect 360 — Final Defect Register

| ID | Severity | Status | Description & Evidence |
|---|---|---|---|
| **DEF-01** | Medium | **OPEN** | `Drive_Application__c.Offer_Accepted_Date__c` missing — blocks exact weekly Offers Accepted trend reporting. |
| **DEF-02** | High | **OPEN / DEFERRED** | 4 Phase 6 Flows remain `Draft`, queues/groups have `0` members, and 5 Flows remain deferred on missing fields/templates. |
| **DEF-03** | Medium | **FIXED & VERIFIED (Schema)** | `Document_Type__c.Document_Type_Code__c` and `Application__c.Migration_Key__c` deployed live (`0Afbm00000tu4PRCAY`, `2/2`, retrieved XML + AutoNumber `APP-{000000}` verified). Live Bulk API upsert idempotency test remains pending Approval 2 (data import). |
| **DEF-04** | Medium | **OPEN** | Phase 10 reports/dashboard validated locally (`0Afbm00000tpoj3CAA`) but NOT deployed live; Lookup/double-count/FLS KPI gaps remain documented. |
| **DEF-05** | Medium | **OPEN** | LWC Jest tests (`0` `__tests__` files) and browser-level UI smoke tests remain pending. |
| **DEF-06** | Medium | **OPEN** | Phase 8 internal `SYSTEM_MODE` queries/DML remain (`ApplicationTriggerHandler`, `MeritListJob`, `ApplicationSharingService`, etc.) because Phase 7 Permission Sets are unassigned. Full breakdown in [Final_Security_Audit.md](Final_Security_Audit.md). |
| **DEF-07** | Low | **OPEN** | Phase 1 fields lack `<inlineHelpText>` on initial `Campus__c`/`Programme__c` fields. |
| **DEF-08** | Medium | **OPEN (Org Constraint)** | Developer Edition `Salesforce` license at `4/4` used (`0` free); `Salesforce Platform` has `0/6` used. |
| **DEF-09** | **High** | **FIX READY (Dry-Run Passed, Not Deployed)** | Live regression `707bm00001jjxYp` caught `TestDataFactory.createDocumentType` failing with `REQUIRED_FIELD_MISSING: [Document_Type_Code__c]` after Phase 11.5 deployed required `Document_Type_Code__c`. Local fix (`Document_Type_Code__c = nextCode('DOC')`) passed dry-run **`0Afbm00000tu7yPCAQ`** (`ApplicationFrameworkTest` `5/5`). Requires explicit approval for live deployment of `TestDataFactory.cls`. |
