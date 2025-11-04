trigger LookupDataTrigger on SBQQ__LookupData__c (after insert) {
     UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}