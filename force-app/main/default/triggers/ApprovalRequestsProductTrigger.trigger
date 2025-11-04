trigger ApprovalRequestsProductTrigger on Approval_Requests_Product__c (before insert, before update) {

    if(Trigger.isInsert && Trigger.isBefore){
            ApprovalRequestsProductTriggerHandler arpTriggerHandlerObj = new ApprovalRequestsProductTriggerHandler();
            arpTriggerHandlerObj.run();
            arpTriggerHandlerObj.beforeInsert();
            
        }
    if(Trigger.isUpdate && Trigger.isBefore){
            ApprovalRequestsProductTriggerHandler arpTriggerHandlerObj = new ApprovalRequestsProductTriggerHandler();
            arpTriggerHandlerObj.run();
            arpTriggerHandlerObj.beforeUpdate();
        }
}