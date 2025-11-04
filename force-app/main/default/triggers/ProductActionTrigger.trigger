trigger ProductActionTrigger on SBQQ__ProductAction__c (before insert,after insert) {
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}