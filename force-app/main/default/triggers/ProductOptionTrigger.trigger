trigger ProductOptionTrigger on SBQQ__ProductOption__c (before insert,after insert) {
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}