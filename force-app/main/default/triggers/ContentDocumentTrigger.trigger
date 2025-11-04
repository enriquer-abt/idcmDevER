trigger ContentDocumentTrigger on ContentDocument (before delete) {
    
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c){
        
        ContentDocumentTriggerhandler contentDocumentHandler = new ContentDocumentTriggerhandler();
        contentDocumentHandler.updateOrderTrialReceipt(trigger.old);
    }
}