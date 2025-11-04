trigger UtilizationPricingTrigger on CPQ_Utilization_Pricing__c (after insert) {
     UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}