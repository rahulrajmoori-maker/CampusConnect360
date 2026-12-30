@isTest
private class ApplicationFrameworkTest {
    @testSetup
    static void setupData() {
        TestDataFactory.grantTestAccess();
        Campus__c tn = TestDataFactory.createCampus('TN Campus', 'Tamil Nadu', true);
        Campus__c kl = TestDataFactory.createCampus('KL Campus', 'Kerala', true);
        TestDataFactory.createProgramme(tn.Id, 'TN BTech', 60, true, true);
        TestDataFactory.createProgramme(kl.Id, 'KL MBA', 60, true, true);
        TestDataFactory.createStudent('HighScorer', Date.today().addYears(-21), 8.8, 0, null, true);
        TestDataFactory.createStudent('MidScorer', Date.today().addYears(-21), 7.5, 0, null, true);
        TestDataFactory.createStudent('LowScorer', Date.today().addYears(-15), 4.5, 5, null, true);
    }

    @isTest
    static void testTriggerBulkInsertAndUpdateAndRecursion() {
        Programme__c tnProg = [SELECT Id FROM Programme__c WHERE Name = 'TN BTech' LIMIT 1];
        Programme__c klProg = [SELECT Id FROM Programme__c WHERE Name = 'KL MBA' LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'HighScorer' LIMIT 1];

        List<Application__c> apps = new List<Application__c>();
        for (Integer i = 0; i < 10; i++) {
            apps.add(TestDataFactory.createApplication(stu.Id, tnProg.Id, 'Domestic', 'Merit', 80 + i, 85, null, false));
        }

        Test.startTest();
        Database.insert(apps, true, AccessLevel.SYSTEM_MODE);
        // Update programme on first app to exercise share sync cleanup path
        apps[0].Programme__c = klProg.Id;
        Database.update(apps[0], true, AccessLevel.SYSTEM_MODE);
        // Second unrelated update should not re-trigger sharing logic
        apps[0].Merit_Rank__c = 1;
        Database.update(apps[0], true, AccessLevel.SYSTEM_MODE);
        Test.stopTest();

        List<Application__c> saved = [SELECT Id, Eligibility_Result__c FROM Application__c WHERE Id IN :apps WITH SYSTEM_MODE];
        System.assertEquals(10, saved.size());
        for (Application__c a : saved) {
            System.assert(a.Eligibility_Result__c.startsWith('ELIGIBLE'), 'Expected ELIGIBLE result, got: ' + a.Eligibility_Result__c);
        }
    }

    @isTest
    static void testMeritListJobRankingAndPlatformEvent() {
        Programme__c tnProg = [SELECT Id FROM Programme__c WHERE Name = 'TN BTech' LIMIT 1];
        Contact highStu = [SELECT Id FROM Contact WHERE LastName = 'HighScorer' LIMIT 1];
        Contact midStu = [SELECT Id FROM Contact WHERE LastName = 'MidScorer' LIMIT 1];
        Contact lowStu = [SELECT Id FROM Contact WHERE LastName = 'LowScorer' LIMIT 1];

        Application__c a1 = TestDataFactory.createApplication(highStu.Id, tnProg.Id, 'Domestic', 'Merit', 90, 90, null, true);
        Application__c a2 = TestDataFactory.createApplication(midStu.Id, tnProg.Id, 'Domestic', 'Merit', 70, 70, null, true);
        Application__c a3 = TestDataFactory.createApplication(lowStu.Id, tnProg.Id, 'Domestic', 'Merit', 30, 40, null, true);

        Test.startTest();
        System.enqueueJob(new MeritListJob(new Set<Id>{ a1.Id, a2.Id, a3.Id }, 'CORR-TEST-01'));
        Test.stopTest();

        Map<Id, Application__c> afterJob = new Map<Id, Application__c>([
            SELECT Id, Merit_Rank__c FROM Application__c WHERE Id IN :new Set<Id>{ a1.Id, a2.Id, a3.Id } WITH SYSTEM_MODE
        ]);
        System.assertEquals(1, afterJob.get(a1.Id).Merit_Rank__c, 'Highest scorer should rank 1');
        System.assertEquals(2, afterJob.get(a2.Id).Merit_Rank__c, 'Second scorer should rank 2');
        System.assertEquals(null, afterJob.get(a3.Id).Merit_Rank__c, 'Ineligible applicant must not be ranked');
        System.assertNotEquals(null, MeritListJob.lastEventPublishResults);
        System.assertEquals(true, MeritListJob.lastEventPublishResults[0].isSuccess());
    }

    @isTest
    static void testMeritListJobEmptyScope() {
        Test.startTest();
        System.enqueueJob(new MeritListJob(new Set<Id>()));
        Test.stopTest();
        System.assert(true, 'Empty queueable scope should return cleanly');
    }

    @isTest
    static void testSharingServiceWithEmptyMappingAndSeatUtilization() {
        Programme__c tnProg = [SELECT Id FROM Programme__c WHERE Name = 'TN BTech' LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'HighScorer' LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, tnProg.Id, 'Domestic', 'Merit', 85, 85, null, true);
        app.Status__c = 'Accepted';
        Database.update(app, true, AccessLevel.SYSTEM_MODE);

        Test.startTest();
        ApplicationSharingService.stateToRecipientOverride = new Map<String, Id>();
        ApplicationSharingService.syncCampusShares(new List<Application__c>{ app }, new Map<Id, Id>());
        System.assertEquals(0, ApplicationSharingService.lastSharesInserted);
        ApplicationSharingService.stateToRecipientOverride = null;

        Map<Id, Map<String, Integer>> counts = ProgrammeSeatUtilizationService.getSeatCountsByProgramme(new Set<Id>{ tnProg.Id });
        Test.stopTest();

        System.assertEquals(1, counts.get(tnProg.Id).get('Merit'), 'Accepted Merit application should be counted');
    }

    @isTest
    static void testFactoryHelpersForRemainingObjects() {
        Campus__c tn = [SELECT Id FROM Campus__c WHERE State__c = 'Tamil Nadu' WITH SYSTEM_MODE LIMIT 1];
        Programme__c tnProg = [SELECT Id FROM Programme__c WHERE Name = 'TN BTech' LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'HighScorer' LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, tnProg.Id, 'Domestic', 'Merit', 80, 80, null, true);
        Document_Type__c dt = TestDataFactory.createDocumentType('Class 10 Marksheet', 'Both', true);
        Application_Document__c ad = TestDataFactory.createApplicationDocument(app.Id, dt.Id, 'Pending', true);
        Interview__c iv = TestDataFactory.createInterview(app.Id, 8, 9, 8, true);
        Scholarship__c sch = TestDataFactory.createScholarship(app.Id, 'Merit', 25, 'Proposed', 'High merit score', true);
        Placement_Drive__c pd = TestDataFactory.createPlacementDrive(tn.Id, 'Software Engineer', 7.0, 0, true);
        Drive_Application__c da = TestDataFactory.createDriveApplication(pd.Id, stu.Id, 'Applied', true);
        System.assertNotEquals(null, ad.Id);
        System.assertNotEquals(null, iv.Id);
        System.assertNotEquals(null, sch.Id);
        System.assertNotEquals(null, da.Id);
    }
}
