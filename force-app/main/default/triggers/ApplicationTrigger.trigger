trigger ApplicationTrigger on Application__c (before insert, before update, after insert, after update) {
    ApplicationTriggerHandler.run(
        Trigger.operationType,
        Trigger.new,
        Trigger.oldMap
    );
}
