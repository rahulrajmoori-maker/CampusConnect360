@isTest
public class TestDataFactory {
    private static Integer counter = 1;

    public static void grantTestAccess() {
        List<PermissionSet> psList = [
            SELECT Id FROM PermissionSet
            WHERE Name IN ('Admissions_Core', 'Admissions_Management', 'Placement_Cell', 'Faculty_Interviewer')
        ];
        Set<Id> already = new Set<Id>();
        for (PermissionSetAssignment psa : [
            SELECT PermissionSetId FROM PermissionSetAssignment
            WHERE AssigneeId = :UserInfo.getUserId() AND PermissionSetId IN :psList
        ]) {
            already.add(psa.PermissionSetId);
        }
        List<PermissionSetAssignment> toInsert = new List<PermissionSetAssignment>();
        for (PermissionSet ps : psList) {
            if (!already.contains(ps.Id)) {
                toInsert.add(new PermissionSetAssignment(AssigneeId = UserInfo.getUserId(), PermissionSetId = ps.Id));
            }
        }
        if (!toInsert.isEmpty()) {
            System.runAs(new User(Id = UserInfo.getUserId())) {
                insert toInsert;
            }
        }
    }

    private static String nextCode(String prefix) {
        return prefix + '-' + String.valueOf(counter++);
    }

    public static Campus__c createCampus(String name, String state, Boolean doInsert) {
        Campus__c c = new Campus__c(
            Name = name,
            Campus_Code__c = nextCode('CMP'),
            Country__c = 'India',
            State__c = state,
            Is_Active__c = true
        );
        if (doInsert) {
            Database.insert(c, true, AccessLevel.SYSTEM_MODE);
        }
        return c;
    }

    public static Programme__c createProgramme(Id campusId, String name, Decimal minPct, Boolean active, Boolean doInsert) {
        Programme__c p = new Programme__c(
            Name = name,
            Programme_Code__c = nextCode('PRG'),
            Campus__c = campusId,
            Degree__c = 'B.Tech',
            Annual_Fee__c = 150000,
            Total_Intake__c = 60,
            Merit_Seats__c = 40,
            Management_Seats__c = 15,
            International_Seats__c = 5,
            Minimum_Qualifying_Percentage__c = minPct,
            Is_Active__c = active
        );
        if (doInsert) {
            Database.insert(p, true, AccessLevel.SYSTEM_MODE);
        }
        return p;
    }

    public static Contact createStudent(String lastName, Date dob, Decimal cgpa, Decimal backlogs, Id programmeId, Boolean doInsert) {
        Contact ct = new Contact(
            FirstName = 'Test',
            LastName = lastName,
            Email = lastName.toLowerCase().replace(' ', '') + counter + '@campusconnect.test',
            Student_ID__c = nextCode('STU'),
            Date_of_Birth__c = dob,
            CGPA__c = cgpa,
            Active_Backlogs__c = backlogs,
            Programme__c = programmeId,
            Graduation_Year__c = 2027
        );
        if (doInsert) {
            Database.insert(ct, true, AccessLevel.SYSTEM_MODE);
        }
        return ct;
    }

    public static Id getAppRecordTypeId(String developerName) {
        Map<String, RecordTypeInfo> byDev = Schema.SObjectType.Application__c.getRecordTypeInfosByDeveloperName();
        return byDev.containsKey(developerName) ? byDev.get(developerName).getRecordTypeId() : null;
    }

    public static Application__c createApplication(
        Id applicantId,
        Id programmeId,
        String rtDevName,
        String quota,
        Decimal entranceScore,
        Decimal qualifyingPct,
        String passportNo,
        Boolean doInsert
    ) {
        Application__c app = new Application__c(
            Applicant__c = applicantId,
            Programme__c = programmeId,
            RecordTypeId = getAppRecordTypeId(rtDevName),
            Quota__c = quota,
            Entrance_Score__c = entranceScore,
            Qualifying_Exam_Percentage__c = qualifyingPct,
            Passport_Number__c = passportNo,
            Status__c = 'Submitted'
        );
        if (doInsert) {
            Database.insert(app, true, AccessLevel.SYSTEM_MODE);
        }
        return app;
    }

    public static Document_Type__c createDocumentType(String name, String requiredFor, Boolean doInsert) {
        Document_Type__c dt = new Document_Type__c(
            Name = name,
            Document_Type_Code__c = nextCode('DOC'),
            Required_For__c = requiredFor,
            Is_Active__c = true
        );
        if (doInsert) {
            Database.insert(dt, true, AccessLevel.SYSTEM_MODE);
        }
        return dt;
    }

    public static Application_Document__c createApplicationDocument(Id appId, Id docTypeId, String status, Boolean doInsert) {
        Application_Document__c ad = new Application_Document__c(
            Application__c = appId,
            Document_Type__c = docTypeId,
            Status__c = status
        );
        if (doInsert) {
            Database.insert(ad, true, AccessLevel.SYSTEM_MODE);
        }
        return ad;
    }

    public static Interview__c createInterview(Id appId, Decimal comm, Decimal subj, Decimal att, Boolean doInsert) {
        Interview__c iv = new Interview__c(
            Application__c = appId,
            Interview_Date_Time__c = Datetime.now().addDays(1),
            Communication_Score__c = comm,
            Subject_Score__c = subj,
            Attitude_Score__c = att,
            Recommendation__c = 'Recommend'
        );
        if (doInsert) {
            Database.insert(iv, true, AccessLevel.SYSTEM_MODE);
        }
        return iv;
    }

    public static Scholarship__c createScholarship(Id appId, String type, Decimal pct, String status, String justification, Boolean doInsert) {
        Scholarship__c sch = new Scholarship__c(
            Application__c = appId,
            Type__c = type,
            Percentage__c = pct,
            Status__c = status,
            Justification__c = justification
        );
        if (doInsert) {
            Database.insert(sch, true, AccessLevel.SYSTEM_MODE);
        }
        return sch;
    }

    public static Placement_Drive__c createPlacementDrive(Id campusId, String role, Decimal minCgpa, Decimal maxBacklogs, Boolean doInsert) {
        Placement_Drive__c pd = new Placement_Drive__c(
            Campus__c = campusId,
            Job_Role__c = role,
            CTC__c = 12.0,
            Drive_Date__c = Date.today().addDays(10),
            Minimum_CGPA__c = minCgpa,
            Maximum_Active_Backlogs__c = maxBacklogs,
            Status__c = 'Planned'
        );
        if (doInsert) {
            Database.insert(pd, true, AccessLevel.SYSTEM_MODE);
        }
        return pd;
    }

    public static Drive_Application__c createDriveApplication(Id driveId, Id studentId, String status, Boolean doInsert) {
        Drive_Application__c da = new Drive_Application__c(
            Placement_Drive__c = driveId,
            Student__c = studentId,
            Status__c = status
        );
        if (doInsert) {
            Database.insert(da, true, AccessLevel.SYSTEM_MODE);
        }
        return da;
    }
}
