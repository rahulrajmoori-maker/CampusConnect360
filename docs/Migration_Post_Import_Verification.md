# CampusConnect 360 — Migration Post-Import Verification (Phase 11)

Run immediately after Approval 2 import (and again after a second upsert run to prove live idempotency):
- `Account WHERE Corporate_Identity_Number__c LIKE 'U72200TN2026PTC%'` → expected **`10`** (total `Account` = `16`)
- `Campus__c` → expected **`3`**
- `Programme__c` → expected **`12`**
- `Document_Type__c` → expected **`6`**
- `Contact WHERE Student_ID__c LIKE 'CC-APP-%'` → expected **`150`**
- `Application__c WHERE Migration_Key__c LIKE 'APP-MIG-2026-%'` → expected **`150`** (total `Application__c` = `150`, AutoNumber `APP-000001`+ populated)
- `Contact WHERE Student_ID__c LIKE 'CC-FY-%'` → expected **`60`** (total `Contact` = `215`)
- Verify `DataStorageMB` remaining via `sf org list limits --target-org CampusConnect`.
- Verify zero duplicate external IDs using `GROUP BY <ExternalId> HAVING COUNT(Id) > 1`.
