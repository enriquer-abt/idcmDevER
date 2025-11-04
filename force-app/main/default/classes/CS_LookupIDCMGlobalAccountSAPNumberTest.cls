/*
* Class Name:CS_LookupIDCMGlobalAccountSAPNumberTest
* Description: CS_LookupIDCMGlobalAccountSAPNumberTest is a Test class for CS_LookupIDCMGlobalAccountSAPNumber
* Created By: Geetha Katta
* Created Date: 7/15/2020
* Modified By : 
* Modified Date 
* User Story Number/s : ARID-4444
*/
@isTest
public class CS_LookupIDCMGlobalAccountSAPNumberTest {
     public static testMethod void testLookupIDCMGlobalAccountSAPNumber(){
     TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
         List<Account> acclist =new List<Account>();
          Account acc = new Account();
        acc.Name = 'Test EUR Account';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'EUR';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
        acc.Geography__c= 'EUR';
        acc.SAP_Number__c = '12345';
        acclist.add(acc);
        // Test account setup
         Account acc1 = new Account();
        acc1.Name = 'Test AUS Account';
        acc1.BillingPostalCode = '43245';
        acc1.Geography__c = 'AUS';
        acc1.BillingCity = 'Test City';
        acc1.BillingStreet = 'Test State';
        acc1.BillingState = 'Test State';
        acc1.BillingCountry = 'Angola';
        acc1.BillingPostalCode = '31234';
        acc.SAP_Number__c = '67890';
        acclist.add(acc1);
         insert acclist;
         //Test Pageref setup
       PageReference pageRef = Page.LookupIDCMGlobalAccountSAPNumber;
         Test.setCurrentPage(pageRef);
         //Test controller
         test.starttest();
     CS_LookupIDCMGlobalAccountSAPNumber sapnumbercontroller =new CS_LookupIDCMGlobalAccountSAPNumber();
        sapnumbercontroller.getAccFields();
        string searchaccountname = 'Test AUS Account';
        sapnumbercontroller.searchaccountname = 'Test AUS Account';
       sapnumbercontroller.getAccount();
       sapnumbercontroller.currentAccount();
       PageReference objPageRef = sapnumbercontroller.reset();
       test.stoptest();
       }
}