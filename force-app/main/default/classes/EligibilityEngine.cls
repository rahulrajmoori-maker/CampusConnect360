public with sharing class EligibilityEngine {
    @TestVisible
    private static List<Eligibility_Rule_Config__mdt> testConfigs;

    private static Map<String, IEligibilityRule> buildRuleRegistry() {
        return new Map<String, IEligibilityRule>{
            'MinimumQualifying' => new MinimumQualifyingRule(),
            'EntranceScore' => new EntranceScoreRule(),
            'AgeLimit' => new AgeLimitRule(),
            'InternationalDocument' => new InternationalDocumentRule(),
            'MinimumCgpa' => new MinimumCgpaRule(),
            'Backlog' => new BacklogRule(),
            'ProgrammeAllowed' => new ProgrammeAllowedRule()
        };
    }

    public static List<Eligibility_Rule_Config__mdt> loadActiveConfigs() {
        if (testConfigs != null) {
            List<Eligibility_Rule_Config__mdt> active = new List<Eligibility_Rule_Config__mdt>();
            for (Eligibility_Rule_Config__mdt c : testConfigs) {
                if (c.Active__c == true) {
                    active.add(c);
                }
            }
            return active;
        }
        return [
            SELECT Rule_Identifier__c, Active__c, Rule_Type__c, Record_Type_Name__c, Quota__c, Threshold_Value__c, Error_Message__c
            FROM Eligibility_Rule_Config__mdt
            WHERE Active__c = true
            ORDER BY Rule_Identifier__c ASC
        ];
    }

    public static Map<Id, EligibilityResult> evaluateContexts(List<EligibilityContext> contexts) {
        Map<Id, EligibilityResult> results = new Map<Id, EligibilityResult>();
        if (contexts == null || contexts.isEmpty()) {
            return results;
        }
        List<Eligibility_Rule_Config__mdt> configs = loadActiveConfigs();
        Map<String, IEligibilityRule> registry = buildRuleRegistry();

        for (EligibilityContext ctx : contexts) {
            Id key = (ctx.application != null) ? ctx.application.Id : null;
            EligibilityResult res = new EligibilityResult(key);
            for (Eligibility_Rule_Config__mdt cfg : configs) {
                if (String.isNotBlank(cfg.Record_Type_Name__c) && cfg.Record_Type_Name__c != ctx.recordTypeDeveloperName) {
                    continue;
                }
                if (String.isNotBlank(cfg.Quota__c) && (ctx.application == null || cfg.Quota__c != ctx.application.Quota__c)) {
                    continue;
                }
                IEligibilityRule rule = registry.get(cfg.Rule_Type__c);
                if (rule != null) {
                    rule.evaluate(ctx, cfg, res);
                }
            }
            if (key != null) {
                results.put(key, res);
            }
        }
        return results;
    }

    public static Map<Id, EligibilityResult> evaluateApplications(Set<Id> applicationIds) {
        if (applicationIds == null || applicationIds.isEmpty()) {
            return new Map<Id, EligibilityResult>();
        }
        Map<Id, RecordTypeInfo> rtById = Schema.SObjectType.Application__c.getRecordTypeInfosById();
        List<Application__c> apps = [
            SELECT Id, RecordTypeId, Applicant__c, Programme__c, Quota__c,
                   Qualifying_Exam_Percentage__c, Entrance_Score__c, Passport_Number__c,
                   Applicant__r.Date_of_Birth__c, Applicant__r.CGPA__c, Applicant__r.Active_Backlogs__c,
                   Programme__r.Minimum_Qualifying_Percentage__c, Programme__r.Is_Active__c
            FROM Application__c
            WHERE Id IN :applicationIds
            WITH SYSTEM_MODE
        ];
        List<EligibilityContext> contexts = new List<EligibilityContext>();
        for (Application__c app : apps) {
            String rtName = (app.RecordTypeId != null && rtById.containsKey(app.RecordTypeId))
                ? rtById.get(app.RecordTypeId).getDeveloperName()
                : null;
            contexts.add(new EligibilityContext(app, app.Applicant__r, app.Programme__r, rtName));
        }
        return evaluateContexts(contexts);
    }
}
