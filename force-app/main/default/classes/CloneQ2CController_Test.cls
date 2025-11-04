@isTest(seeAllData = false)
public class CloneQ2CController_Test {
    
    static testMethod void testMethod1(){
        
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
            Account acc = TestDataFactory.createAccount();
            //acc.Geography__c= 'EUR';
            Contact con = TestDataFactory.createContact(acc.id);
        Product2 prod = TestDataFactory.createProduct2();
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
        
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        opp.Pricebook2Id =  Test.getStandardPricebookId();
        update opp;
        
        Id qtcRecordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
        Quote_to_Contract__c qtc = new Quote_to_Contract__c();
        //qtc.Opportunity__c = opp.Id;
        qtc.There_is_NO_related_Opportunity__c = True;
        qtc.Account__c = acc.id;
        qtc.Contract_Length_months__c = '12';
        qtc.RecordTypeId = qtcRecordTypeId;
        insert qtc;
        acc.EUR_Price_List__c = 'Standard Price Book';
        update acc;
        
         qtc.Account__c = acc.id;
        update qtc;
        
        qtc.Opportunity__c = opp.Id;
        
        update qtc;
        
       /*Id qtcRecordTypeId1 = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('Pricing_Request_Contracted').getRecordTypeId();
        Quote_to_Contract__c qtc1 = new Quote_to_Contract__c();
        //qtc.Opportunity__c = opp.Id;
        qtc1.There_is_NO_related_Opportunity__c = True;
        qtc1.Account__c = acc.id;
        qtc1.RecordTypeId = qtcRecordTypeId1;
        insert qtc1;*/
        
        Test.StartTest();
        String result = CloneQ2CController.getContract(qtc.id);
        
        String result2 = CloneQ2CController.createQ2C(result);
        
        Test.stopTest();

   
        
        //System.assertEquals(null, result);
    }
    
}