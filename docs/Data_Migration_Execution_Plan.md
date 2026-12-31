# CampusConnect 360 — Data Migration Execution Plan (Phase 11.5)

> **APPROVAL GATE**: This plan strictly separates **Approval 1 (Schema Deployment — COMPLETED `0Afbm00000tu4PRCAY`)** from **Approval 2 (Synthetic Data Import — NOT YET AUTHORIZED)**. **Zero records have been imported.**

- **Target Org**: `CampusConnect` (`00Dbm0000180OwZEAU`, API `68.0`)
- **Branch**: `feature/phase-11-5-migration-hardening`
- **Source Generator**: `scripts/data/generate_migration_csvs.ps1`
- **Local Validator**: `scripts/data/validate_migration_idempotency.ps1`

## 1. Pre-Import Live Record Counts (Verified `2026-12-31`)
| Object | Live Count | Storage Note |
|---|---:|---|
| `Account` | `6` | Pre-existing records untouched |
| `Contact` | `5` | Pre-existing records untouched |
| `Campus__c` | `0` | Empty |
| `Programme__c` | `0` | Empty |
| `Document_Type__c` | `0` | Empty |
| `Application__c` | `0` | Empty |
| `Application_Document__c` | `0` | Empty |
| `Placement_Drive__c` | `0` | Empty |
| `Drive_Application__c` | `0` | Empty |

- `DataStorageMB`: **`5 / 5 MB` remaining**
- `FileStorageMB`: **`20 / 20 MB` remaining**
- `DailyApiRequests`: **`14,999 / 15,000` remaining**
- **Conservative Storage Estimate (391 records)**: ~**0.78 MB** (`~2 KB/record`) — ~**15.6%** of `5 MB`.

## 2. Gate 1 — Required Schema Deployment (Requires Explicit Approval 1)
Deploy ONLY the two new External ID fields (do not deploy unrelated metadata):
1. `force-app/main/default/objects/Document_Type__c/fields/Document_Type_Code__c.field-meta.xml` (`Text(40)`, `Unique`, `ExternalId`, case-insensitive, `required=true`)
2. `force-app/main/default/objects/Application__c/fields/Migration_Key__c.field-meta.xml` (`Text(80)`, `Unique`, `ExternalId`, case-insensitive, `required=false` so manual UI records remain unaffected)

```powershell
# Preflight dry-run (run only after approval)
sf project deploy start --source-dir force-app/main/default/objects/Document_Type__c/fields/Document_Type_Code__c.field-meta.xml --source-dir force-app/main/default/objects/Application__c/fields/Migration_Key__c.field-meta.xml --target-org CampusConnect --dry-run --api-version 68.0 --wait 10
```

## 3. Gate 2 — Controlled Synthetic Data Import Sequence (Requires Explicit Approval 2)
Execute strictly in parent-to-child order. Use **Batch Size = 200** (or `50` for `Application__c` to reduce trigger/validation pressure).

| Order | CSV File | sObject | Rows | External ID (`--external-id`) | Parent Relationship Mapping |
|---:|---|---|---:|---|---|
| 1 | `data/01_company_accounts.csv` | `Account` | 10 | `Corporate_Identity_Number__c` | Set `RecordType` to `Company` (if mapping via Data Loader UI/CLI) |
| 2 | `data/02_campuses.csv` | `Campus__c` | 3 | `Campus_Code__c` | — |
| 3 | `data/03_programmes.csv` | `Programme__c` | 12 | `Programme_Code__c` | `Campus__r.Campus_Code__c` |
| 4 | `data/04_document_types.csv` | `Document_Type__c` | 6 | `Document_Type_Code__c` | — |
| 5 | `data/05_applicant_contacts.csv` | `Contact` | 150 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| 6 | `data/06_applications.csv` | `Application__c` | 150 | `Migration_Key__c` | `Applicant__r.Student_ID__c`, `Programme__r.Programme_Code__c`, `RecordTypeDeveloperName` |
| 7 | `data/07_final_year_students.csv` | `Contact` | 60 | `Student_ID__c` | `Programme__r.Programme_Code__c` |
| **Total** | | | **391** | | |

### Example `sf data upsert bulk` Commands (Run ONLY after Approval 2)
```powershell
sf data upsert bulk --sobject Account --file data/01_company_accounts.csv --external-id Corporate_Identity_Number__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Campus__c --file data/02_campuses.csv --external-id Campus_Code__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Programme__c --file data/03_programmes.csv --external-id Programme_Code__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Document_Type__c --file data/04_document_types.csv --external-id Document_Type_Code__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Contact --file data/05_applicant_contacts.csv --external-id Student_ID__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Application__c --file data/06_applications.csv --external-id Migration_Key__c --target-org CampusConnect --wait 10
sf data upsert bulk --sobject Contact --file data/07_final_year_students.csv --external-id Student_ID__c --target-org CampusConnect --wait 10
```
*(Note: For `Account` `Company` RecordType and `Application__c` `RecordTypeDeveloperName`, verify Data Loader / Bulk API column mapping to `RecordType.DeveloperName` before executing.)*

### Impact of Existing Draft Flows
- All 4 Phase 6 Flows are **`Draft`** and will **not** fire during import.
- `Application_After_Save_Document_Checklist` has `<recordTriggerType>Create</recordTriggerType>`. If later activated, upsert reruns matching `Migration_Key__c` perform **Updates** (not Creates), preventing duplicate checklist rows for existing applications.

## 4. Failure Recovery & Duplicate Resolution
1. Export Bulk API failed-row CSV (`sf data bulk results`).
2. Fix offending source data in `scripts/data/generate_migration_csvs.ps1` (do not hand-edit generated CSVs).
3. Check for duplicates via SOQL `GROUP BY <ExternalId> HAVING COUNT(Id) > 1` (prevented at database layer by `unique=true`).
4. Re-run `scripts/data/validate_migration_idempotency.ps1`, then re-run **upsert** on only failed or full dataset (idempotent via External IDs).

## 5. Post-Import Verification Queries
```sql
SELECT COUNT() FROM Account WHERE Corporate_Identity_Number__c LIKE 'U72200TN2026PTC%' -- Expected: 10
SELECT COUNT() FROM Campus__c -- Expected: 3
SELECT COUNT() FROM Programme__c -- Expected: 12
SELECT COUNT() FROM Document_Type__c -- Expected: 6
SELECT COUNT() FROM Contact WHERE Student_ID__c LIKE 'CC-APP-%' -- Expected: 150
SELECT COUNT() FROM Application__c WHERE Migration_Key__c LIKE 'APP-MIG-2026-%' -- Expected: 150
SELECT COUNT() FROM Contact WHERE Student_ID__c LIKE 'CC-FY-%' -- Expected: 60
```
Confirm `DataStorageMB` remains well above 3.5 MB remaining via `sf org list limits --target-org CampusConnect`.

## 6. Rollback & Recovery Considerations
- Pre-existing records (`6` Accounts, `5` Contacts) carry no synthetic external IDs (`Corporate_Identity_Number__c` / `Student_ID__c` prefix filters isolate imported records).
- **Never** run unscoped deletes. If rollback is explicitly authorized, delete child-to-parent (`Application__c` → `Contact` → `Document_Type__c` → `Programme__c` → `Campus__c` → `Account`) filtering strictly on the synthetic external-ID prefixes above.
