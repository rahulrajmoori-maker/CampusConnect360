# CampusConnect 360 — Migration Execution Runbook (Phase 11)

> **DO NOT EXECUTE** until the project owner grants explicit Approval 2 for synthetic data import.

Execute strictly in parent-to-child order using **External ID upserts** (Batch size: `200`, or `50` for `Application__c`):

1. `Account` (`data/01_company_accounts.csv`, `10` rows) — `--external-id Corporate_Identity_Number__c`, map RecordType `Company`.
2. `Campus__c` (`data/02_campuses.csv`, `3` rows) — `--external-id Campus_Code__c`.
3. `Programme__c` (`data/03_programmes.csv`, `12` rows) — `--external-id Programme_Code__c`, parent `Campus__r.Campus_Code__c`.
4. `Document_Type__c` (`data/04_document_types.csv`, `6` rows) — `--external-id Document_Type_Code__c`.
5. `Contact` (`data/05_applicant_contacts.csv`, `150` rows) — `--external-id Student_ID__c`, parent `Programme__r.Programme_Code__c`.
6. `Application__c` (`data/06_applications.csv`, `150` rows) — `--external-id Migration_Key__c`, parents `Applicant__r.Student_ID__c` & `Programme__r.Programme_Code__c`, map `RecordTypeDeveloperName` → `RecordType.DeveloperName`.
7. `Contact` (`data/07_final_year_students.csv`, `60` rows) — `--external-id Student_ID__c`, parent `Programme__r.Programme_Code__c`.

Exact `sf data upsert bulk` commands are maintained in [Data_Migration_Execution_Plan.md](Data_Migration_Execution_Plan.md).
