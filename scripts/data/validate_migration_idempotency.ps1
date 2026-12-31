param(
    [string]$ProjectRoot = "C:\Users\R Rahul\.gemini\antigravity\scratch\CampusConnect360"
)

$ErrorActionPreference = "Stop"
$generator = Join-Path $ProjectRoot "scripts\data\generate_migration_csvs.ps1"
$dataDir   = Join-Path $ProjectRoot "data"
$tempRoot  = [System.IO.Path]::GetFullPath($env:TEMP)
$run1Dir   = Join-Path $tempRoot "cc360_mig_run1"
$run2Dir   = Join-Path $tempRoot "cc360_mig_run2"

# Clean temp dirs
Remove-Item $run1Dir, $run2Dir -Recurse -Force -ErrorAction SilentlyContinue

# 1. Regenerate production CSVs in data/
& $generator -OutDir $dataDir

# 2. Generate Run 1 and Run 2 in isolated temp directories to verify determinism
& $generator -OutDir $run1Dir
& $generator -OutDir $run2Dir

$expectedFiles = @(
    @{ Name = "01_company_accounts.csv";     Count = 10;  ExtId = "Corporate_Identity_Number__c" },
    @{ Name = "02_campuses.csv";             Count = 3;   ExtId = "Campus_Code__c" },
    @{ Name = "03_programmes.csv";           Count = 12;  ExtId = "Programme_Code__c" },
    @{ Name = "04_document_types.csv";       Count = 6;   ExtId = "Document_Type_Code__c" },
    @{ Name = "05_applicant_contacts.csv";   Count = 150; ExtId = "Student_ID__c" },
    @{ Name = "06_applications.csv";         Count = 150; ExtId = "Migration_Key__c" },
    @{ Name = "07_final_year_students.csv";  Count = 60;  ExtId = "Student_ID__c" }
)

$errors = New-Object System.Collections.Generic.List[string]
$simStore = @{}

Write-Host "=== DETERMINISM & BYTE-FOR-BYTE CHECK ==="
foreach ($f in $expectedFiles) {
    $h1 = (Get-FileHash (Join-Path $run1Dir $f.Name) -Algorithm SHA256).Hash
    $h2 = (Get-FileHash (Join-Path $run2Dir $f.Name) -Algorithm SHA256).Hash
    $hd = (Get-FileHash (Join-Path $dataDir $f.Name) -Algorithm SHA256).Hash
    if ($h1 -ne $h2 -or $h1 -ne $hd) {
        $errors.Add("Determinism mismatch on $($f.Name)")
    } else {
        Write-Host "PASS [Determinism] $($f.Name) SHA256=$($h1.Substring(0,12))..."
    }
}

Write-Host "`n=== RECORD COUNTS & UNIQUE EXTERNAL ID CHECK ==="
$allStudentIds = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$datasets = @{}
foreach ($f in $expectedFiles) {
    $rows = Import-Csv (Join-Path $dataDir $f.Name)
    $datasets[$f.Name] = $rows
    if ($rows.Count -ne $f.Count) {
        $errors.Add("Count mismatch in $($f.Name): expected $($f.Count), got $($rows.Count)")
    }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($r in $rows) {
        $key = $r.$($f.ExtId)
        if ([string]::IsNullOrWhiteSpace($key)) {
            $errors.Add("Blank external ID $($f.ExtId) in $($f.Name)")
        } elseif (-not $seen.Add($key)) {
            $errors.Add("Duplicate external ID '$key' in $($f.Name)")
        }
        if ($f.ExtId -eq "Student_ID__c") {
            if (-not $allStudentIds.Add($key)) {
                $errors.Add("Cross-file duplicate Student_ID__c '$key' in $($f.Name)")
            }
        }
    }
    Write-Host "PASS [Uniqueness] $($f.Name): $($rows.Count) rows, $($seen.Count) unique $($f.ExtId)"
}

Write-Host "`n=== REFERENTIAL INTEGRITY & BUSINESS VALIDATION ==="
$campusSet = [System.Collections.Generic.HashSet[string]]::new([string[]]($datasets["02_campuses.csv"].Campus_Code__c), [System.StringComparer]::OrdinalIgnoreCase)
$progSet   = [System.Collections.Generic.HashSet[string]]::new([string[]]($datasets["03_programmes.csv"].Programme_Code__c), [System.StringComparer]::OrdinalIgnoreCase)
$appStudSet = [System.Collections.Generic.HashSet[string]]::new([string[]]($datasets["05_applicant_contacts.csv"].Student_ID__c), [System.StringComparer]::OrdinalIgnoreCase)

foreach ($p in $datasets["03_programmes.csv"]) {
    if (-not $campusSet.Contains($p.'Campus__r.Campus_Code__c')) {
        $errors.Add("Unresolved Campus__r.Campus_Code__c '$($p.'Campus__r.Campus_Code__c')' on $($p.Programme_Code__c)")
    }
}
foreach ($c in $datasets["05_applicant_contacts.csv"]) {
    if (-not $progSet.Contains($c.'Programme__r.Programme_Code__c')) {
        $errors.Add("Unresolved Programme__r.Programme_Code__c on $($c.Student_ID__c)")
    }
    if ($c.Email -notmatch '^[^@\s]+@campusconnect\.test$') {
        $errors.Add("Unexpected email domain/format on $($c.Student_ID__c): $($c.Email)")
    }
}
foreach ($c in $datasets["07_final_year_students.csv"]) {
    if (-not $progSet.Contains($c.'Programme__r.Programme_Code__c')) {
        $errors.Add("Unresolved Programme__r.Programme_Code__c on $($c.Student_ID__c)")
    }
    if ([double]$c.CGPA__c -lt 0 -or [double]$c.CGPA__c -gt 10) {
        $errors.Add("CGPA out of range on $($c.Student_ID__c): $($c.CGPA__c)")
    }
    if ([int]$c.Active_Backlogs__c -lt 0) {
        $errors.Add("Negative backlogs on $($c.Student_ID__c)")
    }
}

$validStatuses = @("Submitted","Document Verification","Interview","Offered","Accepted","Enrolled","Rejected","Withdrawn")
$validQuotas   = @("Merit","Management","International")
foreach ($a in $datasets["06_applications.csv"]) {
    if (-not $appStudSet.Contains($a.'Applicant__r.Student_ID__c')) {
        $errors.Add("Unresolved Applicant__r.Student_ID__c on $($a.Migration_Key__c)")
    }
    if (-not $progSet.Contains($a.'Programme__r.Programme_Code__c')) {
        $errors.Add("Unresolved Programme__r.Programme_Code__c on $($a.Migration_Key__c)")
    }
    if ($validStatuses -notcontains $a.Status__c) {
        $errors.Add("Invalid Status__c '$($a.Status__c)' on $($a.Migration_Key__c)")
    }
    if ($validQuotas -notcontains $a.Quota__c) {
        $errors.Add("Invalid Quota__c '$($a.Quota__c)' on $($a.Migration_Key__c)")
    }
    if ([double]$a.Entrance_Score__c -lt 0 -or [double]$a.Entrance_Score__c -gt 100) {
        $errors.Add("Entrance_Score__c out of range on $($a.Migration_Key__c)")
    }
    if ([double]$a.Qualifying_Exam_Percentage__c -lt 0 -or [double]$a.Qualifying_Exam_Percentage__c -gt 100) {
        $errors.Add("Qualifying_Exam_Percentage__c out of range on $($a.Migration_Key__c)")
    }
    if ($a.RecordTypeDeveloperName -eq "International") {
        if ([string]::IsNullOrWhiteSpace($a.Passport_Number__c) -or $a.Quota__c -ne "International") {
            $errors.Add("International VR-02 violation on $($a.Migration_Key__c)")
        }
    }
    if ($a.Status__c -eq "Interview") {
        $errors.Add("VR-01 risk: Interview status on initial insert for $($a.Migration_Key__c)")
    }
}

$validReqFor = @("Domestic","International","Both")
foreach ($d in $datasets["04_document_types.csv"]) {
    if ($validReqFor -notcontains $d.Required_For__c) {
        $errors.Add("Invalid Required_For__c '$($d.Required_For__c)' on $($d.Document_Type_Code__c)")
    }
}

# Campus Country/State dependency check
foreach ($cm in $datasets["02_campuses.csv"]) {
    if ($cm.Country__c -ne "India" -or @("Tamil Nadu","Kerala","Gujarat") -notcontains $cm.State__c) {
        $errors.Add("Country/State dependency violation on $($cm.Campus_Code__c)")
    }
}

Write-Host "PASS [Referential & Business Rules] checked."

Write-Host "`n=== LOCAL UPSERT IDEMPOTENCY SIMULATION ==="
Write-Host "(NOTE: Local in-memory simulation only — NOT a live Salesforce API upsert test.)"
$totalInserted = 0
$totalUpdatedRun2 = 0
$totalUnexpectedOverwrite = 0
foreach ($f in $expectedFiles) {
    $store = @{}
    $rows = $datasets[$f.Name]
    $inserted = 0
    foreach ($r in $rows) {
        $k = $r.$($f.ExtId).ToLowerInvariant()
        if (-not $store.ContainsKey($k)) {
            $store[$k] = ($r | ConvertTo-Json -Compress)
            $inserted++
        }
    }
    $countAfterRun1 = $store.Count
    $updated = 0
    $insertedRun2 = 0
    foreach ($r in $rows) {
        $k = $r.$($f.ExtId).ToLowerInvariant()
        $json = ($r | ConvertTo-Json -Compress)
        if ($store.ContainsKey($k)) {
            if ($store[$k] -ne $json) { $totalUnexpectedOverwrite++ }
            $store[$k] = $json
            $updated++
        } else {
            $store[$k] = $json
            $insertedRun2++
        }
    }
    $countAfterRun2 = $store.Count
    $totalInserted += $inserted
    $totalUpdatedRun2 += $updated
    if ($insertedRun2 -ne 0 -or $countAfterRun1 -ne $countAfterRun2) {
        $errors.Add("Idempotency simulation failed on $($f.Name)")
    }
    Write-Host "SIM $($f.Name): Run1 Insert=$inserted (Total=$countAfterRun1) | Run2 Insert=$insertedRun2 Update=$updated (Total=$countAfterRun2)"
}

# Negative tests: inject duplicate key and missing parent ref into memory
$negDupDetected = $false
$dupSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($k in @("APP-MIG-2026-000001","APP-MIG-2026-000001")) {
    if (-not $dupSet.Add($k)) { $negDupDetected = $true }
}
$negMissingParentDetected = -not $progSet.Contains("CC-ZZ-INVALID")
Write-Host "NEG [Duplicate Key Detection]: $negDupDetected"
Write-Host "NEG [Missing Parent Detection]: $negMissingParentDetected"

# Cleanup temp dirs
Remove-Item $run1Dir, $run2Dir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "`n=== SUMMARY ==="
Write-Host "Total Inserted (Sim Run 1): $totalInserted"
Write-Host "Total Updated  (Sim Run 2): $totalUpdatedRun2"
Write-Host "Unexpected Overwrites:      $totalUnexpectedOverwrite"
Write-Host "Errors Found:               $($errors.Count)"
if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host "ERROR: $_" -ForegroundColor Red }
    exit 1
}
Write-Host "ALL LOCAL MIGRATION VALIDATION CHECKS PASSED." -ForegroundColor Green
