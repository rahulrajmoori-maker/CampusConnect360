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
| 4 | `04_document_types.csv` | `Document_Type__c` | 6 | `Name` (no Ext ID field yet — check before re-run!) | — |
| 5 | `05_applicant_contacts.csv` | `Contact` | 150 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| 6 | `06_applications.csv` | `Application__c` | 150 | *(No External ID field on `Application__c` — see blocker)* | `Applicant__r.Student_ID__c`, `Programme__r.Programme_Code__c` |
| 7 | `07_final_year_students.csv` | `Contact` | 60 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| **Total** | | | **391** | | |

## 3. Automated Validation Results (`scripts/data/generate_migration_csvs.ps1`)
- Unique External IDs verified across `Corporate_Identity_Number__c`, `Campus_Code__c`, `Programme_Code__c`, and `Student_ID__c` (`210` total unique Contact IDs).
- All parent key references resolve cleanly (`0` orphans).
- Validation rules pre-checked: `VR-02` International Passport & Quota (`30/30` International rows valid), `Entrance_Score__c` 0–100, `Qualifying_Exam_Percentage__c` 0–100, `CGPA__c` 0–10, `Active_Backlogs__c >= 0`.
- `Interview` status deliberately excluded from `06_applications.csv` so `VR_App_Interview_Docs_Verified` (`VR-01`) never blocks initial import.
- **Total Validation Errors**: **`0`**.

## 4. Idempotency Blockers (Honest Notes)
- `Document_Type__c` and `Application__c` do **not** currently have custom External ID fields — re-running CSV imports for files `04` and `06` via Bulk API upsert requires adding external IDs or matching on existing IDs first.
- All other objects (`Account`, `Campus__c`, `Programme__c`, `Contact`) support true idempotent external-ID upserts.
