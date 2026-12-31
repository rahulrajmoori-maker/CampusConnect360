param(
    [string]$OutDir = "C:\Users\R Rahul\.gemini\antigravity\scratch\CampusConnect360\data"
)

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# 1. Company Accounts (10)
$industries = @("Technology","Finance","Consulting","Manufacturing","Healthcare","Telecommunications","Energy","Retail","Education","Media")
$companies = 1..10 | ForEach-Object {
    [pscustomobject]@{
        Name = "DemoPartner Corp $_"
        Corporate_Identity_Number__c = ("U72200TN2026PTC{0:D6}" -f $_)
        Industry = $industries[$_ - 1]
    }
}
$companies | Export-Csv "$OutDir\01_company_accounts.csv" -NoTypeInformation -Encoding UTF8

# 2. Campuses (3)
$campuses = @(
    [pscustomobject]@{ Name = "Chennai Campus"; Campus_Code__c = "CC-TN-01"; Country__c = "India"; State__c = "Tamil Nadu"; City__c = "Chennai"; Is_Active__c = "true" },
    [pscustomobject]@{ Name = "Kochi Campus"; Campus_Code__c = "CC-KL-01"; Country__c = "India"; State__c = "Kerala"; City__c = "Kochi"; Is_Active__c = "true" },
    [pscustomobject]@{ Name = "Ahmedabad Campus"; Campus_Code__c = "CC-GJ-01"; Country__c = "India"; State__c = "Gujarat"; City__c = "Ahmedabad"; Is_Active__c = "true" }
)
$campuses | Export-Csv "$OutDir\02_campuses.csv" -NoTypeInformation -Encoding UTF8

# 3. Programmes (12 - 4 per campus)
$degrees = @(
    @{ Code = "BTECH"; Name = "B.Tech Computer Science"; Degree = "B.Tech"; Fee = 180000; Intake = 60; Merit = 40; Mgmt = 15; Intl = 5; MinPct = 65 },
    @{ Code = "MTECH"; Name = "M.Tech Data Science"; Degree = "M.Tech"; Fee = 210000; Intake = 30; Merit = 20; Mgmt = 7; Intl = 3; MinPct = 60 },
    @{ Code = "MBA"; Name = "MBA Business Analytics"; Degree = "MBA"; Fee = 250000; Intake = 60; Merit = 36; Mgmt = 18; Intl = 6; MinPct = 55 },
    @{ Code = "BBA"; Name = "BBA Global Management"; Degree = "BBA"; Fee = 120000; Intake = 60; Merit = 42; Mgmt = 12; Intl = 6; MinPct = 50 }
)
$programmes = @()
foreach ($c in $campuses) {
    $short = $c.Campus_Code__c.Split('-')[1]
    foreach ($d in $degrees) {
        $programmes += [pscustomobject]@{
            Name = "$short $($d.Name)"
            Programme_Code__c = "CC-$short-$($d.Code)"
            "Campus__r.Campus_Code__c" = $c.Campus_Code__c
            Degree__c = $d.Degree
            Annual_Fee__c = $d.Fee
            Total_Intake__c = $d.Intake
            Merit_Seats__c = $d.Merit
            Management_Seats__c = $d.Mgmt
            International_Seats__c = $d.Intl
            Minimum_Qualifying_Percentage__c = $d.MinPct
            Is_Active__c = "true"
        }
    }
}
$programmes | Export-Csv "$OutDir\03_programmes.csv" -NoTypeInformation -Encoding UTF8

# 4. Document Types (6) - Deterministic External ID: Document_Type_Code__c
$docTypes = @(
    [pscustomobject]@{ Document_Type_Code__c = "BOTH_CLASS_10"; Name = "Class 10 Marksheet"; Required_For__c = "Both"; Is_Active__c = "true" },
    [pscustomobject]@{ Document_Type_Code__c = "BOTH_CLASS_12"; Name = "Class 12 Marksheet"; Required_For__c = "Both"; Is_Active__c = "true" },
    [pscustomobject]@{ Document_Type_Code__c = "DOM_ID_PROOF"; Name = "ID Proof"; Required_For__c = "Domestic"; Is_Active__c = "true" },
    [pscustomobject]@{ Document_Type_Code__c = "DOM_TRANSFER_CERT"; Name = "Transfer Certificate"; Required_For__c = "Domestic"; Is_Active__c = "true" },
    [pscustomobject]@{ Document_Type_Code__c = "INT_PASSPORT"; Name = "Passport"; Required_For__c = "International"; Is_Active__c = "true" },
    [pscustomobject]@{ Document_Type_Code__c = "INT_VISA_COPY"; Name = "Visa Copy"; Required_For__c = "International"; Is_Active__c = "true" }
)
$docTypes | Export-Csv "$OutDir\04_document_types.csv" -NoTypeInformation -Encoding UTF8

# 5. Applicant Contacts (150)
$applicants = 1..150 | ForEach-Object {
    $prog = $programmes[($_ - 1) % $programmes.Count]
    $year = 2003 + ($_ % 5)
    $month = (($_ % 12) + 1)
    $day = (($_ % 27) + 1)
    [pscustomobject]@{
        FirstName = "Applicant"
        LastName = ("Demo{0:D3}" -f $_)
        Email = ("applicant.{0:D3}@campusconnect.test" -f $_)
        Student_ID__c = ("CC-APP-{0:D4}" -f $_)
        Date_of_Birth__c = ("{0:D4}-{1:D2}-{2:D2}" -f $year, $month, $day)
        "Programme__r.Programme_Code__c" = $prog.Programme_Code__c
    }
}
$applicants | Export-Csv "$OutDir\05_applicant_contacts.csv" -NoTypeInformation -Encoding UTF8

# 6. Applications (150) - Deterministic External ID: Migration_Key__c
$statuses = @("Submitted","Document Verification","Offered","Accepted","Enrolled","Rejected","Withdrawn")
$applications = 1..150 | ForEach-Object {
    $isIntl = ($_ % 5 -eq 0)
    $quota = if ($isIntl) { "International" } elseif ($_ % 3 -eq 0) { "Management" } else { "Merit" }
    $prog = $programmes[($_ - 1) % $programmes.Count]
    [pscustomobject]@{
        Migration_Key__c = ("APP-MIG-2026-{0:D6}" -f $_)
        "Applicant__r.Student_ID__c" = ("CC-APP-{0:D4}" -f $_)
        "Programme__r.Programme_Code__c" = $prog.Programme_Code__c
        RecordTypeDeveloperName = if ($isIntl) { "International" } else { "Domestic" }
        Quota__c = $quota
        Entrance_Score__c = 50 + ($_ % 48)
        Qualifying_Exam_Percentage__c = 55 + ($_ % 43)
        Status__c = $statuses[$_ % $statuses.Count]
        Passport_Number__c = if ($isIntl) { ("P{0:D7}" -f (1000000 + $_)) } else { "" }
    }
}
$applications | Export-Csv "$OutDir\06_applications.csv" -NoTypeInformation -Encoding UTF8

# 7. Final-year Student Contacts (60)
$students = 1..60 | ForEach-Object {
    $prog = $programmes[($_ - 1) % $programmes.Count]
    $cgpa = [math]::Round(5.8 + (($_ % 39) * 0.1), 2)
    [pscustomobject]@{
        FirstName = "Student"
        LastName = ("FinalYear{0:D2}" -f $_)
        Email = ("student.fy{0:D2}@campusconnect.test" -f $_)
        Student_ID__c = ("CC-FY-{0:D4}" -f $_)
        Date_of_Birth__c = ("{0:D4}-{1:D2}-{2:D2}" -f (2003 + ($_ % 2)), (($_ % 12) + 1), (($_ % 27) + 1))
        CGPA__c = $cgpa
        Active_Backlogs__c = ($_ % 4)
        "Programme__r.Programme_Code__c" = $prog.Programme_Code__c
        Graduation_Year__c = 2027
    }
}
$students | Export-Csv "$OutDir\07_final_year_students.csv" -NoTypeInformation -Encoding UTF8

Write-Host "Generated 7 CSV datasets (391 total records) in $OutDir"
