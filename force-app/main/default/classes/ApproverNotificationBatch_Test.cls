/*
* Class Name: ApproverNotificationBatch_Test
* Description: ApproverNotificationBatch_Test is the tester class for the ApproverNotificationBatch class 
*  Created By: Jed Samaniego
* User Story Number/s : ARID-5247
*/

@isTest
private class ApproverNotificationBatch_Test{
    @testSetup
    public static void testSetup() {
        
        User uA = SC_DataFactory.createTestUser();
        uA.Geography__c = 'EUR';
        uA.Email = 'Approver@abbott.com';
        insert uA;
        
        User uO = SC_DataFactory.createTestUser();
        uO.Geography__c = 'EUR';
        uO.Manager = uA;
        insert uO;        
    }
     
    static testmethod void testMethod1(){ 
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        List<CS_Account_Assignment__c> CSAccAssign = new List<CS_Account_Assignment__c>();
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        CSAccAssign.add(c3);
        
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        CSAccAssign.add(c);
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        CSAccAssign.add(c1);
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        CSAccAssign.add(c2);
        
        CS_Account_Assignment__c c4=new CS_Account_Assignment__c();
        c4.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c4.Value__c='USA:EUR';
        CSAccAssign.add(c4);
           
        CS_Account_Assignment__c c5=new CS_Account_Assignment__c();
        c5.Name='ACCT_ASSIGNMENT_SalesOrg';
        c5.Value__c='1087:1057:1044:1054:1048:1049:1067';
        CSAccAssign.add(c5);
        
        insert CSAccAssign;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        Test.startTest();
        
        User u1 = [SELECT Id, ManagerID  FROM User where Email = 'testuser000@abbott.com'];
        User u2 = [SELECT Id, ManagerID  FROM User where Email = 'Approver@abbott.com'];
        u1.ManagerID  = u2.id;
        update u1;
                
        Account acc = SC_DataFactory.createTestAccount(u1.Id);
        acc.Sales_Organization__c = '1048';
        acc.BillingStreet ='Parc Burospace Batiment 6';
        acc.BillingState = 'Bièvres';
        acc.BillingCity = 'Route de Gisy';
        acc.BillingPostalCode  = '91570';
        acc.BillingCountry = 'Belgium';
        acc.Geography__c = 'EUR';
        insert acc;
    
        Id pricebookId = Test.getStandardPricebookId();
        Pricebook2 pb = TestDataFactory.createUSACustomPricebook2();
          
        List<Product2> prodList = new List<Product2>();
           
        Product2 prod = new Product2(Name = 'Laptop X200', ProductCode = 'XCCC200', Family = 'AFINION',
                 MPA_ROI_Addend__c = 10, IsActive = true
                 ,Material_Category__c = 'Capital');
                    
        insert prod ;
            
        PricebookEntry standardPrice  = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod.id,
            UseStandardPrice = False,
            CurrencyIsoCode = 'EUR',
            UnitPrice = 100.00,
            IsActive = true
        );
            
        insert standardPrice;
            
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pb.id,
            Product2Id = prod.id,
            UseStandardPrice = False,
            CurrencyIsoCode = 'EUR',
            UnitPrice = 100.00,
            IsActive = true
        );
        
        insert pbEntry;
            
        Id ordRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByName().get('EUR Order').getRecordTypeId();
    
        Order newOrder= new Order();
        newOrder.AccountId = acc.Id;
        newOrder.Attention__c= 'Test Order';
        neworder.RecordTypeId = ordRecTypeId;
        newOrder.Status = 'Draft';
        newOrder.Reason__c = 'Evaluation';
        newOrder.Sales_User_Segment__c = 'ID';
        newOrder.Status = 'Not Submitted';
        newOrder.Ship_To_Location__c = 'Account Address';
        newOrder.Description = 'Test Description';
        newOrder.Pricebook2Id = pb.id;
        newOrder.EffectiveDate = Date.today();
        newOrder.CurrencyIsoCode = 'EUR';
          
        insert newOrder;
                
        prodList = [Select Id,ProductCode from Product2 Limit 1];
        OrderItem orderProds = new OrderItem();
        orderProds.OrderId = newOrder.Id;
        orderProds.Quantity = 10;
        orderProds.PricebookEntryId = pbEntry.id;
        orderProds.Product2Id = prodList[0].Id; 
        orderProds.UnitPrice = 50;
        orderProds.Shipping_Instructions__c = 'Ground';
                  
        insert orderProds;      
        
        Approval.ProcessSubmitRequest approvalRequest = new Approval.ProcessSubmitRequest();
        approvalRequest.setComments('Submitted for approval');
        approvalRequest.setObjectId(newOrder.Id);
        approvalRequest.setSubmitterId(u1.id);
        approvalRequest.setProcessDefinitionNameOrId('EUR_Order_Approval_Process_V3');
        approvalRequest.setSkipEntryCriteria(true);
        
        Approval.ProcessResult approvalResult = Approval.process(approvalRequest);
        
        String CRON_EXP = '0 0 23 * * ?';
        ApproverNotificationScheduler bactchSch = new ApproverNotificationScheduler();
        
        //test.startTest();
            String jobId = System.schedule('ScheduledApexTest',CRON_EXP, bactchSch );
        Test.stopTest();
        
    }   
}