trigger Q2CTrigger on Quote_to_Contract__c (before Insert, before Update) {
    
    Q2CTriggerHandler q2cHandler = new Q2CTriggerHandler();
    q2cHandler.run();
    
    if(trigger.isBefore && trigger.isInsert){
        q2cHandler.beforeInsert();
    }
    
    if(trigger.isBefore && trigger.isUpdate){
        q2cHandler.beforeUpdate();
    }
}