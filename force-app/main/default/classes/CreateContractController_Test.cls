@isTest(seeAllData=false)
public class CreateContractController_Test {
    
    @testSetup
    public static void testSetUp(){
          User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        //SC_DataFactory.createCustomSettingData();
        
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
        
        Id q2crecTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('Pricing_Request_Contracted').getRecordTypeId();
        
        Id q2cProductrecTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Distribution').getRecordTypeId();
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        Product2 pro = TestDataFactory.createProduct2();
        Pricebook2 pb = TestDataFactory.createUSACustomPricebook2();
        PricebookEntry stdPbe = TestDataFactory.createUSAStdPricebookEntry(pro.id);
        PricebookEntry pbe = TestDataFactory.createUSACustomPricebookEntry(pro.id, pb.id);
        
        Update Pro;
        
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        insert con;
        
        Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        opp.RecordTypeId = recTypeId;
        insert opp;
        
        Quote_to_Contract__c q2c = SC_DataFactory.createTestQ2C(opp.Id, acc.Id, q2crecTypeId);
        insert q2c;
        q2c.CurrencyIsoCode = 'USD';
        q2c.Distributor_Name__c ='DIRECT SALE';
        update q2c;
        
       }  
    }
    static testMethod void validateContractAndContractLineItemCreation(){
        Test.startTest();
        Quote_to_Contract__c q2c = [Select ID from Quote_to_Contract__c where Opportunity__r.name = 'Test Opportunity'];
        
        Quote_to_Contract_Product__c q2cProduct = new Quote_to_Contract_Product__c();
            q2cProduct.Quote_to_Contract__c = q2c.Id;
            q2cProduct.RecordTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Distribution').getRecordTypeId();
            q2cProduct.End_User_Price_per_Kit__c = 100.10;
            q2cProduct.Quantity__c = 5;
            q2cProduct.Product__c = [select id from Product2 limit 1].id;
            insert q2cProduct;
        
            Q2C_Additional_Site__c additionalSite = new Q2C_Additional_Site__c();
            additionalSite.Account__c = [SELECT Id FROM Account LIMIT 1].Id;
            additionalSite.Abbott_L1_Customer_ID_QMEM__c = 'AbbottL1CustomerId';
            additionalSite.Quote_to_Contract__c = q2c.Id;
            insert additionalSite;
            
            Q2C_Additional_Site__c secondAdditionalSite = new Q2C_Additional_Site__c();
            secondAdditionalSite.Abbott_L1_Customer_ID_QMEM__c = 'AbbottL1CustomerId';
            secondAdditionalSite.Quote_to_Contract__c = q2c.Id;
            insert secondAdditionalSite;
        
            Test.stopTest();            
            String returnValue = CreateContractController.getContract(q2c.Id);
            Contract newContract = (Contract)System.JSON.deserialize(returnValue, Contract.class);
            newContract.Status = 'Draft';
            newContract.Auto_renewal__c = 'Yes';
            newContract.Non_Renewal_Notice_Period__c = '120 Days';
            newContract.Renewal_Term__c = '1';
            newContract.recordTypeId = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('US Contract').getRecordTypeId();
            String contractReturnValue = CreateContractController.createContractLineItem(q2c.Id,System.JSON.serialize(newContract));
            system.debug('contractReturnValue'+contractReturnValue);
            
    }
    static testMethod void validategetRecTypesContract(){
        Test.startTest();
        CreateContractController.getRecTypesContract();
        Test.stopTest();        
    }
}