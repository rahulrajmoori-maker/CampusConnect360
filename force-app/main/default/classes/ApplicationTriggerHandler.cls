public with sharing class ApplicationTriggerHandler {
    @TestVisible
    private static Set<Id> processedAfterIds = new Set<Id>();

    @TestVisible
    private static Boolean bypassTrigger = false;

    public static void run(
        System.TriggerOperation op,
        List<Application__c> newList,
        Map<Id, Application__c> oldMap
    ) {
        if (bypassTrigger || newList == null || newList.isEmpty()) {
            return;
        }
        if (op == System.TriggerOperation.BEFORE_INSERT || op == System.TriggerOperation.BEFORE_UPDATE) {
            evaluateEligibility(newList);
        } else if (op == System.TriggerOperation.AFTER_INSERT || op == System.TriggerOperation.AFTER_UPDATE) {
            handleAfterSave(newList, oldMap);
        }
    }

    private static void evaluateEligibility(List<Application__c> newList) {
        Set<Id> applicantIds = new Set<Id>();
        Set<Id> programmeIds = new Set<Id>();
        for (Application__c app : newList) {
            if (app.Applicant__c != null) {
                applicantIds.add(app.Applicant__c);
            }
            if (app.Programme__c != null) {
                programmeIds.add(app.Programme__c);
            }
        }
        Map<Id, Contact> contactsById = applicantIds.isEmpty()
            ? new Map<Id, Contact>()
            : new Map<Id, Contact>([
                SELECT Id, Date_of_Birth__c, CGPA__c, Active_Backlogs__c
                FROM Contact
                WHERE Id IN :applicantIds
                WITH SYSTEM_MODE
            ]);
        Map<Id, Programme__c> programmesById = programmeIds.isEmpty()
            ? new Map<Id, Programme__c>()
            : new Map<Id, Programme__c>([
                SELECT Id, Minimum_Qualifying_Percentage__c, Is_Active__c
                FROM Programme__c
                WHERE Id IN :programmeIds
                WITH SYSTEM_MODE
            ]);
        Map<Id, RecordTypeInfo> rtById = Schema.SObjectType.Application__c.getRecordTypeInfosById();

        List<Eligibility_Rule_Config__mdt> configs = EligibilityEngine.loadActiveConfigs();
        for (Application__c app : newList) {
            String rtName = (app.RecordTypeId != null && rtById.containsKey(app.RecordTypeId))
                ? rtById.get(app.RecordTypeId).getDeveloperName()
                : null;
            EligibilityContext ctx = new EligibilityContext(
                app,
                contactsById.get(app.Applicant__c),
                programmesById.get(app.Programme__c),
                rtName
            );
            EligibilityResult res = new EligibilityResult(app.Id);
            for (Eligibility_Rule_Config__mdt cfg : configs) {
                if (String.isNotBlank(cfg.Record_Type_Name__c) && cfg.Record_Type_Name__c != rtName) {
                    continue;
                }
                if (String.isNotBlank(cfg.Quota__c) && cfg.Quota__c != app.Quota__c) {
                    continue;
                }
                evaluateSingleRule(cfg, ctx, res);
            }
            app.Eligibility_Result__c = res.toSummaryString();
        }
    }

    private static void evaluateSingleRule(Eligibility_Rule_Config__mdt cfg, EligibilityContext ctx, EligibilityResult res) {
        if (cfg.Rule_Type__c == 'MinimumQualifying') {
            new MinimumQualifyingRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'EntranceScore') {
            new EntranceScoreRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'AgeLimit') {
            new AgeLimitRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'InternationalDocument') {
            new InternationalDocumentRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'MinimumCgpa') {
            new MinimumCgpaRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'Backlog') {
            new BacklogRule().evaluate(ctx, cfg, res);
        } else if (cfg.Rule_Type__c == 'ProgrammeAllowed') {
            new ProgrammeAllowedRule().evaluate(ctx, cfg, res);
        }
    }

    private static void handleAfterSave(List<Application__c> newList, Map<Id, Application__c> oldMap) {
        List<Application__c> toShare = new List<Application__c>();
        Map<Id, Id> oldProgrammeByAppId = new Map<Id, Id>();
        for (Application__c app : newList) {
            if (processedAfterIds.contains(app.Id)) {
                continue;
            }
            Application__c oldApp = (oldMap != null) ? oldMap.get(app.Id) : null;
            if (oldApp == null || app.Programme__c != oldApp.Programme__c) {
                processedAfterIds.add(app.Id);
                toShare.add(app);
                if (oldApp != null) {
                    oldProgrammeByAppId.put(app.Id, oldApp.Programme__c);
                }
            }
        }
        if (!toShare.isEmpty()) {
            ApplicationSharingService.syncCampusShares(toShare, oldProgrammeByAppId);
        }
    }
}
