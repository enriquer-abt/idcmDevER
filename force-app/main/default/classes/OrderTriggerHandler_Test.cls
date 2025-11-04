@isTest
public class OrderTriggerHandler_Test {

        static testMethod void testMethod1(){
        Test.StartTest();
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
     		Account acc = new Account();
                    Product2 prod = TestDataFactory.createProduct2();
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
                 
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
            
        	Contact con = TestDataFactory.createContact(acc.id);
             Id afrIdOppRecordTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('EUR_Order').getRecordTypeId();
             Order ord = new Order();
            ord.RecordTypeId = afrIdOppRecordTypeId;
            ord.Name = 'test ord';
            ord.AccountId = acc.id;
            ord.EffectiveDate = Date.today();
            ord.Status = 'Draft';
            insert ord;
        Test.stopTest();
        }
}