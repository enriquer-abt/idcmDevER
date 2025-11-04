@isTest(seeAllData = false)
public class ApprovalRequestsProductTgrHandlerTest {
    
    @testSetup
    public static void setupTest(){
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
        Product2 prod1 = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X1',
            JPN_Product_Name__c = 'test',
            isActive = true
        );
        insert prod1;
        Product2 prod2 = new Product2(
            Name = 'Product X',
             JPN_Product_Name__c = 'test',
            isActive = true
            
        );
        insert prod2;
        Product2 prod3 = new Product2(
            Name = 'Product X',
             JPN_Product_Name__c = 'test',
            ProductCode = '191000J',
            isActive = true
        );
        insert prod3;
         Product2 prod4 = new Product2(
            Name = 'Product X',
            JPN_Product_Name__c = 'test',
            ProductCode = 'NAT000J',
            isActive = true
        );
        insert prod4;
       Product2 prod5 = new Product2(
            Name = 'Product X',
            ProductCode = '41FK11',
            JPN_Product_Name__c = 'test',
            isActive = true
        );
        insert prod5;
        
        
         
          Product2 prod6 = new Product2(
            Name = 'Product X',
            ProductCode = '41FK10',
               JPN_Product_Name__c = 'test',
            isActive = true
        );
        insert prod6;
            
  
        
        Id pricebookId = Test.getStandardPricebookId();
         
        List<PricebookEntry> pbEntrystdlist = new List<PricebookEntry>();
        
        PricebookEntry pbEntrystd = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod1.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pbEntrystdlist.add(pbEntrystd);
            
        PricebookEntry pbEntryStd2 = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod2.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
         pbEntrystdlist.add(pbEntrystd2);
        PricebookEntry pbEntryStd3 = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod3.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
         pbEntrystdlist.add(pbEntrystd3);
         
        PricebookEntry pbEntryStd4 = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod4.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
         pbEntrystdlist.add(pbEntrystd4);
        
        PricebookEntry pbEntryStd5 = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod5.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
         pbEntrystdlist.add(pbEntrystd5);
        PricebookEntry pbEntryStd6 = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod6.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
         pbEntrystdlist.add(pbEntrystd6);
        
        insert pbEntrystdlist;
        
        Pricebook2 jpnPriceBook = new Pricebook2();
        jpnPriceBook.Name = 'Abbott Japan Pricebook';
        jpnPriceBook.IsActive = TRUE;
        insert jpnPriceBook;
        
        List<PricebookEntry> pdList = new List<PricebookEntry>();
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod1.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry);
        PricebookEntry pbEntry2 = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod2.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry2);
         PricebookEntry pbEntry3 = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod3.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry3);
        
         PricebookEntry pbEntry4 = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod4.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry4);
         
        PricebookEntry pbEntry5 = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod5.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry5);
        
        PricebookEntry pbEntry6 = new PricebookEntry(
            Pricebook2Id = jpnPriceBook.Id,
            Product2Id = prod6.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'JPY',
            IsActive = true
        );
        pdList.add(pbEntry6);
        insert pdList;
        
        Id customerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        
        Account acc = new Account();
        acc.Name = 'Test Account Sumanta';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'JPN';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'JPN';
        acc.BillingPostalCode = '200001';
        acc.RecordTypeId = customerAccountId;
        insert acc;
        
        Account wholeSaler = new Account();
        wholeSaler.Name = 'Test Wholesaler Sumanta';
        wholeSaler.BillingPostalCode = '43245';
        wholeSaler.Geography__c = 'JPN';
        wholeSaler.BillingCity = 'Test City';
        wholeSaler.BillingStreet = 'Test State';
        wholeSaler.BillingState = 'Test State';
        wholeSaler.BillingCountry = 'JPN';
        wholeSaler.BillingPostalCode = '200001';
        wholeSaler.Account_Type__c = 'Wholesaler';
        wholeSaler.Oroshi_Code__c = '950';
        wholeSaler.RecordTypeId = customerAccountId;
        insert wholeSaler;
        
        Id jpnIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('JPN_ID_Standard_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, jpnIdOppRecordTypeId);
        
        Id jpnSPRRecordTypeId = Schema.SObjectType.Approval_Requests__c.getRecordTypeInfosByDeveloperName().get('JPN_Special_Pricing_Request').getRecordTypeId();
        
        Approval_Requests__c sprRecord = new Approval_Requests__c();
        sprRecord.Customer_Name__c = acc.Id;
        sprRecord.Wholesaler__c = wholeSaler.Id;
        sprRecord.Opportunity_Name__c = opp.Id;
        insert sprRecord;
        
        
    }
    
     public static testmethod void testNoLineItemOrder(){
        test.startTest();
        List<Product2> prodList = new List<Product2>();
        prodList = [SELECT ID from Product2];
        Approval_Requests__c sprRecord = new Approval_Requests__c();
        sprRecord = [Select id from Approval_Requests__c Limit 1];
        Approval_Requests_Product__c apr = new Approval_Requests_Product__c();
        apr.Approval_Request__c = sprRecord.Id;
        list<Approval_Requests_Product__c> aprprodlist = new list<Approval_Requests_Product__c>();
         Approval_Requests_Product__c apr1 = new Approval_Requests_Product__c(
             Product__c = prodList[0].Id,
             Approval_Request__c = sprRecord.Id
            );
        aprprodlist.add(apr1);
        Approval_Requests_Product__c apr2 = new Approval_Requests_Product__c(
             Product__c = prodList[1].Id,
             Approval_Request__c = sprRecord.Id
            );
        aprprodlist.add(apr2);
     Approval_Requests_Product__c apr3 = new Approval_Requests_Product__c(
             Product__c = prodList[2].Id,
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
        aprprodlist.add(apr3);
      Approval_Requests_Product__c apr4 = new Approval_Requests_Product__c(
             Product__c = prodList[2].Id,
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
        aprprodlist.add(apr4);
      Approval_Requests_Product__c apr5 = new Approval_Requests_Product__c(
             Product__c = prodList[2].Id,
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
           aprprodlist.add(apr5);
     Approval_Requests_Product__c apr7 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 3 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
        aprprodlist.add(apr7);
    Approval_Requests_Product__c apr8 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 3 Units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
        aprprodlist.add(apr8);
   Approval_Requests_Product__c apr9 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 3 Units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
        aprprodlist.add(apr9);
  Approval_Requests_Product__c apr10 = new Approval_Requests_Product__c(
             Product__c = prodList[4].Id,
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
        aprprodlist.add(apr10);
 Approval_Requests_Product__c apr11 = new Approval_Requests_Product__c(
             Product__c = prodList[5].Id,
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
        
           aprprodlist.add(apr11);
 Approval_Requests_Product__c apr12 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN bulk Order 11+',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
         aprprodlist.add(apr12);
  Approval_Requests_Product__c apr13 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN 2nd Instr',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
         aprprodlist.add(apr13);
  Approval_Requests_Product__c apr14 = new Approval_Requests_Product__c(
             Product__c = prodList[5].Id,
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
         aprprodlist.add(apr14);
 Approval_Requests_Product__c apr15 = new Approval_Requests_Product__c(
             Product__c = prodList[5].Id,
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
        aprprodlist.add(apr15);
         Approval_Requests_Product__c apr16 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN bulk Order 11+',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
         aprprodlist.add(apr16);
         Approval_Requests_Product__c apr17 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN bulk Order 11+',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
         aprprodlist.add(apr17);
       Approval_Requests_Product__c apr18 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN 2nd Instr',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
         aprprodlist.add(apr18);
    Approval_Requests_Product__c apr19 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN 2nd Instr',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
         aprprodlist.add(apr19);
        Approval_Requests_Product__c apr20 = new Approval_Requests_Product__c(
             Product__c = prodList[4].Id,
             Select_Campaign__c = 'IDN bulk Order 11+',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr20);
          Approval_Requests_Product__c apr21 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 4 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr21);
           Approval_Requests_Product__c apr22 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 5 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr22);
            Approval_Requests_Product__c apr23 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 6 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr23);
          Approval_Requests_Product__c apr24 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 7 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr24);
          Approval_Requests_Product__c apr25 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 8 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr25);
         Approval_Requests_Product__c apr26 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 9 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr26);
          Approval_Requests_Product__c apr27 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 10 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr27);
          Approval_Requests_Product__c apr28 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 4 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr28);
           Approval_Requests_Product__c apr29 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 5 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr29);
            Approval_Requests_Product__c apr30 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 6 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr30);
          Approval_Requests_Product__c apr31 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 7 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr31);
          Approval_Requests_Product__c apr32 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 8 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr32);
         Approval_Requests_Product__c apr33 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 9 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr33);
          Approval_Requests_Product__c apr34 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 2 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr34);
           Approval_Requests_Product__c apr35 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 2 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr35);
         Approval_Requests_Product__c apr36 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 2 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr36);
          Approval_Requests_Product__c apr37 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 4 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
         aprprodlist.add(apr37);
          Approval_Requests_Product__c apr38 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 5 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr38);
            Approval_Requests_Product__c apr39 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 6 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr39);
          Approval_Requests_Product__c apr40 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 7 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr40);
          Approval_Requests_Product__c apr41 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 8 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr41);
         Approval_Requests_Product__c apr42 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 9 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr42);
          Approval_Requests_Product__c apr43 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = 'IDN New bulk Order 10 Units',
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr43);
         Approval_Requests_Product__c apr44 = new Approval_Requests_Product__c(
             Product__c = prodList[4].Id,
             Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr44);
          Approval_Requests_Product__c apr45 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New order 1 unit',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr45);
          Approval_Requests_Product__c apr46 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New order 1 unit',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr46);
          Approval_Requests_Product__c apr47 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New order 1 unit',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr47);
          Approval_Requests_Product__c apr48 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 2 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr48);
          Approval_Requests_Product__c apr49 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 2 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr49);
          Approval_Requests_Product__c apr50 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 2 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr50);
          Approval_Requests_Product__c apr51 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 3 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr51);
          Approval_Requests_Product__c apr52 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 3 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr52);
          Approval_Requests_Product__c apr53 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 3 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr53);
          Approval_Requests_Product__c apr54 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 4 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr54);
          Approval_Requests_Product__c apr55 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 4 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr55);
          Approval_Requests_Product__c apr56 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 4 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr56);
          Approval_Requests_Product__c apr57 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 5 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr57);
          Approval_Requests_Product__c apr58 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 5 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr58);
          Approval_Requests_Product__c apr59 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 5 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr59);
          Approval_Requests_Product__c apr60 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 6 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr60);
          Approval_Requests_Product__c apr61 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 6 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr61);
          Approval_Requests_Product__c apr62 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 6 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr62);
          Approval_Requests_Product__c apr63 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 7 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr63);
          Approval_Requests_Product__c apr64 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 7 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr64);
          Approval_Requests_Product__c apr65 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 7 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr65);
          Approval_Requests_Product__c apr66 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 8 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr66);
          Approval_Requests_Product__c apr67 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 8 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr67);
          Approval_Requests_Product__c apr68 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 8 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr68);
          Approval_Requests_Product__c apr69 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 9 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr69);
          Approval_Requests_Product__c apr70 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 9 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr70);
          Approval_Requests_Product__c apr71 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 9 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr71);
          Approval_Requests_Product__c apr72 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 10 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 1'
            );
          aprprodlist.add(apr72);
          Approval_Requests_Product__c apr73 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 10 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 2'
            );
          aprprodlist.add(apr73);
          Approval_Requests_Product__c apr74 = new Approval_Requests_Product__c(
             Product__c = prodList[3].Id,
             Select_Campaign__c = '1st Anniv. IDN New bulk order 10 units',
            Approval_Request__c = sprRecord.Id,
             Tier__c = 'Tier 3'
            );
          aprprodlist.add(apr74);
        try{
            insert aprprodlist;
            

        } catch (Exception e){
            
        }
       Approval_Requests_Product__c aprRecord = [Select id from Approval_Requests_Product__c where Product__c = :prodList[3].Id and Tier__c = 'Tier 1' and  Select_Campaign__c = 'IDN New bulk Order 10 Units'];
       system.debug('@@@'+aprRecord);
          try{
            aprrecord.Tier__c = 'Tier 2';
            update aprrecord;
            } catch (Exception e){
            
        }
        
        
        test.stopTest();
    }
}