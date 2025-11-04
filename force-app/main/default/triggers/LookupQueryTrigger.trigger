trigger LookupQueryTrigger on SBQQ__LookupQuery__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}