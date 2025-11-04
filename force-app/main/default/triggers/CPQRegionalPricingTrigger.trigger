trigger CPQRegionalPricingTrigger on CPQ_Regional_Pricing__c (after insert) {
     UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}