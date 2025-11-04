@isTest
public class ContentDocumentTriggerTest {
    // Utility method to create a test order
    private static Order createTestOrder() {
     		Account acc = new Account();
                 
        acc.Name = 'Test Account Ord';
        acc.BillingPostalCode = '432456';
        acc.Geography__c = 'EUR';
            acc.BillingCity = 'Test City';
            acc.BillingStreet = 'Test State';
            acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
        acc.EUR_Price_List__c = 'Standard Price Book';
        	acc.Geography__c= 'EUR';
            insert acc;
            
             Id afrIdOppRecordTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('EUR_Order').getRecordTypeId();
             Order ord = new Order();
            ord.RecordTypeId = afrIdOppRecordTypeId;
            ord.Name = 'test ord content';
            ord.AccountId = acc.id;
            ord.EffectiveDate = Date.today();
            ord.Status = 'Draft';
            insert ord;
        return ord;
        
    }

    // Utility method to create a test ContentDocument
    private static ContentDocument createTestContentDocument() {
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'TestDocument.txt',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        return [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];
    }

    // Utility method to link ContentDocument to an Order
    private static void linkDocumentToOrder(ContentDocument doc, Order order) {
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = order.Id,
            ContentDocumentId = doc.Id,
            ShareType = 'V'
        );
        insert cdl;
    }

    static testMethod void testContentDocumentTrigger() {
        Test.startTest();

        // Create test data
        Order testOrder = createTestOrder();
        ContentDocument testDocument = createTestContentDocument();
        linkDocumentToOrder(testDocument, testOrder);

        // Perform delete operation which should fire the trigger
        delete testDocument;

        // Add your assertions here to verify the functionality
        // Example:
        Order updatedOrder = [SELECT Trial_Receipt__c FROM Order WHERE Id = :testOrder.Id];
        System.assert(updatedOrder.Trial_Receipt__c == false, 'Trial Receipt should be updated to false.');

        Test.stopTest();
    }

    // You can add more test methods to cover different scenarios
}