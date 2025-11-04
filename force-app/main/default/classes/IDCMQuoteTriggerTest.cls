@isTest
public class IDCMQuoteTriggerTest {
    public static testMethod void validateQuoteTriggerSetup(){
        Account a = TestDataFactory.createUSAAccount();
        Id oppRecordTypeId = [SELECT Id,Name from RecordType WHERE sObjectType='Opportunity' AND Name = 'USA ID Opportunity'][0].Id;
        Opportunity opp = TestDataFactory.createOpportunity(a.Id, oppRecordTypeId);
        //SBQQ__Quote__c quote = TestDataFactory.createQuote(opp);
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.Equipment_Acquisition_Type__c = 'Reagent Rental';
        quote.SBQQ__Opportunity2__c =opp.id;
        id pricebookId = Test.getStandardPricebookId();
        quote.SBQQ__PriceBook__c =pricebookId;
        quote.CONTRACT_ATTACHED__c = false;
        quote.SBQQ__Status__c = 'Approved';
        quote.Sales_User_Segment__c = 'ID';
        quote.Commitment_Structure__c = 'Annual Volume per Assay';
        insert quote;
        
        
        dsfs__DocuSign_Status__c ds1 = new dsfs__DocuSign_Status__c(dsfs__DocuSign_Envelope_ID__c = 'xyz3', 
                                                                    dsfs__Envelope_Status__c = 'Sent',
                                                                    dsfs__Opportunity__c  = opp.Id,
                                                                    Quote_Lookup__c = quote.Id);
        insert ds1;
        
        dsfs__DocuSign_Status__c ds2 = new dsfs__DocuSign_Status__c(dsfs__DocuSign_Envelope_ID__c = 'abc3', 
                                                                    dsfs__Envelope_Status__c = 'Sent',
                                                                    dsfs__Opportunity__c  = opp.Id,
                                                                    Quote_Lookup__c = quote.Id);
        insert ds2;
        
        // update Contract Attached to true so that apex trigger functions and executes one callout per envelope that is not signed
        Test.setMock(HttpCalloutMock.class, new SnowbeardMock());
        Test.startTest();
        quote.CONTRACT_ATTACHED__c = true;
        update quote;
        Test.stopTest();
    }
}