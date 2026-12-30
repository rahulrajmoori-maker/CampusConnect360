# CampusConnect 360 — Deployment Strategy

## 1. Org Characteristics

`CampusConnect` is a **Salesforce Developer Edition** org with **no source tracking** (`NonSourceTrackedOrgError` confirmed via `sf project deploy preview`). Therefore:

- Always validate with `sf project deploy start --dry-run --api-version 68.0 --wait 10`.
- Deploy strictly scoped `--source-dir` batches in dependency order.
- Never deploy destructive changes without explicit user approval and prior backup.

## 2. Standard Phase Deployment Loop

1. **Dry-Run Validation**: Run `--dry-run --api-version 68.0` on the exact batch folder/files.
2. **Test Verification** (Apex phases): Run `--test-level RunLocalTests` or targeted `--tests`.
3. **Approval Gate**: Present validated component list, deploy ID, and any warnings.
4. **Live Deployment**: Execute `sf project deploy start` only after explicit approval.
5. **Post-Deploy Verification**: Verify objects/fields/metadata directly in `CampusConnect` via `sf sobject describe`, SOQL, or metadata retrieve.
6. **Git Checkpoint**: Commit verified phase work on its feature branch and merge cleanly when approved.

## 3. Exact Next Commands (Phase 1 Live Deployment — Pending Approval)

```powershell
Set-Location "C:\Users\R Rahul\.gemini\antigravity\scratch\CampusConnect360"
sf project deploy start --source-dir force-app/main/default/objects --target-org CampusConnect --api-version 68.0 --wait 10
sf sobject describe --sobject Campus__c --target-org CampusConnect
sf sobject describe --sobject Programme__c --target-org CampusConnect
```

## 4. Rollback & Protection

- Git checkpoint `e696f1e` preserves the exact pre-deployment Batch 1 metadata.
- Developer Edition orgs do not have automated sandbox rollback; keep batches small, additive, and verified via dry-run before every live deploy.
- Never touch or overwrite the 6 unrelated existing custom objects (`Broker__c`, `Electronics__c`, `Property__c`, `Travel_Expense__c`, `math__c`, `showroom__c`).
