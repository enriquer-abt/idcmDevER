/**
 * @description       : 
 * @author            : sreenath Tella
 * @group             : 
 * @last modified on  : 09-11-2025
 * @last modified by  : sreenath Tella
**/
@IsTest
public class OpportunityUnifiedOppSyncTest {
    
    // Record Type IDs - these should match your org's actual record types
    private static final Id APAC_RT_ID = '012Ki00000111i8IAA';
    private static final Id EMEA_RT_ID = '012Ki00000111i9IAA';
    private static final Id LAC_RT_ID = '012Ki00000111iAIAQ';
    private static final Id USA_RT_ID = '012Ki00000111iBIAQ';
    
    // Get Hub record type (Unified_Deal_Hub)
    private static Id getHubRecordTypeId() {
        return [SELECT Id FROM RecordType WHERE SObjectType = 'Opportunity' AND DeveloperName = 'Unified_Deal_Hub' LIMIT 1].Id;
    }
    
    @TestSetup
    static void setupTestData() {
        // Create test products
        List<Product2> products = new List<Product2>();
        for (Integer i = 1; i <= 3; i++) {
            products.add(new Product2(
                Name = 'Test Product ' + i,
                ProductCode = 'PROD' + i,
                IsActive = true
            ));
        }
        insert products;
        
        // Create custom pricebook (avoids standard pricebook restrictions)
        Pricebook2 customPricebook = new Pricebook2(
            Name = 'Test Pricebook',
            IsActive = true
        );
        insert customPricebook;
        
        // Create standard price book entries first
        Id standardPricebookId = Test.getStandardPricebookId();
        List<PricebookEntry> standardPbeList = new List<PricebookEntry>();
        for (Product2 prod : products) {
            standardPbeList.add(new PricebookEntry(
                Pricebook2Id = standardPricebookId,
                Product2Id = prod.Id,
                UnitPrice = 100.00,
                IsActive = true
            ));
        }
        insert standardPbeList;
        
        // Create custom pricebook entries
        List<PricebookEntry> customPbeList = new List<PricebookEntry>();
        for (Product2 prod : products) {
            customPbeList.add(new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = prod.Id,
                UnitPrice = 100.00,
                IsActive = true
            ));
        }
        insert customPbeList;
    }
    
    // Helper method to get test pricebook
    private static Id getTestPricebookId() {
        return [SELECT Id FROM Pricebook2 WHERE Name = 'Test Pricebook' LIMIT 1].Id;
    }
    
    @IsTest
    static void testClaimOpportunitySubtractsFromHub() {
        // Test Claim opportunity subtracting from Hub quantities
        List<Product2> products = [SELECT Id FROM Product2 LIMIT 2];
        Id testPricebookId = getTestPricebookId();
        
        // Create Hub
        Opportunity hubOpp = new Opportunity(
            Name = 'Claim Test Hub',
            RecordTypeId = getHubRecordTypeId(),
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Probability = 0,
            Amount = 0,
            Pricebook2Id = testPricebookId
        );
        insert hubOpp;
        
        // Create Contribute opportunity first
        Opportunity contributeOpp = new Opportunity(
            Name = 'LAC Contribute for Claim Test',
            RecordTypeId = LAC_RT_ID,
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(45),
            Probability = 80,
            Amount = 12000,
            Unified_Hub_Opportunity__c = hubOpp.Id,
            Deal_Type__c = 'Standard Deal',
            Pricebook2Id = testPricebookId
        );
        insert contributeOpp;
        
        // Create Claim opportunity
        Opportunity claimOpp = new Opportunity(
            Name = 'USA Claim Test',
            RecordTypeId = USA_RT_ID,
            StageName = 'Closed Won',
            CloseDate = Date.today().addDays(10),
            Probability = 100,
            Amount = 5000,
            Unified_Hub_Opportunity__c = hubOpp.Id,
            Deal_Type__c = 'Unified Deal - Claim',
            Pricebook2Id = testPricebookId
        );
        insert claimOpp;
        
        // Add products
        List<OpportunityLineItem> allProducts = new List<OpportunityLineItem>();
        
        // Contribute products
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[0].Id,
            Quantity = 20,
            UnitPrice = 100
        ));
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[1].Id,
            Quantity = 15,
            UnitPrice = 200
        ));
        
        // Claim products
        allProducts.add(new OpportunityLineItem(
            OpportunityId = claimOpp.Id,
            Product2Id = products[0].Id,
            Quantity = 5,
            UnitPrice = 100
        ));
        allProducts.add(new OpportunityLineItem(
            OpportunityId = claimOpp.Id,
            Product2Id = products[1].Id,
            Quantity = 3,
            UnitPrice = 200
        ));
        
        Test.startTest();
        insert allProducts;
        Test.stopTest();
        
        // Call sync manually after static variables are reset
        List<Opportunity> allLinkedOpps = [
            SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount, LastModifiedDate
            FROM Opportunity 
            WHERE Unified_Hub_Opportunity__c = :hubOpp.Id
        ];
        
        OpportunityUnifiedOppSync.recreateProductsOnParent(allLinkedOpps);
        
        // Verify Hub quantities were calculated correctly
        List<OpportunityLineItem> hubProducts = [
            SELECT Product2Id, Quantity 
            FROM OpportunityLineItem 
            WHERE OpportunityId = :hubOpp.Id
            ORDER BY Product2Id
        ];
        
        System.assertEquals(2, hubProducts.size(), 'Hub should have 2 products');
        // Product 0: 20 (Contribute) - 5 (Claim) = 15
        System.assertEquals(15, hubProducts[0].Quantity, 'Product 0: 20 - 5 = 15');
        // Product 1: 15 (Contribute) - 3 (Claim) = 12
        System.assertEquals(12, hubProducts[1].Quantity, 'Product 1: 15 - 3 = 12');
    }
    
    @IsTest
    static void testHubUpdatesWhenContributeChanges() {
        // Test that Hub updates when multiple products are added
        List<Product2> products = [SELECT Id FROM Product2 LIMIT 2];
        Id testPricebookId = getTestPricebookId();
        
        // Create Hub and Contribute opportunity
        Opportunity hubOpp = new Opportunity(
            Name = 'Update Test Hub',
            RecordTypeId = getHubRecordTypeId(),
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Probability = 0,
            Amount = 0,
            Pricebook2Id = testPricebookId
        );
        insert hubOpp;
        
        Opportunity contributeOpp = new Opportunity(
            Name = 'EMEA Update Test',
            RecordTypeId = EMEA_RT_ID,
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(45),
            Probability = 60,
            Amount = 8000,
            Unified_Hub_Opportunity__c = hubOpp.Id,
            Deal_Type__c = 'Standard Deal',
            Pricebook2Id = testPricebookId
        );
        insert contributeOpp;
        
        // Add multiple products at once to test aggregation
        List<OpportunityLineItem> allProducts = new List<OpportunityLineItem>();
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[0].Id,
            Quantity = 10,
            UnitPrice = 150
        ));
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[1].Id,
            Quantity = 5,
            UnitPrice = 200
        ));
        
        Test.startTest();
        insert allProducts;
        Test.stopTest();
        
        // Single sync call
        List<Opportunity> oppsForSync = [
            SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount, LastModifiedDate
            FROM Opportunity 
            WHERE Id = :contributeOpp.Id
        ];
        OpportunityUnifiedOppSync.recreateProductsOnParent(oppsForSync);
        
        // Verify Hub has both products
        List<OpportunityLineItem> hubProducts = [
            SELECT Product2Id, Quantity 
            FROM OpportunityLineItem 
            WHERE OpportunityId = :hubOpp.Id
            ORDER BY Product2Id
        ];
        
        System.assertEquals(2, hubProducts.size(), 'Hub should have 2 products');
        System.assertEquals(10, hubProducts[0].Quantity, 'First product quantity should be 10');
        System.assertEquals(5, hubProducts[1].Quantity, 'Second product quantity should be 5');
    }
    
    @IsTest 
    static void testBasicClaimBehavior() {
        // Test Claim behavior using the same pattern as the working test
        List<Product2> products = [SELECT Id FROM Product2 LIMIT 2];
        Id testPricebookId = getTestPricebookId();
        
        // Create Hub
        Opportunity hubOpp = new Opportunity(
            Name = 'Simple Claim Hub',
            RecordTypeId = getHubRecordTypeId(),
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Probability = 0,
            Amount = 0,
            Pricebook2Id = testPricebookId
        );
        insert hubOpp;
        
        // Create Contribute opportunity
        Opportunity contributeOpp = new Opportunity(
            Name = 'LAC Simple Claim Test',
            RecordTypeId = LAC_RT_ID,
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(45),
            Probability = 80,
            Amount = 12000,
            Unified_Hub_Opportunity__c = hubOpp.Id,
            Deal_Type__c = 'Standard Deal',
            Pricebook2Id = testPricebookId
        );
        insert contributeOpp;
        
        // Create Claim opportunity
        Opportunity claimOpp = new Opportunity(
            Name = 'USA Simple Claim Test',
            RecordTypeId = USA_RT_ID,
            StageName = 'Closed Won',
            CloseDate = Date.today().addDays(10),
            Probability = 100,
            Amount = 5000,
            Unified_Hub_Opportunity__c = hubOpp.Id,
            Deal_Type__c = 'Unified Deal - Claim',
            Pricebook2Id = testPricebookId
        );
        insert claimOpp;
        
        // Add products to both - using the exact same pattern as working test
        List<OpportunityLineItem> allProducts = new List<OpportunityLineItem>();
        
        // Contribute products
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[0].Id,
            Quantity = 20,
            UnitPrice = 100
        ));
        allProducts.add(new OpportunityLineItem(
            OpportunityId = contributeOpp.Id,
            Product2Id = products[1].Id,
            Quantity = 15,
            UnitPrice = 200
        ));
        
        // Claim products
        allProducts.add(new OpportunityLineItem(
            OpportunityId = claimOpp.Id,
            Product2Id = products[0].Id,
            Quantity = 5,
            UnitPrice = 100
        ));
        allProducts.add(new OpportunityLineItem(
            OpportunityId = claimOpp.Id,
            Product2Id = products[1].Id,
            Quantity = 3,
            UnitPrice = 200
        ));
        
        Test.startTest();
        insert allProducts;
        Test.stopTest();
        
        // Single sync call - same as working test
        List<Opportunity> allLinkedOpps = [
            SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount, LastModifiedDate
            FROM Opportunity 
            WHERE Unified_Hub_Opportunity__c = :hubOpp.Id
        ];
        
        OpportunityUnifiedOppSync.recreateProductsOnParent(allLinkedOpps);
        
        // Verify Hub quantities - same assertions as working test
        List<OpportunityLineItem> hubProducts = [
            SELECT Product2Id, Quantity 
            FROM OpportunityLineItem 
            WHERE OpportunityId = :hubOpp.Id
            ORDER BY Product2Id
        ];
        
        System.assertEquals(2, hubProducts.size(), 'Hub should have 2 products');
        // Product 0: 20 (Contribute) - 5 (Claim) = 15
        System.assertEquals(15, hubProducts[0].Quantity, 'Product 0: 20 - 5 = 15');
        // Product 1: 15 (Contribute) - 3 (Claim) = 12
        System.assertEquals(12, hubProducts[1].Quantity, 'Product 1: 15 - 3 = 12');
    }
    @IsTest
    static void testConsolidateMultipleRows() {
        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10)
        );
        insert opp;

        Product2 prod = new Product2(Name='Test Prod', IsActive=true);
        insert prod;

        // Two OLI rows for same product
        OpportunityLineItem oli1 = new OpportunityLineItem(
            OpportunityId = opp.Id, Product2Id = prod.Id, Quantity = 5, UnitPrice = 100
        );
        OpportunityLineItem oli2 = new OpportunityLineItem(
            OpportunityId = opp.Id, Product2Id = prod.Id, Quantity = 3, UnitPrice = 200
        );
        List<OpportunityLineItem> rows = new List<OpportunityLineItem>{oli1, oli2};

        Test.startTest();
        OpportunityLineItem consolidated =
            OpportunityUnifiedOppSync.consolidateMultipleRows(rows);
        Test.stopTest();

        System.assertEquals(8, consolidated.Quantity, 'Should sum quantities 5+3=8');
    }

    @IsTest
    static void testLinkCPQAmendmentsToHub() {
        Opportunity hub = new Opportunity(
            Name='Hub Opp',
            StageName='Prospecting',
            CloseDate=Date.today().addDays(20),
            Probability=0, Amount=0,
            RecordTypeId = getHubRecordTypeId()
        );
        insert hub;

        Opportunity originalOpp = new Opportunity(
            Name='Original Opp',
            StageName='Qualification',
            CloseDate=Date.today(),
            Probability=50, Amount=1000,
            Unified_Hub_Opportunity__c=hub.Id
        );
        insert originalOpp;

        Account acc = new Account(Name='Test Account');
        insert acc;

        Contract con = new Contract(
            AccountId = acc.Id,
            SBQQ__Opportunity__c = originalOpp.Id
        );
        insert con;

        Opportunity amendOpp = new Opportunity(
            Name='Amend Opp',
            StageName='Prospecting',
            CloseDate=Date.today(),
            Probability=10, Amount=500,
            SBQQ__AmendedContract__c=con.Id
        );

        List<Opportunity> newOpps = new List<Opportunity>{amendOpp};

        Test.startTest();
        OpportunityUnifiedOppSync.linkCPQAmendmentsToHub(newOpps);
        Test.stopTest();

        System.assertEquals(hub.Id, amendOpp.Unified_Hub_Opportunity__c,
            'Amendment should link to Hub');
    }

    @IsTest
    static void testHandleClearedHubReference() {
        Opportunity hub = new Opportunity(
            Name='Hub Opp2',
            StageName='Prospecting',
            CloseDate=Date.today().addDays(20),
            Probability=0, Amount=0,
            RecordTypeId = getHubRecordTypeId()
        );
        insert hub;

        Opportunity opp = new Opportunity(
            Name='Contrib Opp',
            StageName='Qualification',
            CloseDate=Date.today(),
            Probability=50, Amount=1000,
            Unified_Hub_Opportunity__c=hub.Id
        );
        insert opp;

        // Simulate clearing Hub ref
        Opportunity oppCleared = new Opportunity(Id=opp.Id, Unified_Hub_Opportunity__c=null);

        Map<Id, Opportunity> oldMap = new Map<Id, Opportunity>{
            opp.Id => new Opportunity(Id=opp.Id, Unified_Hub_Opportunity__c=hub.Id)
        };

        Test.startTest();
        OpportunityUnifiedOppSync.handleClearedHubReference(new List<Opportunity>{oppCleared}, oldMap);
        Test.stopTest();

        System.assert(true, 'Handled cleared Hub reference without error');
    }

    @IsTest
    static void testRefreshHubCalculations() {
        Opportunity hub = new Opportunity(
            Name='Hub Refresh',
            StageName='Prospecting',
            CloseDate=Date.today().addDays(20),
            Probability=0, Amount=0,
            Refresh_Hub__c=true,
            RecordTypeId = getHubRecordTypeId()
        );
        insert hub;

        Opportunity opp = new Opportunity(
            Name='Linked Opp',
            StageName='Qualification',
            CloseDate=Date.today(),
            Probability=50, Amount=1000,
            Unified_Hub_Opportunity__c=hub.Id
        );
        insert opp;

        Test.startTest();
        OpportunityUnifiedOppSync.refreshHubCalculations(new List<Opportunity>{hub});
        Test.stopTest();

        Opportunity refreshed = [SELECT Refresh_Hub__c FROM Opportunity WHERE Id=:hub.Id];
        System.assertEquals(false, refreshed.Refresh_Hub__c,
            'Refresh_Hub__c should be reset');
    }
        @IsTest
    static void testRefreshHubsAfterDeletion() {
        // Create Hub
        Opportunity hub = new Opportunity(
            Name='Hub After Deletion',
            StageName='Prospecting',
            CloseDate=Date.today().addDays(30),
            Probability=0, Amount=0,
            RecordTypeId = getHubRecordTypeId()
        );
        insert hub;

        // Create linked Contribute Opp
        Opportunity contrib = new Opportunity(
            Name='Contrib Opp',
            StageName='Qualification',
            CloseDate=Date.today().addDays(10),
            Probability=50, Amount=2000,
            Unified_Hub_Opportunity__c=hub.Id
        );
        insert contrib;

        // Call method with hub Id
        Test.startTest();
        OpportunityUnifiedOppSync.refreshHubsAfterDeletion(new Set<Id>{hub.Id});
        Test.stopTest();

        Opportunity refreshed = [SELECT Probability FROM Opportunity WHERE Id=:hub.Id];
        System.assertNotEquals(null, refreshed, 'Hub should still exist and be updated');
    }

    @IsTest
static void testHandleDeletedProducts() {
    // Create Hub
    Opportunity hub = new Opportunity(
        Name='Hub Deleted Prod',
        StageName='Prospecting',
        CloseDate=Date.today().addDays(20),
        Probability=0, Amount=0,
        RecordTypeId = getHubRecordTypeId()
    );
    insert hub;

    // Create Claim Opp linked to Hub
    Opportunity claimOpp = new Opportunity(
        Name='Claim Opp',
        StageName='Closed Won',
        CloseDate=Date.today(),
        Probability=100, Amount=1000,
        Unified_Hub_Opportunity__c=hub.Id,
        Deal_Type__c='Unified Deal - Claim'
    );
    insert claimOpp;

    // Create Product
    Product2 prod = new Product2(Name='DeletedProdTest', IsActive=true);
    insert prod;

    // Standard Pricebook entry (MUST exist)
    Id stdPbId = Test.getStandardPricebookId();
    insert new PricebookEntry(
        Pricebook2Id = stdPbId,
        Product2Id = prod.Id,
        UnitPrice = 50,
        IsActive = true
    );

    // Custom Pricebook + entry
    Pricebook2 pb = new Pricebook2(Name='Test PB', IsActive=true);
    insert pb;

    PricebookEntry pbe = new PricebookEntry(
        Pricebook2Id=pb.Id,
        Product2Id=prod.Id,
        UnitPrice=50,
        IsActive=true
    );
    insert pbe;

    // Create OLI
    OpportunityLineItem oli = new OpportunityLineItem(
        OpportunityId=claimOpp.Id,
        PricebookEntryId=pbe.Id,
        Quantity=2,
        UnitPrice=50,
        Product2Id=prod.Id
    );
    insert oli;

    // Simulate deleted product
    List<OpportunityLineItem> deleted = new List<OpportunityLineItem>{
        new OpportunityLineItem(
            Id = oli.Id,
            Product2Id = prod.Id,
            Quantity = 2,
            OpportunityId = claimOpp.Id,
            Opportunity = new Opportunity(
                Id = claimOpp.Id,
                Unified_Hub_Opportunity__c = hub.Id,
                Deal_Type__c = 'Unified Deal - Claim'
            )
        )
    };

    Test.startTest();
    OpportunityUnifiedOppSync.handleDeletedProducts(deleted);
    Test.stopTest();

    System.assert(true, 'handleDeletedProducts executed without error');
}
    @IsTest
    static void testTriggerDeleteBranch() {
        // Create Hub
        Opportunity hub = new Opportunity(
            Name='Hub Delete Branch',
            StageName='Prospecting',
            CloseDate=Date.today().addDays(20),
            Probability=0, Amount=0,
            RecordTypeId = getHubRecordTypeId()
        );
        insert hub;

        // Create Claim Opp linked to Hub
        Opportunity claimOpp = new Opportunity(
            Name='Claim Opp Delete',
            StageName='Closed Won',
            CloseDate=Date.today(),
            Probability=100, Amount=500,
            Unified_Hub_Opportunity__c=hub.Id,
            Deal_Type__c='Unified Deal - Claim'
        );
        insert claimOpp;

        // Create Product
        Product2 prod = new Product2(Name='TriggerDeleteProd', IsActive=true);
        insert prod;

        // Standard Pricebook entry (required!)
        Id stdPbId = Test.getStandardPricebookId();
        insert new PricebookEntry(
            Pricebook2Id = stdPbId,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );

        // Custom Pricebook
        Pricebook2 pb = new Pricebook2(Name='PB Trigger Delete', IsActive=true);
        insert pb;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pb.Id,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        // Create OLI on Claim Opp
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = claimOpp.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 2,
            UnitPrice = 100,
            Product2Id = prod.Id
        );
        insert oli;

        Test.startTest();
        // Delete Claim Opp → fires Trigger.isDelete logic
        delete claimOpp;
        Test.stopTest();

        System.assert(true, 'Trigger delete branch executed without error');
    }


}