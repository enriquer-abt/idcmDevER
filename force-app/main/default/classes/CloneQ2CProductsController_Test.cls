/*
* Class Name        : CloneQ2CProductsController_Test
* Description       : Test class for controller class- ARID-4214.
* Created By        : Geetha Katta
* Created Date      : April 28, 2020
* History Version   : Created (ARID-4214)
*/

@isTest
private class CloneQ2CProductsController_Test {
    public static testMethod void testCloneQ2CWithProducts(){
        Test.StartTest();
        Product2 prod = TestDataFactory.createProduct2();
        TriggerCustomSetting__c tcs = TestDataFactory.Disableq2cprodTriggerCustomSetting1();
        Pricebook2 pb = TestDataFactory.createUSACustomPricebook2();
        PricebookEntry stdPbe = TestDataFactory.createUSAStdPricebookEntry(prod.id);
        PricebookEntry pbe = TestDataFactory.createUSACustomPricebookEntry(prod.id, pb.id);
        Account acc = new Account();
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.RecordTypeId = accRecordTypeId;
        acc.Geography__c = 'USA';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
        acc.Geography__c= 'USA';
        insert acc;
        
        //Contact con = TestDataFactory.createContact(acc.id);
        Id q2cRecordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('Pricing_Request_Contracted').getRecordTypeId();
        Quote_to_Contract__c q2c = new Quote_to_Contract__c();
        q2c.RecordTypeId = q2cRecordTypeId;
        q2c.Account__c = acc.id;
        q2c.There_is_NO_related_Opportunity__c = True;
        //q2c.Primary_Contact__c = con.id;
        q2c.CurrencyIsoCode = 'USD';
        q2c.Distributor_Name__c = 'DIRECT SALE';
        q2c.Distributor_Customer_Code__c = '123456789';
        q2c.This_is_NOT_a_Contract_Renewal__c = true;
        q2c.Status__c = 'Not Submitted';
        q2c.Request_Type__c = 'Pricing Request - Contracted';
        q2c.Request_Subtype__c = 'Evaluation';
        insert q2c;
        
        
        Id q2cProdRecordTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Distribution').getRecordTypeId();
        
        Quote_to_Contract_Product__c q2cprods = new Quote_to_Contract_Product__c(Quote_to_Contract__c=q2c.Id,Product__c=prod.Id, RecordtypeId=q2cProdRecordTypeId,End_User_Price_per_Kit__c=20,Quantity__c=2);
        insert q2cprods;
      
        Quote_to_Contract__c objQ2C = q2c.clone(false,true,false,false);
        CloneQ2CProductsController.cloneQ2CWithProducts(q2c.Id, objQ2C);
        
        CloneQ2CProductsController.getRecTypes(q2c.Id);
        String q2cRecordTypeIdstring = String.valueof(q2cRecordTypeId);
        STring q2cId = String.valueof(q2c.Id);
        System.assertEquals(CloneQ2CProductsController.getQ2CRecType(q2cId), q2cRecordTypeIdstring);
           
        Test.stopTest();

    }

}