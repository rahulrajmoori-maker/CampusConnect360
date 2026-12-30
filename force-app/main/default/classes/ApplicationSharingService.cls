public with sharing class ApplicationSharingService {
    @TestVisible
    private static Map<String, Id> stateToRecipientOverride;

    @TestVisible
    private static Integer lastSharesInserted = 0;

    @TestVisible
    private static Integer lastSharesDeleted = 0;

    public static void syncCampusShares(List<Application__c> applications, Map<Id, Id> oldProgrammeByAppId) {
        lastSharesInserted = 0;
        lastSharesDeleted = 0;
        if (applications == null || applications.isEmpty()) {
            return;
        }
        Set<Id> progIds = new Set<Id>();
        Set<Id> appIds = new Set<Id>();
        for (Application__c app : applications) {
            appIds.add(app.Id);
            if (app.Programme__c != null) {
                progIds.add(app.Programme__c);
            }
        }
        if (progIds.isEmpty()) {
            return;
        }
        Map<Id, Programme__c> progById = new Map<Id, Programme__c>([
            SELECT Id, Campus__c, Campus__r.State__c
            FROM Programme__c
            WHERE Id IN :progIds
            WITH SYSTEM_MODE
        ]);

        Map<String, Id> recipientByState = resolveRecipientsByState();
        if (recipientByState.isEmpty()) {
            // Operational blocker: campus queues exist with 0 authorized members yet.
            return;
        }

        List<Application__Share> existingManual = [
            SELECT Id, ParentId, UserOrGroupId, RowCause
            FROM Application__Share
            WHERE ParentId IN :appIds
              AND RowCause = :Schema.Application__Share.RowCause.Manual
        ];
        Map<String, Application__Share> existingByKey = new Map<String, Application__Share>();
        for (Application__Share sh : existingManual) {
            existingByKey.put(sh.ParentId + '|' + sh.UserOrGroupId, sh);
        }

        List<Application__Share> toInsert = new List<Application__Share>();
        Set<String> validKeys = new Set<String>();
        for (Application__c app : applications) {
            Programme__c prog = progById.get(app.Programme__c);
            String state = (prog != null && prog.Campus__r != null) ? prog.Campus__r.State__c : null;
            Id recipientId = (state != null) ? recipientByState.get(state) : null;
            if (recipientId == null) {
                continue;
            }
            String key = app.Id + '|' + recipientId;
            validKeys.add(key);
            if (!existingByKey.containsKey(key)) {
                toInsert.add(new Application__Share(
                    ParentId = app.Id,
                    UserOrGroupId = recipientId,
                    AccessLevel = 'Edit',
                    RowCause = Schema.Application__Share.RowCause.Manual
                ));
            }
        }

        List<Application__Share> toDelete = new List<Application__Share>();
        Set<Id> allowedManagedRecipients = new Set<Id>(recipientByState.values());
        for (Application__Share sh : existingManual) {
            if (allowedManagedRecipients.contains(sh.UserOrGroupId) && oldProgrammeByAppId.containsKey(sh.ParentId)) {
                String key = sh.ParentId + '|' + sh.UserOrGroupId;
                if (!validKeys.contains(key)) {
                    toDelete.add(sh);
                }
            }
        }

        if (!toDelete.isEmpty()) {
            Database.delete(toDelete, false, AccessLevel.SYSTEM_MODE);
            lastSharesDeleted = toDelete.size();
        }
        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, false, AccessLevel.SYSTEM_MODE);
            lastSharesInserted = toInsert.size();
        }
    }

    private static Map<String, Id> resolveRecipientsByState() {
        if (stateToRecipientOverride != null) {
            return stateToRecipientOverride;
        }
        Map<String, String> stateToQueueDevName = new Map<String, String>{
            'Tamil Nadu' => 'Tamil_Nadu_Admissions',
            'Kerala' => 'Kerala_Admissions',
            'Gujarat' => 'Gujarat_Admissions'
        };
        Map<String, Id> queueIdByDevName = new Map<String, Id>();
        for (Group g : [
            SELECT Id, DeveloperName
            FROM Group
            WHERE Type = 'Queue' AND DeveloperName IN :stateToQueueDevName.values()
        ]) {
            queueIdByDevName.put(g.DeveloperName, g.Id);
        }
        Map<String, Id> resolved = new Map<String, Id>();
        for (String state : stateToQueueDevName.keySet()) {
            Id qId = queueIdByDevName.get(stateToQueueDevName.get(state));
            if (qId != null) {
                resolved.put(state, qId);
            }
        }
        return resolved;
    }
}
