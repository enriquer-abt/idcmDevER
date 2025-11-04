/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 12-14-2022
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@istest
public class QuotelineTriggerHandlerTest {
    /*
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
        Product2 prodObj2 = TestDataFactory.createProduct2();
        prodObj.Material_Category__c='Capital';
        prodObj2.Material_Category__c='Reagent Test Kit';
        Update prodObj;
       Update prodObj2;
         PricebookEntry pbEntry = TestDataFactory.createPricebookEntry(prodObj.Id);
         OpportunityLineItem oliObj = TestDataFactory.createOpportunityLineItem(opp.Id, pbEntry.Id,100,5);
        
        Contact con = TestDataFactory.createContact(acc.Id);
        SBQQ__Quote__c quote = TestDataFactory.createQuote(opp);
        quote.Equipment_Acquisition_Type__c='Reagent Rental';
        update quote;
        SBQQ__QuoteLine__c quoteln = TestDataFactory.createQuoteline(quote,prodObj);
       // quoteln.Material_Category__c= 'capital';
        //quoteln.Material_Category__c= 'Initial Order BOM';
        
        
        SBQQ__QuoteLine__c quoteln2 = TestDataFactory.createQuoteline(quote,prodObj2);
        
    }
    
    public static testmethod void test_checkcpqutilization(){
        Test.startTest();
            List<SBQQ__QuoteLine__c> quotelnList=[Select Id,SBQQ__Quantity__c,SBQQ__Quote__r.CPQ_Utilization_Score__c from SBQQ__QuoteLine__c Limit 2];
            
            SBQQ__QuoteLine__c quotelnobj = new SBQQ__QuoteLine__c();
            quotelnobj.Id = quotelnList[0].Id;
         quotelnobj.SBQQ__Quantity__c=20;
            
            update quotelnobj;
            
            System.assertNotEquals(0, quotelnobj.SBQQ__Quote__r.CPQ_Utilization_Score__c);
            
        Test.stopTest();
    }*/
}