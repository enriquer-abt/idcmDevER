@isTest
public class CloneOrderProductsController_Test {
    public static testMethod void testClone(){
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
        
        Contact con = TestDataFactory.createContact(acc.id);
        Id afrIdOppRecordTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('EUR_Order').getRecordTypeId();
        Order ord = new Order();
        ord.RecordTypeId = afrIdOppRecordTypeId;
        ord.Pricebook2Id = Test.getStandardPricebookId();
        ord.Name = 'test ord';
        ord.AccountId = acc.id;
        ord.EffectiveDate = Date.today();
        ord.Status = 'Draft';
        ord.currencyISocode = 'EUR';
        insert ord;
        
        OrderItem oi = new OrderItem(OrderId=ord.Id,Product2Id=prod.Id,UnitPrice=20,PriceBookEntryId=pbe.Id,Quantity=2);
        insert oi;
        
        Order objOrder = ord.clone(false,true,false,false);
        CloneOrderProductsController.cloneOrderWithProducts(ord.Id, objOrder);
    }
}