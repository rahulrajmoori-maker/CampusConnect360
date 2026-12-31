# CampusConnect 360 — Migration Preflight Report (Phase 11)

- **Date**: `2026-12-31` | **Org**: `CampusConnect` (`00Dbm0000180OwZEAU`, API `68.0`)
- **Schema Gate 1**: **DEPLOYED (`0Afbm00000tu4PRCAY`)** — `Document_Type__c.Document_Type_Code__c` & `Application__c.Migration_Key__c` live.
- **Data Import Gate 2**: **NOT EXECUTED** (awaiting explicit owner approval).

## Live Record Types Verified (Read-Only SOQL)
| sObject | `DeveloperName` | `IsActive` | RecordType ID |
|---|---|---:|---|
| `Account` | `Company` | `true` | `012bm00000ERMUDAA5` |
| `Application__c` | `Domestic` | `true` | `012bm00000ERNdBAAX` |
| `Application__c` | `International` | `true` | `012bm00000ERNdCAAX` |

## Capacity & Validation
- `DataStorageMB`: **`5 / 5 MB`** remaining (est. ~`0.78 MB` for `391` rows, ~`15.6%`).
- `DailyApiRequests`: **`14,999 / 15,000`** remaining.
- `validate_migration_idempotency.ps1`: **Exit `0`**, `391` rows, SHA-256 deterministic, `0` duplicate keys, `0` orphan references, local upsert simulation Run 1=`391` insert / Run 2=`0` insert + `391` update.
- **Data Encoding**: UTF-8 CSVs with exact API column headers.
