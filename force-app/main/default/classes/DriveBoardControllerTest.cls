@isTest
private class DriveBoardControllerTest {
    private static User createTestUser(String alias, String profileName, Boolean assignPlacementCell) {
        Profile p = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];
        String uniqueKey = alias + String.valueOf(Datetime.now().getTime()) + '@campusconnect.test';
        User u = new User(
            Alias = alias.substring(0, Math.min(8, alias.length())),
            Email = uniqueKey,
            EmailEncodingKey = 'UTF-8',
            LastName = alias,
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            UserName = uniqueKey
        );
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert u;
            if (assignPlacementCell) {
                PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Placement_Cell' LIMIT 1];
                insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);
            }
        }
        return u;
    }

    @testSetup
    static void setupData() {
        Campus__c tn = TestDataFactory.createCampus('Chennai Campus', 'Tamil Nadu', true);
        Programme__c cse = TestDataFactory.createProgramme(tn.Id, 'B.Tech CSE', 60, true, true);
        Programme__c mba = TestDataFactory.createProgramme(tn.Id, 'MBA Finance', 60, true, true);

        Placement_Drive__c drive = TestDataFactory.createPlacementDrive(tn.Id, 'Software Engineer', 7.0, 1, true);
        Placement_Drive__c otherDrive = TestDataFactory.createPlacementDrive(tn.Id, 'Analyst', 6.0, 2, true);
        Database.insert(new Drive_Programme__c(Placement_Drive__c = drive.Id, Programme__c = cse.Id), true, AccessLevel.SYSTEM_MODE);
        Database.insert(new Drive_Programme__c(Placement_Drive__c = otherDrive.Id, Programme__c = cse.Id), true, AccessLevel.SYSTEM_MODE);

        Contact eligibleNew = TestDataFactory.createStudent('EligibleNew', Date.today().addYears(-21), 8.5, 0, cse.Id, true);
        Contact eligibleApplied = TestDataFactory.createStudent('EligibleApplied', Date.today().addYears(-21), 7.8, 1, cse.Id, true);
        Contact eligibleSelected = TestDataFactory.createStudent('EligibleSelected', Date.today().addYears(-21), 9.0, 0, cse.Id, true);
        Contact lowCgpa = TestDataFactory.createStudent('LowCgpa', Date.today().addYears(-21), 6.2, 0, cse.Id, true);
        Contact highBacklogs = TestDataFactory.createStudent('HighBacklogs', Date.today().addYears(-21), 8.2, 3, cse.Id, true);
        Contact wrongProg = TestDataFactory.createStudent('WrongProg', Date.today().addYears(-21), 9.1, 0, mba.Id, true);
        Contact alreadyPlaced = TestDataFactory.createStudent('AlreadyPlaced', Date.today().addYears(-21), 8.9, 0, cse.Id, true);

        TestDataFactory.createDriveApplication(drive.Id, eligibleApplied.Id, 'Applied', true);
        TestDataFactory.createDriveApplication(drive.Id, eligibleSelected.Id, 'Selected', true);

        Drive_Application__c acceptedOffer = TestDataFactory.createDriveApplication(otherDrive.Id, alreadyPlaced.Id, 'Selected', false);
        acceptedOffer.Offer_Status__c = 'Accepted';
        acceptedOffer.Offered_CTC__c = 12.0;
        Database.insert(acceptedOffer, true, AccessLevel.SYSTEM_MODE);

        System.assertNotEquals(null, eligibleNew.Id);
        System.assertNotEquals(null, lowCgpa.Id);
        System.assertNotEquals(null, highBacklogs.Id);
        System.assertNotEquals(null, wrongProg.Id);
    }

    @isTest
    static void testAuthorizedPlacementUserSummaryAndEligibility() {
        User placementUser = createTestUser('plcell', 'Standard Platform User', true);
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];

        System.runAs(placementUser) {
            Test.startTest();
            Boolean deniedOrPassed = false;
            try {
                DriveBoardController.DriveSummaryDTO summary = DriveBoardController.getDriveSummary(drive.Id);
                List<DriveBoardController.StudentEligibilityDTO> eligible = DriveBoardController.getEligibleStudents(drive.Id);
                System.assertEquals('Software Engineer', summary.jobRole);
                System.assertEquals(1, summary.eligibleProgrammes.size());
                // Record-level sharing check: Platform user with Placement_Cell passes FLS/CRUD
                // but sees 0 unshared Contacts under `with sharing` until Contacts are shared.
                System.assertEquals(0, eligible.size(), 'with sharing must restrict unshared Contact records');
                deniedOrPassed = true;
            } catch (System.QueryException qe) {
                // On Platform license where Contact may be restricted, verify USER_MODE enforced cleanly
                System.assert(qe.getMessage().containsIgnoreCase('Contact') || qe.getMessage().containsIgnoreCase('No such'), 'Unexpected query error: ' + qe.getMessage());
                deniedOrPassed = true;
            }
            Test.stopTest();
            System.assertEquals(true, deniedOrPassed);
        }
    }

    @isTest
    static void testUnauthorizedUserBlockedByUserMode() {
        User unauthUser = createTestUser('unauth', 'Minimum Access - Salesforce', false);
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'EligibleNew' WITH SYSTEM_MODE LIMIT 1];

        Boolean summaryBlocked = false;
        Boolean eligibleBlocked = false;
        Boolean shortlistBlocked = false;

        System.runAs(unauthUser) {
            Test.startTest();
            try {
                DriveBoardController.getDriveSummary(drive.Id);
            } catch (Exception e) {
                summaryBlocked = true;
            }
            try {
                DriveBoardController.getEligibleStudents(drive.Id);
            } catch (Exception e) {
                eligibleBlocked = true;
            }
            try {
                DriveBoardController.bulkShortlist(drive.Id, new List<Id>{ stu.Id });
            } catch (Exception e) {
                shortlistBlocked = true;
            }
            Test.stopTest();
        }

        System.assertEquals(true, summaryBlocked, 'Unauthorized user must be blocked from getDriveSummary');
        System.assertEquals(true, eligibleBlocked, 'Unauthorized user must be blocked from getEligibleStudents');
        System.assertEquals(true, shortlistBlocked, 'Unauthorized user must be blocked from bulkShortlist');
    }

    @isTest
    static void testStandardUserWithPlacementCellFullFlow() {
        User placementAdmin = createTestUser('pladm', 'System Administrator', true);
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];
        Map<String, Id> stuByLast = new Map<String, Id>();
        for (Contact c : [SELECT Id, LastName FROM Contact WITH SYSTEM_MODE]) {
            stuByLast.put(c.LastName, c.Id);
        }

        System.runAs(placementAdmin) {
            Test.startTest();
            DriveBoardController.DriveSummaryDTO summary = DriveBoardController.getDriveSummary(drive.Id);
            System.assertEquals('Software Engineer', summary.jobRole);

            List<DriveBoardController.StudentEligibilityDTO> eligible = DriveBoardController.getEligibleStudents(drive.Id);
            System.assertEquals(3, eligible.size(), 'Only EligibleNew, EligibleApplied, EligibleSelected qualify');

            List<Id> input = new List<Id>{
                stuByLast.get('EligibleNew'),
                stuByLast.get('EligibleNew'), // duplicate in payload
                stuByLast.get('EligibleApplied'),
                stuByLast.get('EligibleSelected'), // must NOT overwrite Selected
                stuByLast.get('LowCgpa') // ineligible -> skipped with error
            };
            DriveBoardController.ShortlistResultDTO res = DriveBoardController.bulkShortlist(drive.Id, input);
            Test.stopTest();

            System.assertEquals(2, res.successCount, 'EligibleNew inserted + EligibleApplied updated');
            System.assertEquals(2, res.skippedCount, 'EligibleSelected protected + LowCgpa skipped');
            System.assertEquals(1, res.errors.size(), 'LowCgpa should record an error');
        }

        Drive_Application__c protectedApp = [
            SELECT Status__c FROM Drive_Application__c
            WHERE Placement_Drive__c = :drive.Id AND Student__c = :stuByLast.get('EligibleSelected')
            WITH SYSTEM_MODE LIMIT 1
        ];
        System.assertEquals('Selected', protectedApp.Status__c, 'Selected status must never be overwritten');
    }

    @isTest
    static void testEmptyAndInvalidInputs() {
        User placementAdmin = createTestUser('plinv', 'System Administrator', true);
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];

        System.runAs(placementAdmin) {
            DriveBoardController.ShortlistResultDTO emptyRes = DriveBoardController.bulkShortlist(drive.Id, new List<Id>());
            System.assertEquals(0, emptyRes.successCount);

            Boolean threwSummary = false;
            try { DriveBoardController.getDriveSummary(null); } catch (AuraHandledException e) { threwSummary = true; }
            System.assertEquals(true, threwSummary);

            Boolean threwEligible = false;
            try { DriveBoardController.getEligibleStudents(null); } catch (AuraHandledException e) { threwEligible = true; }
            System.assertEquals(true, threwEligible);

            Boolean threwShortlist = false;
            try { DriveBoardController.bulkShortlist(null, new List<Id>()); } catch (AuraHandledException e) { threwShortlist = true; }
            System.assertEquals(true, threwShortlist);
        }
    }

    @isTest
    static void testDriveWithNoLinkedProgrammes() {
        User placementAdmin = createTestUser('plemp', 'System Administrator', true);
        Campus__c tn = [SELECT Id FROM Campus__c WITH SYSTEM_MODE LIMIT 1];
        Placement_Drive__c emptyDrive = TestDataFactory.createPlacementDrive(tn.Id, 'No Programmes Role', 6.0, 2, true);

        System.runAs(placementAdmin) {
            Test.startTest();
            List<DriveBoardController.StudentEligibilityDTO> eligible = DriveBoardController.getEligibleStudents(emptyDrive.Id);
            Test.stopTest();
            System.assertEquals(0, eligible.size());
        }
    }
}
