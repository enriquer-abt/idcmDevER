trigger CustomScriptTrigger on SBQQ__CustomScript__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}