trigger AccountTrigger on Account (after insert, after update, before update, before insert, before Delete, after Delete) {
    
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Account_Trigger__c){
        
        if(Trigger.isBefore)
        {
            if(Trigger.isUpdate){
                // 
            }
        }
        
        if(Trigger.isInsert && Trigger.isBefore){
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            accTriggerHandlerObj.run();
            accTriggerHandlerObj.beforeInsert();
            
        }
        
        if(Trigger.isUpdate && Trigger.isBefore){
            //handler.Wellness_Check_Update(Trigger.New, Trigger.oldMap);
            
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            accTriggerHandlerObj.run();
            accTriggerHandlerObj.beforeUpdate();
            system.debug('>>> BillingCountry update... '+Trigger.new[0].BillingCountry);
        }
        if(Trigger.isDelete && Trigger.isBefore){
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            //AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            //accTriggerHandlerObj.run();
            accTriggerHandlerObj.beforeDelete();
         }
         
        if(Trigger.isDelete && Trigger.isAfter){
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            accTriggerHandlerObj.afterDelete();
         }
        
    
        if(Trigger.isUpdate && Trigger.isAfter){
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            accTriggerHandlerObj.run();
            accTriggerHandlerObj.afterUpdate();
            system.debug('>>> BillingCountry update... '+Trigger.new[0].BillingCountry);
        }
        
        if(Trigger.isInsert && Trigger.isAfter){
            AccountTriggerHandler accTriggerHandlerObj = new AccountTriggerHandler();
            accTriggerHandlerObj.run();
            accTriggerHandlerObj.afterInsert();
            system.debug('>>> BillingCountry Insert... '+Trigger.new[0].BillingCountry);
        }
    }
}