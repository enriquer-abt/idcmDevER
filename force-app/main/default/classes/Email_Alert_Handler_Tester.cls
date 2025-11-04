@isTest (seeAllData=true)
private class Email_Alert_Handler_Tester {
    /*
    Tester for the Email_Handler
    */
    static testMethod void test_handler(){
    // Create the email, envelope and attachment objects
    Messaging.InboundEmail email  = new Messaging.InboundEmail();
    Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
    Messaging.InboundEmail.BinaryAttachment inAtt = new Messaging.InboundEmail.BinaryAttachment();
    Messaging.InboundEmail.Textattachment txtAtt = new Messaging.InboundEmail.Textattachment ();
    
    // Create Account
    //Create a map of the Record Type Names and IDs and a second 
/*
    //with Id and Name = e.i... RT Mapping
    Map<String,Id> rt_map_name = new Map<String,Id>();
    Map<Id,String> rt_map_id = new Map<Id,String>();
    RecordType[] rts = [SELECT Id, Name, DeveloperName, SObjectType FROM RecordType];
    For(RecordType rt : rts){
        rt_map_name.put(rt.DeveloperName,rt.id);
        rt_map_id.put(rt.id,rt.DeveloperName);
    }
    Account my_acct_1 = new Account (
        Name = 'New SAP Account Test',   
        BillingPostalCode = '55555', 
        Account_Type__c = 'New SAP Account',
        RecordTypeId = rt_map_name.get('USA_Account'),
        Reassign_Account_Team__c = false
    ); 
    insert my_acct_1;        
*/   
    List<Account> accts = new List<Account>([SELECT Id FROM Account LIMIT 10]); 
    if(accts.size() > 0){
                Account a = accts[0];        
    // Create Email
    email.plainTextBody = 'email body [ref:'+a.id+':ref]';
           }
    //Account a = accts[0];        
    // Create Email
    //email.plainTextBody = 'email body [ref:'+a.id+':ref]';
    email.fromAddress = 'email@email.com';
    email.subject = 'Test Email';
    List<String> ems = new List<String>{'email2@email.com','email3@email.com'};
    email.toAddresses = ems; //'email2@email.com; email3@email.com';
    email.ccAddresses = ems; //'email2@email.com; email3@email.com';
    env.fromAddress = 'email@email.com';
    env.toAddress='email2@email.com';
    
    // create attachment
    inAtt.body = blob.ValueOf('test');
    inAtt.FileName = 'attachment file name';
    inAtt.mimeTypeSubtype = 'plain/txt';
    email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] {inAtt };
    txtAtt.body = 'test';
    txtAtt.fileName = 'my attachment name';
    txtAtt.charset = 'UTF-8';
    email.textAttachments = new Messaging.inboundEmail.Textattachment[] {txtAtt};

    
    Email_Alert_Handler cmeh = new Email_Alert_Handler ();
    Test.startTest();
    Messaging.InboundEmailResult result = cmeh.handleInboundEmail(email, env);
    Test.stopTest();
    
    
    
    
    }
}