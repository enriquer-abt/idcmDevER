trigger OpportunityTrigger on Opportunity (before Insert,before update, after Insert, after update, after delete) {
    
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Opportunity_Trigger__c){
        
        OpportunityTriggerHandler oppTriggerObj = new OpportunityTriggerHandler();
        oppTriggerObj.run();
        if(Trigger.isInsert && Trigger.isBefore){
            oppTriggerObj.beforeInsert();
        }
        
        if(Trigger.isUpdate && Trigger.isBefore){
            oppTriggerObj.beforeUpdate();
        }
        if(Trigger.isInsert && Trigger.isAfter){
            oppTriggerObj.afterInsert();
        }
        
        
        if(Trigger.isUpdate && Trigger.isAfter){
            oppTriggerObj.afterUpdate();
        }
        
        if(Trigger.isDelete && Trigger.isAfter){
            oppTriggerObj.afterDelete();
        }
    }
}