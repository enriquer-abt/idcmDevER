trigger PriceRuleTrigger on SBQQ__PriceRule__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}