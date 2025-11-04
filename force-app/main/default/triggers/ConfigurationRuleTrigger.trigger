trigger ConfigurationRuleTrigger on SBQQ__ConfigurationRule__c (before insert,after insert) {
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}