trigger MultiAssayDiscountTrigger on CPQ_Multi_Assay_Discount__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}