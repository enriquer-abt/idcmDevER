/*
* Class Name: QuoteToContractProductTriggerHelperTes
* Description: QuoteToContractProductTriggerHelperTest is the tester class for the QuoteToContractProductTriggerHelper class 
* Created By: Deloitte
* Modified By : Geetha Katta
* Modified Date : 1/14/2021
* User Story Number/s : ARID-4164
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/@isTest
private class QuoteToContractProductTriggerHelperTest{
    //ARID-2914
    @testSetup
    public static void testSetup() {
          User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        insert c2;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        Id recTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('USA Opportunity').getRecordTypeId();
        
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;

        Contact con = SC_DataFactory.createTestContact(acc.Id);
        insert con;
        Id q2cRecTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('Pricing_Request_Contracted').getRecordTypeId();
         Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        opp.RecordTypeId = recTypeId;
        insert opp;
        
        Quote_to_Contract__c q2c = SC_DataFactory.createTestQ2C(opp.Id, acc.Id, q2crecTypeId);
        //insert q2c;
        q2c.CurrencyIsoCode = 'USD';
        q2c.Distributor_Name__c ='DIRECT SALE';
        insert q2c;
        
       
        List<Product2> prodList = new List<Product2>();
        
        Product2 prod = new Product2(Name = 'Laptop X200', ProductCode = 'XCCC200', Family = 'AFINION',
                MPA_ROI_Addend__c = 10, IsActive = true
                ,Material_Category__c = 'Capital');
        prodList.add(prod);
        Product2 prod2 = new Product2(Name = 'Laptop X200', ProductCode = 'XCCC201', Family = 'AFINION',
                MPA_ROI_Addend__c = 10, IsActive = true
                ,Material_Category__c = 'Capital');
       
        prodList.add(prod2);
        insert prodList;
        Pricebook2 pb = TestDataFactory.createUSACustomPricebook2();
        PricebookEntry stdPbe = TestDataFactory.createUSAStdPricebookEntry(prod.id);
        PricebookEntry stdPbe2 = TestDataFactory.createUSAStdPricebookEntry(prod2.id);
        PricebookEntry pbe = TestDataFactory.createUSACustomPricebookEntry(prod.id, pb.id);
        PricebookEntry pbe2 = TestDataFactory.createUSACustomPricebookEntry(prod2.id, pb.id);
       Id q2cProdRecTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Distribution').getRecordTypeId();
        Quote_to_Contract__c newQ2C2 = [Select Id from Quote_to_Contract__c limit 1];

        prodList = [Select Id,ProductCode from Product2 Limit 2];
        Quote_to_Contract_Product__c contractProds = new Quote_to_Contract_Product__c();
        contractProds.Quote_to_Contract__c = newQ2C2.Id;
        contractProds.Quantity__c = 2;
        contractProds.Product__c = prodList[0].Id; 
        contractProds.SYS_MPA_ROI_Addend__c = 3;
        contractProds.RecordTypeId = q2cProdRecTypeId;
        insert contractProds;      
       
    }
  }  
    static testmethod void testMethod1(){
        Test.startTest();
            
            Id q2cProdRecTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Distribution').getRecordTypeId();
            Quote_to_Contract__c newQ2C = [Select Id from Quote_to_Contract__c limit 1];
           List<Product2> prodList = [Select Id,ProductCode from Product2 Limit 2];
            Quote_to_Contract_Product__c contractProds = new Quote_to_Contract_Product__c();
            contractProds.Quote_to_Contract__c = newQ2C.Id;
            contractProds.Quantity__c = 2;
            contractProds.Product__c = prodList[0].Id; 
            contractProds.SYS_MPA_ROI_Addend__c = 3;
            contractProds.RecordTypeId = q2cProdRecTypeId;
        
            try{
                insert contractProds;
            } catch(Exception e){
                System.debug('++++++++++'+e.getMessage());
            }
           
            System.assertEquals(prodList[0].ProductCode, 'XCCC200');
            contractProds.Quantity__c = 5;
            update contractProds;
            Test.stopTest();
       
    }
    
    
    
   static testmethod void testMethod3(){
        Test.startTest();
        Quote_to_Contract_Product__c contractProds = [Select Id,Product__c,SYS_MPA_ROI_Addend__c,Quantity__c,Quote_to_Contract__c,RecordTypeId from Quote_to_Contract_Product__c Limit 1];
            contractProds.Quantity__c = 5;
            update contractProds;
        Test.stopTest();
    }
    
    static testmethod void testMethod4(){
        Test.startTest();
            Quote_to_Contract_Product__c contractProds = [Select Id,Product__c,SYS_MPA_ROI_Addend__c,Quantity__c,Quote_to_Contract__c,RecordTypeId from Quote_to_Contract_Product__c Limit 1];
            delete contractProds;
        Test.stopTest();
    }
}