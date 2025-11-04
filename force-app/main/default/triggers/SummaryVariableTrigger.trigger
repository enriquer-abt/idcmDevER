trigger SummaryVariableTrigger on SBQQ__SummaryVariable__c (after insert) {
    UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}