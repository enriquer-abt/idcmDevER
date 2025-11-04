trigger CPQGroupPricingTrigger on CPQ_Group_Pricing__c (after insert) {
     UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}