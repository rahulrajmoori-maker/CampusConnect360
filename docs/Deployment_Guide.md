# CampusConnect 360 — Deployment Guide

## Prerequisites
- Salesforce CLI (`sf`) v2.x (`@salesforce/cli/2.162.7` verified)
- Git
- Salesforce Developer Edition org (API `68.0`)

## Authentication
```powershell
sf org login web --alias CampusConnect --instance-url https://login.salesforce.com --set-default
sf org display --target-org CampusConnect
```

## Completed Live Deployments (in order)
1. **Phase 1**: `Campus__c`, `Programme__c` — `0Afbm00000tnk3dCAA` (`25/25`)
2. **Phase 2**: 8 remaining custom objects — `0Afbm00000tnsvdCAA` (`53/53`)
3. **Phase 2.5**: `Contact`, `Account`, `User` extensions — `0Afbm00000tnw6PCAQ` (`9/9`)
4. **Phase 3**: 14 formula & roll-up summary fields — `0Afbm00000tnj4MCAQ` (`14/14`)
5. **Phase 4**: 21 UI components (tabs, RTs, layouts, paths, apps, FlexiPages) — `0Afbm00000to4dRCAQ` (`21/21`)
6. **Phase 5**: `Bypass_Validation` + 19 validation rules — `0Afbm00000tnb6oCAA` (`20/20`)
7. **Phase 6**: 4 core Flows (`Draft`) — `0Afbm00000toAyzCAE` (`4/4`)
8. **Phase 7**: 4 PS, `Admissions_Head` PSG, `International_Office`, 3 queues — `0Afbm00000tnaNgCAI` (`9/9`)
9. **Phase 8**: 43 Apex/CMDT/Event components (`RunSpecifiedTests`) — `0Afbm00000tpeF3CAI` (`43/43`, `10/10`, `93.33%`)
10. **Phase 9**: 6 LWC/LMS/Controller components (`RunSpecifiedTests`) — `0Afbm00000tplV3CAI` (`6/6`, `5/5`, `95.2%`)

## Pending Deployments / Manual Steps
- **Phase 10 (Reports & Dashboard)**: Dry-run `0Afbm00000tpoj3CAA` (`9/9`) ready; deploy only after approval:
  `sf project deploy start --source-dir force-app/main/default/reports --source-dir force-app/main/default/dashboards --target-org CampusConnect --api-version 68.0 --wait 10`
- **Phase 11.5 (Migration Hardening Schema — Pending Approval 1)**: Deploy ONLY `Document_Type__c.Document_Type_Code__c` and `Application__c.Migration_Key__c` (NOT yet deployed).
- **Phase 11 (Data Migration — Pending Approval 2)**: Import `data/01_*.csv` through `07_*.csv` in order per [Data_Migration_Execution_Plan.md](Data_Migration_Execution_Plan.md) (`391` synthetic records).
- **UI Activation**: Assign `Domestic`/`International` layouts, activate FlexiPages (`driveBoard` + `driveFilters` onto `Placement_Drive_Record_Page`), and assign Permission Sets to authorized users.

## Testing
```powershell
sf apex run test --class-names EligibilityEngineTest --class-names ApplicationFrameworkTest --class-names DriveBoardControllerTest --code-coverage --result-format human --target-org CampusConnect --wait 10
```
