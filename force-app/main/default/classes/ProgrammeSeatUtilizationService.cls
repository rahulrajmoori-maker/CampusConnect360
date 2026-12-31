public with sharing class ProgrammeSeatUtilizationService {
    public static Map<Id, Map<String, Integer>> getSeatCountsByProgramme(Set<Id> programmeIds) {
        Map<Id, Map<String, Integer>> result = new Map<Id, Map<String, Integer>>();
        if (programmeIds == null || programmeIds.isEmpty()) {
            return result;
        }
        for (AggregateResult ar : [
            SELECT Programme__c progId, Quota__c quota, COUNT(Id) cnt
            FROM Application__c
            WHERE Programme__c IN :programmeIds
              AND Status__c IN ('Accepted', 'Enrolled')
            WITH SYSTEM_MODE
            GROUP BY Programme__c, Quota__c
        ]) {
            Id pId = (Id) ar.get('progId');
            String quota = String.valueOf(ar.get('quota'));
            Integer cnt = Integer.valueOf(ar.get('cnt'));
            if (!result.containsKey(pId)) {
                result.put(pId, new Map<String, Integer>());
            }
            result.get(pId).put(quota, cnt);
        }
        return result;
    }
}
