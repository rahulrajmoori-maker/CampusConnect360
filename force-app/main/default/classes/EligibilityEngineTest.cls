@isTest
private class EligibilityEngineTest {
    @testSetup
    static void setupData() {
        TestDataFactory.grantTestAccess();
        Campus__c tn = TestDataFactory.createCampus('Chennai Campus', 'Tamil Nadu', true);
        Programme__c activeProg = TestDataFactory.createProgramme(tn.Id, 'B.Tech CSE', 60, true, true);
        TestDataFactory.createProgramme(tn.Id, 'MBA Legacy', 60, false, true);
        TestDataFactory.createStudent('EligibleStudent', Date.today().addYears(-20), 8.2, 0, activeProg.Id, true);
        TestDataFactory.createStudent('YoungStudent', Date.today().addYears(-15), 5.0, 4, activeProg.Id, true);
    }

    @isTest
    static void testAllRulesPassDomestic() {
        Programme__c prog = [SELECT Id FROM Programme__c WHERE Is_Active__c = true WITH SYSTEM_MODE LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'EligibleStudent' WITH SYSTEM_MODE LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, prog.Id, 'Domestic', 'Merit', 85, 82, null, true);

        Test.startTest();
        Map<Id, EligibilityResult> res = EligibilityEngine.evaluateApplications(new Set<Id>{ app.Id });
        Test.stopTest();

        System.assertEquals(true, res.containsKey(app.Id), 'Result map should contain application ID');
        System.assertEquals(true, res.get(app.Id).isEligible, 'Domestic eligible application should pass: ' + res.get(app.Id).toSummaryString());
    }

    @isTest
    static void testMultipleRulesFail() {
        Programme__c inactiveProg = [SELECT Id FROM Programme__c WHERE Is_Active__c = false WITH SYSTEM_MODE LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'YoungStudent' WITH SYSTEM_MODE LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, inactiveProg.Id, 'Domestic', 'Merit', 30, 40, null, true);

        Test.startTest();
        Map<Id, EligibilityResult> res = EligibilityEngine.evaluateApplications(new Set<Id>{ app.Id });
        Test.stopTest();

        EligibilityResult er = res.get(app.Id);
        System.assertEquals(false, er.isEligible, 'Application failing multiple rules should be ineligible');
        System.assert(er.failureReasons.size() >= 4, 'Expected multiple failure reasons, got: ' + er.failureReasons);
    }

    @isTest
    static void testInternationalPassAndInactiveConfigIgnored() {
        Programme__c prog = [SELECT Id FROM Programme__c WHERE Is_Active__c = true WITH SYSTEM_MODE LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'EligibleStudent' WITH SYSTEM_MODE LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, prog.Id, 'International', 'International', 75, 78, 'P1234567', true);

        EligibilityEngine.testConfigs = new List<Eligibility_Rule_Config__mdt>{
            new Eligibility_Rule_Config__mdt(
                Rule_Identifier__c = 'INACTIVE_ENTRANCE',
                Active__c = false,
                Rule_Type__c = 'EntranceScore',
                Threshold_Value__c = 99
            ),
            new Eligibility_Rule_Config__mdt(
                Rule_Identifier__c = 'INTL_PASSPORT',
                Active__c = true,
                Rule_Type__c = 'InternationalDocument',
                Record_Type_Name__c = 'International'
            )
        };

        Test.startTest();
        Map<Id, EligibilityResult> res = EligibilityEngine.evaluateApplications(new Set<Id>{ app.Id });
        Test.stopTest();

        System.assertEquals(true, res.get(app.Id).isEligible, 'Inactive rule must be skipped and valid passport must pass');
        EligibilityEngine.testConfigs = null;
    }

    @isTest
    static void testInvocableBulkAndMissingId() {
        Programme__c prog = [SELECT Id FROM Programme__c WHERE Is_Active__c = true WITH SYSTEM_MODE LIMIT 1];
        Contact stu = [SELECT Id FROM Contact WHERE LastName = 'EligibleStudent' WITH SYSTEM_MODE LIMIT 1];
        Application__c app = TestDataFactory.createApplication(stu.Id, prog.Id, 'Domestic', 'Merit', 80, 75, null, true);

        EligibilityInvocable.Request r1 = new EligibilityInvocable.Request();
        r1.applicationId = app.Id;
        EligibilityInvocable.Request r2 = new EligibilityInvocable.Request();
        r2.applicationId = null;

        Test.startTest();
        List<EligibilityInvocable.Response> responses = EligibilityInvocable.evaluate(new List<EligibilityInvocable.Request>{ r1, r2 });
        Test.stopTest();

        System.assertEquals(2, responses.size());
        System.assertEquals(true, responses[0].isEligible);
        System.assertEquals(false, responses[1].isEligible);
    }

    @isTest
    static void testMissingDataRulesDirect() {
        EligibilityContext emptyCtx = new EligibilityContext(new Application__c(), new Contact(), null, 'International');
        EligibilityResult res = new EligibilityResult(null);
        new MinimumQualifyingRule().evaluate(emptyCtx, null, res);
        new EntranceScoreRule().evaluate(emptyCtx, null, res);
        new AgeLimitRule().evaluate(emptyCtx, null, res);
        new InternationalDocumentRule().evaluate(emptyCtx, null, res);
        new MinimumCgpaRule().evaluate(emptyCtx, null, res);
        new BacklogRule().evaluate(emptyCtx, null, res);
        new ProgrammeAllowedRule().evaluate(emptyCtx, null, res);
        new ThresholdRule().evaluate(emptyCtx, null, res);
        System.assertEquals(false, res.isEligible);
        System.assertEquals(5, res.failureReasons.size(), 'Missing qualifying, entrance, age, passport, and programme should fail');
    }
}
