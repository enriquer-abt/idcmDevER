@istest
public class OpportunityTriggerHandlerTest{
    
    @testSetup
    public static void testSetUp(){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        List<CS_Account_Assignment__c> accAssList = TestDataFactory.createAccountAssignmentSetting();
        
        Account acc = TestDataFactory.createAccount();
       
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        Opportunity opp1 = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        opp.CurrencyIsoCode = 'EUR';
        Update opp;
  
         Product2 prodObj = TestDataFactory.createProduct2();
         PricebookEntry pbEntry = TestDataFactory.createPricebookEntry(prodObj.Id);
         OpportunityLineItem oliObj = TestDataFactory.createOpportunityLineItem(opp.Id, pbEntry.Id,100,5);
        
        Contact con = TestDataFactory.createContact(acc.Id);
    }
    
    public static testmethod void test_checkOpportunityStatus(){
        Test.startTest();
            List<Opportunity> oppList=[Select Id,StageName from Opportunity Limit 2];
            
            Opportunity oppObj = new Opportunity();
            oppObj.Id = oppList[0].Id;
            oppObj.Parent_Opportunity__c = oppList[1].Id;
            oppObj.Amount = 500;
            update oppObj;
            
            System.assertEquals(oppList[0].StageName,'Prospect');
            
            delete oppList[1];
        Test.stopTest();
    }
}