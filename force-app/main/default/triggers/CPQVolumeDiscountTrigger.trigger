trigger CPQVolumeDiscountTrigger on CPQ_Volume_Discount__c (after insert) {
    UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new); 
}