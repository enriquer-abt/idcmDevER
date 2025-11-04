trigger ErrorConditionTrigger on SBQQ__ErrorCondition__c (before insert,after insert) {
    if(trigger.isAfter){
    UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
    }
}