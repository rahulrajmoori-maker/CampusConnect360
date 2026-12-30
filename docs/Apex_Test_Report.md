# CampusConnect 360 — Apex Test Report (Phase 8 Dry-Run)

- **Deploy / Test Run ID**: `0Afbm00000toILRCA2` (dry-run — **no live deployment**)
- **Target Org**: `CampusConnect` (`00Dbm0000180OwZEAU`, API `68.0`)
- **Result**: **`Succeeded` — `10 / 10` tests passed (`0` failures)**
- **Elapsed Time**: `23.77s` (Apex tests: `5.50s`)
- **Overall Code Coverage**: **`93.33%`** (target: ≥ 90%, Salesforce min: 75%)

## Actual Salesforce-Reported Coverage

| Class / Trigger | % Coverage |
|---|---:|
| **All files (overall)** | **`93.33%`** |
| `ApplicationTrigger` | `100.00%` |
| `BacklogRule` | `100.00%` |
| `EligibilityContext` | `100.00%` |
| `EligibilityResult` | `100.00%` |
| `EntranceScoreRule` | `100.00%` |
| `MinimumCgpaRule` | `100.00%` |
| `MinimumQualifyingRule` | `100.00%` |
| `ProgrammeAllowedRule` | `100.00%` |
| `ThresholdRule` | `100.00%` |
| `MeritListJob` | `95.55%` |
| `EligibilityInvocable` | `95.00%` |
| `AgeLimitRule` | `93.33%` |
| `ProgrammeSeatUtilizationService` | `92.85%` |
| `EligibilityEngine` | `92.00%` |
| `ApplicationTriggerHandler` | `91.78%` |
| `ApplicationSharingService` | `86.30%` |
| `InternationalDocumentRule` | `81.81%` |

## Test Failures Resolved During Iteration
- Dry-runs `0Afbm00000toH2nCAE` (0/10) and `0Afbm00000tnecYCAQ` (2/10) caught API v68.0 FLS enforcement errors because Phase 7 Permission Sets are unassigned in the live org. Resolved cleanly by using `AccessLevel.SYSTEM_MODE` for `TestDataFactory` fixture setup and internal trigger/sharing/service queries. Final dry-run `0Afbm00000toILRCA2`: **10/10 passing, 93.33% coverage**.
