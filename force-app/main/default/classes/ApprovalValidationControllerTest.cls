@isTest(seeAllData=false)
public class ApprovalValidationControllerTest {
	
    @testSetup
    public static void setupTest(){
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
        
        Product2 prod = TestDataFactory.createProduct2();
        prod.JPN_Product_Name__c = 'Japan Product';
        Update prod;
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
        
        Id customerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        
        Account acc = new Account();
        acc.Name = 'Test Account';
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
        wholeSaler.Name = 'Test Wholesaler';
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
        
        Id jpnOrderRecordTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('JPN_Order').getRecordTypeId();
        
        Order ord = new Order();
        ord.RecordTypeId = jpnOrderRecordTypeId;
        ord.Name = 'test ord';
        ord.AccountId = acc.id;
        ord.EffectiveDate = Date.today();
        ord.Status = 'Not Submitted';
        ord.Pricebook2Id = pbe.Pricebook2Id;
        ord.CurrencyIsoCode = 'EUR';
        insert ord;
        
        Id jpnSPRRecordTypeId = Schema.SObjectType.Approval_Requests__c.getRecordTypeInfosByDeveloperName().get('JPN_Special_Pricing_Request').getRecordTypeId();
        
        Approval_Requests__c sprRecord = new Approval_Requests__c();
        sprRecord.Customer_Name__c = acc.Id;
        sprRecord.Wholesaler__c = wholeSaler.Id;
        sprRecord.Opportunity_Name__c = opp.Id;
        insert sprRecord;
        
    }
    
    public static testmethod void testNoRecordId(){
        test.startTest();
        ApprovalValidationController.validateRequest(null);
        test.stopTest();
    }
    
    public static testmethod void testNoLineItemOrder(){
        test.startTest();
        Order ord = [Select Id from Order limit 1];
        ApprovalValidationController.validateRequest(String.valueOf(ord.Id));
        test.stopTest();
    }
    
    public static testmethod void testNoLineItemSPR(){
        test.startTest();
        Approval_Requests__c spr = [Select Id from Approval_Requests__c limit 1];
        ApprovalValidationController.validateRequest(String.valueOf(spr.Id));
        test.stopTest();
    }
    
    public static testmethod void testSubmitOrder(){
        test.startTest();
        Product2 prod = TestDataFactory.createProduct2();
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
        System.debug('+++++++++++pbe:'+pbe);
        Order ord = [Select Id from Order limit 1];
        OrderItem orderProduct = new OrderItem();
        orderProduct.OrderId = ord.Id;
        orderProduct.PricebookEntryId = pbe.Id;
        orderProduct.Quantity = 5;
        orderProduct.UnitPrice = 120.0;
        insert orderProduct;
        ApprovalValidationController.validateRequest(String.valueOf(ord.Id));
        ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
        wrapper.objName = 'Order';
        wrapper.orderRecord = ord;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper), 'Demo');
        test.stopTest();
    }
    
    public static testmethod void testApprovedOrder(){
        test.startTest();
        Product2 prod = TestDataFactory.createProduct2();
        PricebookEntry pbe = TestDataFactory.createPricebookEntry(prod.id);
        System.debug('+++++++++++pbe:'+pbe);
        Order ord = [Select Id from Order limit 1];
        OrderItem orderProduct = new OrderItem();
        orderProduct.OrderId = ord.Id;
        orderProduct.PricebookEntryId = pbe.Id;
        orderProduct.Quantity = 5;
        orderProduct.UnitPrice = 120.0;
        insert orderProduct;
        ApprovalValidationController.validateRequest(String.valueOf(ord.Id));
        ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
        wrapper.objName = 'Order';
        wrapper.orderRecord = ord;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper), 'Demo');
        ApprovalValidationController.validateRequest(String.valueOf(ord.Id));
        ord.Status = 'Approved';
        update ord;
        ApprovalValidationController.validateRequest(String.valueOf(ord.Id));
        ApprovalValidationWrapper wrapper1 = new ApprovalValidationWrapper();
        wrapper1.objName = 'Order';
        wrapper1.orderRecord = ord;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper1), 'Demo');
        test.stopTest();
    }
    
    
    public static testmethod void testSubmitSPR(){
        
        test.startTest();
        Approval_Requests__c spr = [Select Id from Approval_Requests__c limit 1];
        Approval_Requests_Product__c sprProduct = new Approval_Requests_Product__c();
        sprProduct.Approval_Request__c = spr.Id;
        sprProduct.Estimated_End_User_Price__c = 120.0;
        sprProduct.Special_Discount_Price__c = 90.0;
        Product2 tempProduct = [Select Id from Product2 limit 1];
        sprProduct.Product__c = tempProduct.Id;
        insert sprProduct;
        ApprovalValidationController.validateRequest(String.valueOf(spr.Id));
        ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
        wrapper.objName = 'Approval_Requests__c';
        wrapper.spricingRecord = spr;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper), 'Demo');
        test.stopTest();
    }
    
    public static testmethod void testApprovedSPR(){
        
        test.startTest();
        Approval_Requests__c spr = [Select Id from Approval_Requests__c limit 1];
        Approval_Requests_Product__c sprProduct = new Approval_Requests_Product__c();
        sprProduct.Approval_Request__c = spr.Id;
        sprProduct.Estimated_End_User_Price__c = 120.0;
        sprProduct.Special_Discount_Price__c = 90.0;
        Product2 tempProduct = [Select Id from Product2 limit 1];
        sprProduct.Product__c = tempProduct.Id;
        insert sprProduct;
        ApprovalValidationController.validateRequest(String.valueOf(spr.Id));
        ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
        wrapper.objName = 'Approval_Requests__c';
        wrapper.spricingRecord = spr;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper), 'Demo');
        ApprovalValidationController.validateRequest(String.valueOf(spr.Id));
        spr.Approval_Status__c = 'Approved';
        update spr;
        ApprovalValidationController.validateRequest(String.valueOf(spr.Id));
        ApprovalValidationWrapper wrapper1 = new ApprovalValidationWrapper();
        wrapper1.objName = 'Approval_Requests__c';
        wrapper1.spricingRecord = spr;
        ApprovalValidationController.submitForApproval(System.JSON.serialize(wrapper1), 'Demo');
        test.stopTest();
    }  
    
}