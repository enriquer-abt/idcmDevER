trigger CustomActionTrigger  on SBQQ__CustomAction__c (before insert,after insert) {
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}