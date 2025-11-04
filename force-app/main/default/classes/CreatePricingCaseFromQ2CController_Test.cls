/*
* Class Name        : CreatePricingCaseFromQ2CController_Test
* Description       : Test class for CreatePricingCaseController Aura Component.
* Created By        : Geetha Katta
* Created Date      : Aug 1st, 2020
* History Version   : Created
*/
@isTest
public class CreatePricingCaseFromQ2CController_Test {
    @testSetup
    public static void testSetup(){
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
        
        Insert CSAccAssign;
        
        Product2 prod = TestDataFactory.createProduct2();
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
        Pricebook2 pb = TestDataFactory.createPricebook2();
        PricebookEntry stdPbe = TestDataFactory.createPricebookEntry(prod.id);
        PricebookEntry pbe = TestDataFactory.createCustomPricebookEntry(prod.id, pb.id);
        
        Account objAcc = new Account();
        objAcc.Name = 'EUR Account';
        objAcc.Type = 'Army/Police/Prison';
        objAcc.SAP_Number__c = '1234567890';
        objAcc.Account_Status__c = 'Active';
        objAcc.Sales_Organization__c = '1075';
        objAcc.Geography__c = 'EUR';
        objAcc.BillingCity = 'Test City';
        objAcc.BillingStreet = 'Test State';
        objAcc.BillingState = 'Test State';
        objAcc.BillingCountry = 'Angola';
        objAcc.BillingPostalCode = '31234';
        insert objAcc;
        
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        Id q2cRecordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
        objQ2c.RecordTypeId = q2cRecordTypeId;
        objQ2C.Account__c = objAcc.Id;
        objQ2c.CurrencyIsoCode = 'EUR';
        objQ2C.Status__c = 'Not Submitted';
        objQ2C.There_is_NO_related_Opportunity__c = true;
        ObjQ2c.Request_Type__c = 'Pricing Request - Contracted';
        ObjQ2c.Contract_Length_months__c = '12';
        ObjQ2c.Request_Subtype__c = 'Evaluation';
        insert objQ2C;
        
        Quote_to_Contract_Product__c objQ2CProd = new Quote_to_Contract_Product__c();
        objQ2CProd.Quote_to_Contract__c = objQ2C.Id;
        objQ2CProd.Quantity__c = 2;
        objQ2CProd.CurrencyIsocode = 'EUR';
        objQ2CProd.Product__c = Prod.Id;
        objQ2CProd.End_User_Price_per_Kit__c = 10;
        insert objQ2CProd;
    }
    public static testMethod void testGetCase(){
        /*Case objCase;
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        
        objQ2C = [SELECT Id,Name FROM Quote_to_Contract__c ORDER BY CreatedDate DESC LIMIT 1];
        objCase = CreatePricingCaseFromQ2CController.getNewCaseFromQ2C(objQ2C.Id);
        system.assertEquals(objQ2C.Name, objCase.Subject);*/
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        
        objQ2C = [SELECT Id,Name FROM Quote_to_Contract__c ORDER BY CreatedDate DESC LIMIT 1];
        String objCase = CreatePricingCaseFromQ2CController.getNewCaseFromQ2C(objQ2C.Id);
        //system.assertEquals(objQ2C.Name, objCase.Subject);
    }
    public static testMethod void testGetCaseProds(){
        List<Case_Product__c> listCaseProds = new List<Case_Product__c>();
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        
        objQ2C = [SELECT Id,Name FROM Quote_to_Contract__c ORDER BY CreatedDate DESC LIMIT 1];
        listCaseProds = CreatePricingCaseFromQ2CController.getCaseProds(objQ2C.Id);
        system.assertEquals(1, listCaseProds.size());
    }
    public static testMethod void testSave(){
        /*Case objCase;
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        List<Case_Product__c> listCaseProds = new List<Case_Product__c>();
        
        objQ2C = [SELECT Id,Name FROM Quote_to_Contract__c ORDER BY CreatedDate DESC LIMIT 1];
        objCase = CreatePricingCaseFromQ2CController.getNewCaseFromQ2C(objQ2C.Id);
        listCaseProds = CreatePricingCaseFromQ2CController.getCaseProds(objQ2C.Id);
        CreatePricingCaseFromQ2CController.saveCaseAndCaseProds(objCase, listCaseProds);
        system.assertEquals(1,[SELECT count() FROM Case WHERE Subject = :objQ2C.Name]);*/
        Quote_to_Contract__c objQ2C = new Quote_to_Contract__c();
        List<Case_Product__c> listCaseProds = new List<Case_Product__c>();
        objQ2C = [SELECT Id,Name,Account__c,SYS_Sales_Organization__c FROM Quote_to_Contract__c ORDER BY CreatedDate DESC LIMIT 1];
        String objCaseStr = CreatePricingCaseFromQ2CController.getNewCaseFromQ2C(objQ2C.Id);
        CaseWrapper newCwrapper = (CaseWrapper)JSON.deserialize(objCaseStr, CaseWrapper.class);
        String casString = System.JSON.serialize(newCwrapper.cas);
        listCaseProds = CreatePricingCaseFromQ2CController.getCaseProds(objQ2C.Id);
        CreatePricingCaseFromQ2CController.saveCaseAndCaseProds(casString, listCaseProds, objQ2C.Id);
    }
}