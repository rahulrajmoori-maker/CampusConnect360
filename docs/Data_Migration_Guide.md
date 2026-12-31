# CampusConnect 360 — Data Migration Guide (Phase 11)

- **Branch**: `feature/phase-11-data-migration`
- **Status**: **Prepared & Locally Validated (`0` errors, `391` synthetic records) — NOT imported live**
- **Data Privacy**: All records are clearly synthetic (`@campusconnect.test`, `DemoPartner`, `Applicant Demo###`). Zero real student PII.

## 1. Storage Assessment (`CampusConnect`)
- `DataStorageMB`: **5 / 5 MB** available.
- Estimated consumption for **391 records** (~2 KB/record): **~0.78 MB** (~15.6% of limit). Safe headroom remaining.

## 2. Dependency-Ordered CSV Datasets (`data/`)
| Order | File | Object | Records | External ID / Upsert Key | Parent Mapping |
|---:|---|---|---:|---|---|
| 1 | `01_company_accounts.csv` | `Account` (`Company` RT) | 10 | `Corporate_Identity_Number__c` | — |
| 2 | `02_campuses.csv` | `Campus__c` | 3 | `Campus_Code__c` | — |
| 3 | `03_programmes.csv` | `Programme__c` | 12 | `Programme_Code__c` | `Campus__r.Campus_Code__c` |
| 4 | `04_document_types.csv` | `Document_Type__c` | 6 | `Document_Type_Code__c` *(Deployed Live: `0Afbm00000tu4PRCAY`)* | — |
| 5 | `05_applicant_contacts.csv` | `Contact` | 150 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| 6 | `06_applications.csv` | `Application__c` | 150 | `Migration_Key__c` *(Deployed Live: `0Afbm00000tu4PRCAY`)* | `Applicant__r.Student_ID__c`, `Programme__r.Programme_Code__c` |
| 7 | `07_final_year_students.csv` | `Contact` | 60 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| **Total** | | | **391** | | |

## 3. Automated Validation Results (`scripts/data/generate_migration_csvs.ps1` & `validate_migration_idempotency.ps1`)
- Unique External IDs verified across `Corporate_Identity_Number__c`, `Campus_Code__c`, `Programme_Code__c`, `Document_Type_Code__c`, `Migration_Key__c`, and `Student_ID__c` (`210` total unique Contact IDs).
- Byte-for-byte SHA-256 determinism confirmed across two isolated regenerations.
- All parent key references resolve cleanly (`0` orphans).
- Validation rules pre-checked: `VR-02` International Passport & Quota (`30/30` International rows valid), `Entrance_Score__c` 0–100, `Qualifying_Exam_Percentage__c` 0–100, `CGPA__c` 0–10, `Active_Backlogs__c >= 0`.
- `Interview` status deliberately excluded from `06_applications.csv` so `VR_App_Interview_Docs_Verified` (`VR-01`) never blocks initial import.
- **Total Validation Errors**: **`0`**.

## 4. Phase 11.5 Idempotency Remediation Status
- **Deployed live & verified** (`0Afbm00000tu4PRCAY`, dry-run `0Afbm00000tu465CAA`, API `68.0`):
  - `Document_Type__c.Document_Type_Code__c` (`00Nbm00004QTi6IEAT` — `Text(40)`, `Unique`, `ExternalId`, case-insensitive, `required=true`)
  - `Application__c.Migration_Key__c` (`00Nbm00004QTi6HEAT` — `Text(80)`, `Unique`, `ExternalId`, case-insensitive, `required=false`; AutoNumber `Name` `APP-{000000}` unchanged)
- **Data import status**: **NOT executed** (awaiting Approval 2).
- **Local in-memory upsert simulation**: Run 1 inserted `391` records; Run 2 inserted `0`, updated `391`, with `0` unexpected overwrites. *(Live Salesforce API upsert idempotency test pending Approval 2.)*
- See [Data_Migration_Execution_Plan.md](Data_Migration_Execution_Plan.md) for the full two-gate execution plan.
