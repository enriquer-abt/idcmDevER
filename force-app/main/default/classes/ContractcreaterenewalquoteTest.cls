@isTest
public class ContractcreaterenewalquoteTest {
    @testsetup
    static void setupTestData(){
        //Insert Account
         Account accRec = TestDataFactory.createAccount();
         Contact con = TestDataFactory.createContact(accRec.Id);
        
        
       // Insert Contract
        Date startDt= Date.today();
        Date endDt= Date.today().addDays(30);
        Contract conRec= new Contract();
        conRec.Name= 'Test Contract';
        conRec.AccountId= accRec.Id;
        conRec.ContractTerm=1;
        conRec.StartDate= startDt;
        insert conRec;
    }
    
    @isTest
    static void testRenewalQuote(){
        Test.startTest();
        Database.executeBatch(new Contractcreaterenewalquote(),1);
        string cronExpr= '0 0 * * * ?';
        string jobId= system.schedule('Renewal creation Batch Job', cronExpr, new Contractcreaterenewalquote());
        Test.stopTest();
    }
    

}