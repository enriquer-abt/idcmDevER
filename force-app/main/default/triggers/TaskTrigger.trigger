trigger TaskTrigger on Task (before insert,before delete) {
    
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Task_Trigger__c){
        TaskTriggerHandler taskHandler = new TaskTriggerHandler();
        taskHandler.run();
        if(trigger.isInsert && trigger.isBefore){
            taskHandler.beforeInsert();
        }
        
        /*else if(trigger.isDelete && trigger.isBefore){
            taskHandler.beforeDelete();
        }*/
    }
}