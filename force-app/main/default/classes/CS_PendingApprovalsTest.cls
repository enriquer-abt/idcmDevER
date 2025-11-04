/**
 * @description       : 
 * @author            : Abbott
 * @group             : 
 * @last modified on  : 06-04-2025
 * @last modified by  : sreenath Tella
**/

@istest
private class CS_PendingApprovalsTest {
    @testSetup static void dataSetup(){
        
        
        Profile p = [select id from Profile where profile.name='EUR Customer Service' limit 1];
        UserRole r = [select id from UserRole where name='EUR ID Account Exec - Nordics' limit 1];
        
        
        // Insert user
         User u = new User(ProfileId = p.id, UserRoleId = r.id, LastName = 'Test', FirstName = 'Test', Username ='test7778@abbott.com', Alias='test',Email='test7778@abbott.com', TimeZoneSidKey='America/Chicago', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        insert u;
        User u1 = new User(ProfileId = p.id, UserRoleId = r.id, LastName = 'Test', FirstName = 'Test', ManagerId =u.id, Username ='test7779@abbott.com', Alias='test',Email='test7778@abbott.com', TimeZoneSidKey='America/Chicago', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US', Geography__C = 'EUR');
        insert u1;
        
       
        
    }  
        
    
    @isTest static void testPendinApprovals(){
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
        
        User u = [SELECT Id FROM User WHERE Username ='test7779@abbott.com' LIMIT 1];
        System.runAs(u){
            TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
           Territory_Map__c tmap =  SC_DataFactory.createTestEURTerritoryMap();
          insert tmap;
        List<Team_Member__c> memberList = new List<Team_Member__c>();
        Team_Member__c member1 = new Team_Member__c();
        member1.CurrencyIsoCode = 'USD';
        member1.Account_Access__c = 'Edit';
        member1.Case_Access__c = 'Edit';
        member1.Contact_Access__c = 'Edit';
        member1.Opportunity_Access__c = 'Edit';
        member1.Active__c = true;
        member1.Team_Role__c = 'Account Manager';
        member1.Member__c = u.id;
        member1.Territory_Map__c = tmap.Id;
        memberList.add(member1);
        insert memberList;
       
         Account acc = new Account();
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.RecordTypeId = accRecordTypeId;
        acc.Geography__c = 'EUR';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
       acc.Sales_Organization__c = '1075';
       insert acc;
            
     Product2 prod = TestDataFactory.createProduct2();
            
            prod.Q2C_Ready_EUR__c = true;
            update prod;
            Pricebook2 pb = TestDataFactory.createPricebook2();
            PricebookEntry stdPbe = TestDataFactory.createPricebookEntry(prod.id);
            PricebookEntry pbe = TestDataFactory.createCustomPricebookEntry(prod.id, pb.id);
                       
            
           
            
            Id qtcRecordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
            /*Quote_to_Contract__c qtc = new Quote_to_Contract__c();
            qtc.There_is_NO_related_Opportunity__c = True;
            qtc.Account__c = acc.id;
            qtc.RecordTypeId = qtcRecordTypeId;
            qtc.CurrencyIsoCode = 'EUR';
            qtc.Sales_User_Segment__c = 'ID';
            insert qtc;*/
            
            Test.StartTest();
              
               
                
               Id qtcRecordTypeId1 = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
                Quote_to_Contract__c qtc1 = new Quote_to_Contract__c();
                qtc1.There_is_NO_related_Opportunity__c = True;
                qtc1.Account__c = acc.id;
                qtc1.Status__c = 'Processed';
                qtc1.RecordTypeId = qtcRecordTypeId1;
                qtc1.Request_Subtype__c = 'new';
                qtc1.Contract_Length_months__c = '12';
                qtc1.Sales_User_Segment__c = 'ID';
                qtc1.CurrencyIsoCode = 'EUR';
                insert qtc1;
            
              Id qtcProdRecordTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Direct').getRecordTypeId();
              Quote_to_Contract_Product__c qliliner = new Quote_to_Contract_Product__c(Quote_to_Contract__c=qtc1.id, Product__c=prod.Id, RecordTypeId=qtcProdRecordTypeId, Quantity__c=1, End_User_Price_per_Kit__c =4500,SYS_Price_Floor_AE__c=8500, Distributor_Name__c ='McKesson', CurrencyIsoCode='EUR');
                insert qliliner;
                
            
                // Create an approval request for the account
                Approval.ProcessSubmitRequest req1 = 
                new Approval.ProcessSubmitRequest();
                req1.setComments('Submitting request for approval.');
                req1.setObjectId(qtc1.id);
                 // Submit on behalf of a specific submitter
                req1.setSubmitterId(u.Id); 
        
                // Submit the record to specific process and skip the criteria evaluation
                req1.setProcessDefinitionNameOrId('EUR_Q2C_Approval_Process_v23');
                req1.setSkipEntryCriteria(true);
                    
                // Submit the approval request for the account
                Approval.ProcessResult result = Approval.process(req1); 
                    
                // Verify the result
                System.assert(result.isSuccess());    
                System.assertEquals('Rejected', result.getInstanceStatus(),'Instance Status'+result.getInstanceStatus());
                system.debug('status for approval::'+result.getInstanceStatus());
                List<Id> newWorkItemIds = result.getNewWorkitemIds();
                system.debug('newWorkItemIds ::'+newWorkItemIds );
                
                pagereference pageRef = page.PendingApprovalsReport;
                test.setCurrentPage(pageRef);
                CS_PendingApprovals controller = new CS_PendingApprovals();
                controller.getWrapList();
            Test.stopTest();
        }
    }
}