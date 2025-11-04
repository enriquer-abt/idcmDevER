trigger PriceConditionTrigger on SBQQ__PriceCondition__c (before insert,after insert) {
    if(trigger.isAfter){
    	UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
        }
}