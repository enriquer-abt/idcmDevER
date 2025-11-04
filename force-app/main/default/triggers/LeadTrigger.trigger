trigger LeadTrigger on Lead (after insert, after update,before insert,before update) {
    system.debug('>>>> Lead Trigger... ');
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Lead_Trigger__c){        
        
        LeadTriggerHandler leadTriggerHandlerObj = new LeadTriggerHandler();
        leadTriggerHandlerObj.run();
        if(Trigger.isUpdate && Trigger.isAfter){
            leadTriggerHandlerObj.afterUpdate();
        }
        
        else if(Trigger.isInsert && Trigger.isAfter){
            system.debug('>>>> Trigger... ');
            leadTriggerHandlerObj.afterInsert();
        }
        
        else if(Trigger.isInsert && Trigger.isBefore){
            system.debug('>>>> Trigger... ');
            leadTriggerHandlerObj.beforeInsert();
        }
        else if(Trigger.isUpdate && Trigger.isBefore){
            system.debug('>>>> Trigger... ');
            leadTriggerHandlerObj.beforeUpdate();
        }
    }

}