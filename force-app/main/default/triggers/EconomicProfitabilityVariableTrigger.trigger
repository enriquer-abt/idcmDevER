trigger EconomicProfitabilityVariableTrigger on Economic_Profitability_Variable__c (after insert) {
      UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}