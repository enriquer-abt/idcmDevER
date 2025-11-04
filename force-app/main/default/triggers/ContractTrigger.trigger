trigger ContractTrigger on Contract (after insert, after update) {
    
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Contract_Trigger__c){
        
        ContractTriggerHandler conTriggerHandler = new ContractTriggerHandler();
        
        if(trigger.isAfter && trigger.isInsert){
            conTriggerHandler.afterInsert();
        }
        
        if(trigger.isAfter && trigger.isUpdate){
            conTriggerHandler.afterUpdate();
        }
    }
}