@isTest
public class ContractCreateRenewalQuoteBatchTest {
    @testsetup
    public static void setupTestData(){
        //Insert Account
         Account accRec = TestDataFactory.createAccount();
         Contact con = TestDataFactory.createContact(accRec.Id);
         
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(accRec.Id, afrIdOppRecordTypeId);
        opp.CurrencyIsoCode = 'EUR';
        Update opp;
        
        SBQQ__Quote__c quote = TestDataFactory.createQuote(opp);
        
       // Insert Contract
        Date startDt= Date.today();
        Date endDt= Date.today().addDays(30);
        Contract conRec= new Contract();
        conRec.Name= 'Test Contract';
        conRec.AccountId= accRec.Id;
        conRec.ContractTerm=1;
        conRec.StartDate= startDt;
        conRec.EndDate= endDt;
        conRec.SBQQ__Quote__c = quote.id;
        conRec.SBQQ__RenewalForecast__c = false;
        conRec.SBQQ__RenewalQuoted__c = false;
        conRec.Co_term_w_Reference_Agreement__c = 'No';
        insert conRec;
        
        conRec.Status = 'Activated';
        update conRec;
    }
    
   
    public static testMethod void testRenewalQuote(){        
                      
        Test.startTest();
        ContractCreateRenewalQuoteBatch newBatch = new ContractCreateRenewalQuoteBatch();  
        Database.executeBatch(new ContractCreateRenewalQuoteBatch(),1);
        string cronExpr= '0 0 23 * * ?';
        string jobId= system.schedule('Renewal creation Batch Job', cronExpr, new ContractCreateRenewalQuoteBatchScheduler());
        Database.QueryLocator ql = newBatch.start(null);
        Id job = Database.executeBatch(newBatch,5);
        Test.stopTest();
        
    }
}