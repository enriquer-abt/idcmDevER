trigger DistributorPricingTrigger on Distributor_Pricing__c (after insert) {
    UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}