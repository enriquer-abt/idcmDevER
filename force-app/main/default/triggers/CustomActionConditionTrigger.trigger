trigger CustomActionConditionTrigger on SBQQ__CustomActionCondition__c (before insert,after insert) {
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}