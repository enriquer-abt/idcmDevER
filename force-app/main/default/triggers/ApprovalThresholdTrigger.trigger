trigger ApprovalThresholdTrigger on CPQ_Approval_Thresholds__c (after insert) {
    UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}