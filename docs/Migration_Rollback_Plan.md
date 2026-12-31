# CampusConnect 360 — Migration Rollback Plan (Phase 11)

- Pre-existing records (`6` Accounts, `5` Contacts) have **no** synthetic external ID prefixes and must **never** be deleted.
- If rollback is explicitly authorized after import, delete strictly **child-to-parent** filtered on synthetic prefixes only:
  1. `Application__c` where `Migration_Key__c LIKE 'APP-MIG-2026-%'`
  2. `Contact` where `Student_ID__c LIKE 'CC-FY-%'` or `Student_ID__c LIKE 'CC-APP-%'`
  3. `Document_Type__c` where `Document_Type_Code__c IN ('BOTH_CLASS_10','BOTH_CLASS_12','DOM_ID_PROOF','DOM_TRANSFER_CERT','INT_PASSPORT','INT_VISA_COPY')`
  4. `Programme__c` where `Programme_Code__c LIKE 'CC-%'`
  5. `Campus__c` where `Campus_Code__c LIKE 'CC-%'`
  6. `Account` where `Corporate_Identity_Number__c LIKE 'U72200TN2026PTC%'`
- Re-verify `Account=6`, `Contact=5`, and custom object counts=`0` after rollback.
