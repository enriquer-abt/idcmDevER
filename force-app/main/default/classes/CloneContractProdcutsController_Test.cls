/*
* Class Name        : CloneContractProductsController_Test
* Description       : Test class for controller class- ARID-4319.
* Created By        : Geetha Katta
* Created Date      : June 18, 2020
* History Version   : Created (ARID-4319)
*/
@isTest
private class CloneContractProdcutsController_Test {
   
  public static testMethod void testCloneContractWithProducts(){
        Test.StartTest();
        Product2 prod = TestDataFactory.createProduct2();
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'EUR';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
        acc.EUR_Price_List__c = 'Standard Price Book';
        acc.Geography__c= 'EUR';
        insert acc;
        
        Contact cont = TestDataFactory.createContact(acc.id);
        Id conRecordTypeId = Schema.SObjectType.contract.getRecordTypeInfosByDeveloperName().get('EUR_Contract').getRecordTypeId();
        contract con = new Contract();
        con.RecordTypeId = conRecordTypeId;
        con.AccountID = acc.id;
        con.Contract_Contact__c = cont.id;
        con.Status = 'Draft';
        con.ContractTerm = 12;
        //con.Contract_Type__c = 'Purchase Agreement';
        con.Auto_renewal__c = 'No';
        insert con;
       
        Contract_Product__c conProds = new Contract_Product__c (Contract__c=con.Id,Product__c=prod.Id);
        insert conProds;
      
         Contract objCon = con.clone(false,true,false,false);
         CloneContractProductsController.cloneContractWithProducts(con.Id, objCon);
       
         Test.stopTest();

    }

}