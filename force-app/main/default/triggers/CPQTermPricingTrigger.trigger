trigger CPQTermPricingTrigger on CPQ_Term_Pricing__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}