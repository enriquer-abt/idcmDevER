/*
* Class Name        : CustomerStudyTrigger
* Description       : Trigger for Customer Study
* Created By        : Geetha Katta
* Created Date      : Nov 18th, 2020
* History Version   : Created
* Updated By:       : Felix Markman : ARID-7835 : May 23, 2023
*/
trigger CustomerStudyTrigger on Customer_Study__c (before Insert, after Insert, before update) {
      system.debug('>>>> Customer Study Trigger... ');
      if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Customer_Study_Trigger__c){ 
        CustomerStudyTriggerHandler customerStudyHandler = new CustomerStudyTriggerHandler();
        if (trigger.isBefore && trigger.isInsert){
            customerStudyHandler.beforeInsertHandler(Trigger.new);
        }
            
        
         if(CustomerStudyCallout.isFirstTime == True){
             if (trigger.isAfter && trigger.isInsert){
                customerStudyHandler.afterinserthandler(trigger.new);
             }
             if (trigger.isBefore && trigger.isUpdate){
                customerStudyHandler.handler(trigger.new,Trigger.Oldmap);
                
             }
          }
      }
}