public with sharing class MeritListJob implements Queueable {
    private final Set<Id> applicationIds;
    private final String correlationId;

    @TestVisible
    private static List<Database.SaveResult> lastEventPublishResults;

    public MeritListJob(Set<Id> applicationIds) {
        this(applicationIds, 'ML-' + String.valueOf(Datetime.now().getTime()));
    }

    public MeritListJob(Set<Id> applicationIds, String correlationId) {
        this.applicationIds = (applicationIds != null) ? new Set<Id>(applicationIds) : new Set<Id>();
        this.correlationId = String.isNotBlank(correlationId) ? correlationId : 'ML-' + String.valueOf(Datetime.now().getTime());
    }

    public void execute(QueueableContext context) {
        if (applicationIds.isEmpty()) {
            return;
        }
        List<Application__c> apps = [
            SELECT Id, Merit_Score__c, Merit_Rank__c, CreatedDate, Programme__c,
                   Programme__r.Programme_Code__c, Programme__r.Campus__r.Campus_Code__c
            FROM Application__c
            WHERE Id IN :applicationIds
            WITH SYSTEM_MODE
            ORDER BY Merit_Score__c DESC NULLS LAST, CreatedDate ASC, Id ASC
        ];
        if (apps.isEmpty()) {
            return;
        }
        Map<Id, EligibilityResult> eligibilityById = EligibilityEngine.evaluateApplications(applicationIds);

        List<Application__c> toUpdate = new List<Application__c>();
        Map<String, Integer> eligibleCountByProgKey = new Map<String, Integer>();
        Map<String, String> campusCodeByProgKey = new Map<String, String>();
        Map<String, String> progCodeByProgKey = new Map<String, String>();

        Integer rank = 1;
        for (Application__c app : apps) {
            EligibilityResult res = eligibilityById.get(app.Id);
            if (res != null && res.isEligible) {
                if (app.Merit_Rank__c != rank) {
                    toUpdate.add(new Application__c(Id = app.Id, Merit_Rank__c = rank));
                }
                rank++;
                String pCode = (app.Programme__r != null) ? app.Programme__r.Programme_Code__c : 'UNKNOWN';
                String cCode = (app.Programme__r != null && app.Programme__r.Campus__r != null)
                    ? app.Programme__r.Campus__r.Campus_Code__c
                    : 'UNKNOWN';
                String key = cCode + '|' + pCode;
                eligibleCountByProgKey.put(key, (eligibleCountByProgKey.containsKey(key) ? eligibleCountByProgKey.get(key) : 0) + 1);
                campusCodeByProgKey.put(key, cCode);
                progCodeByProgKey.put(key, pCode);
            }
        }

        if (!toUpdate.isEmpty()) {
            Database.update(toUpdate, false, AccessLevel.SYSTEM_MODE);
        }

        List<Merit_List_Published__e> events = new List<Merit_List_Published__e>();
        for (String key : eligibleCountByProgKey.keySet()) {
            events.add(new Merit_List_Published__e(
                Campus_Code__c = campusCodeByProgKey.get(key),
                Programme_Code__c = progCodeByProgKey.get(key),
                Publication_Status__c = 'PUBLISHED',
                Published_At__c = Datetime.now(),
                Correlation_Id__c = correlationId,
                Eligible_Count__c = eligibleCountByProgKey.get(key)
            ));
        }
        if (!events.isEmpty()) {
            lastEventPublishResults = EventBus.publish(events);
        }
    }
}
