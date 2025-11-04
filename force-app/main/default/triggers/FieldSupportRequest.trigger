trigger FieldSupportRequest on Field_Support_Request__c (after Insert, before update) {
    
    if((!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c) || (!TriggerCustomSetting__c.getInstance().Disable_Field_Support_Request_Trigger__c)){
        system.debug('>>>> entered FSR Trigger... ');
    FieldSupportRequestTriggerHandler fieldSupportHandler = new FieldSupportRequestTriggerHandler();
    if(FieldSupportRequestCallout.isFirstTime == True){
     if (trigger.isAfter && trigger.isInsert){
     fieldSupportHandler.afterinserthandler(trigger.new);
       
        
    }
    if (trigger.isBefore && trigger.isUpdate){
       fieldSupportHandler.handler(trigger.new,Trigger.Oldmap);
      
    }
   
  }
 }
}