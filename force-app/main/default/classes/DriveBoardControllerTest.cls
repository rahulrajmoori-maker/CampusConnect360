@isTest
private class DriveBoardControllerTest {
    @testSetup
    static void setupData() {
        TestDataFactory.grantTestAccess();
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
    static void testGetDriveSummaryAndEligibleStudents() {
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];

        Test.startTest();
        DriveBoardController.DriveSummaryDTO summary = DriveBoardController.getDriveSummary(drive.Id);
        List<DriveBoardController.StudentEligibilityDTO> eligible = DriveBoardController.getEligibleStudents(drive.Id);
        Test.stopTest();

        System.assertEquals('Software Engineer', summary.jobRole);
        System.assertEquals(1, summary.eligibleProgrammes.size());
        System.assertEquals(3, eligible.size(), 'Only EligibleNew, EligibleApplied, and EligibleSelected should qualify');
        Set<String> names = new Set<String>();
        for (DriveBoardController.StudentEligibilityDTO dto : eligible) {
            names.add(dto.studentName);
        }
        System.assert(names.contains('Test EligibleNew'));
        System.assert(names.contains('Test EligibleApplied'));
        System.assert(names.contains('Test EligibleSelected'));
    }

    @isTest
    static void testBulkShortlistDuplicatesAndStatusProtection() {
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];
        Map<String, Id> stuByLast = new Map<String, Id>();
        for (Contact c : [SELECT Id, LastName FROM Contact WITH SYSTEM_MODE]) {
            stuByLast.put(c.LastName, c.Id);
        }

        List<Id> input = new List<Id>{
            stuByLast.get('EligibleNew'),
            stuByLast.get('EligibleNew'), // duplicate in payload
            stuByLast.get('EligibleApplied'),
            stuByLast.get('EligibleSelected'), // must NOT overwrite Selected
            stuByLast.get('LowCgpa') // ineligible -> skipped with error
        };

        Test.startTest();
        DriveBoardController.ShortlistResultDTO res = DriveBoardController.bulkShortlist(drive.Id, input);
        Test.stopTest();

        System.assertEquals(2, res.successCount, 'EligibleNew inserted + EligibleApplied updated');
        System.assertEquals(2, res.skippedCount, 'EligibleSelected protected + LowCgpa skipped');
        System.assertEquals(1, res.errors.size(), 'LowCgpa should record an error');

        Drive_Application__c protectedApp = [
            SELECT Status__c FROM Drive_Application__c
            WHERE Placement_Drive__c = :drive.Id AND Student__c = :stuByLast.get('EligibleSelected')
            WITH SYSTEM_MODE LIMIT 1
        ];
        System.assertEquals('Selected', protectedApp.Status__c, 'Selected status must never be overwritten');
    }

    @isTest
    static void testEmptyAndInvalidInputs() {
        Placement_Drive__c drive = [SELECT Id FROM Placement_Drive__c WHERE Job_Role__c = 'Software Engineer' WITH SYSTEM_MODE LIMIT 1];
        DriveBoardController.ShortlistResultDTO emptyRes = DriveBoardController.bulkShortlist(drive.Id, new List<Id>());
        System.assertEquals(0, emptyRes.successCount);

        Boolean threwSummary = false;
        try {
            DriveBoardController.getDriveSummary(null);
        } catch (AuraHandledException e) {
            threwSummary = true;
        }
        System.assertEquals(true, threwSummary);

        Boolean threwEligible = false;
        try {
            DriveBoardController.getEligibleStudents(null);
        } catch (AuraHandledException e) {
            threwEligible = true;
        }
        System.assertEquals(true, threwEligible);

        Boolean threwShortlist = false;
        try {
            DriveBoardController.bulkShortlist(null, new List<Id>());
        } catch (AuraHandledException e) {
            threwShortlist = true;
        }
        System.assertEquals(true, threwShortlist);
    }

    @isTest
    static void testDriveWithNoLinkedProgrammes() {
        Campus__c tn = [SELECT Id FROM Campus__c WITH SYSTEM_MODE LIMIT 1];
        Placement_Drive__c emptyDrive = TestDataFactory.createPlacementDrive(tn.Id, 'No Programmes Role', 6.0, 2, true);

        Test.startTest();
        List<DriveBoardController.StudentEligibilityDTO> eligible = DriveBoardController.getEligibleStudents(emptyDrive.Id);
        Test.stopTest();

        System.assertEquals(0, eligible.size());
    }
}
