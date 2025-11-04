@isTest
public class TestDataFactory {
    
    private static final Map<Id, String> RECORD_TYPE_SUBSTITUTIONS = new Map<Id, String>{
        '0121U000000NdqmQAC' => 'APAC_Opportunity',
        '0121U000000Ws5wQAC' => 'EMEA_Opportunity',
        '0121U000000Ws5xQAC' => 'EMEA_Opportunity',
        '0121U000000Ws5zQAC' => 'USA_Opportunity'
    };
    public static Account createAccount() {
        
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.BillingPostalCode = '43245';
        accObj.Geography__c = 'AFR';
        accObj.BillingCountry = 'Angola';
        accObj.BillingPostalCode = '31234';
        
        insert accObj;
        
        return accObj;
    }
    
     public static Account createUSAAccount() {
        
        Account accObj = new Account();
        accObj.Name = 'Test Acc';
        accObj.BillingStreet = 'BS';
        accObj.BillingCity = 'Chandler';
        accObj.BillingState = 'Arizona';
        accObj.BillingCountry = 'USA';
        accObj.BillingPostalCode = '53489';
        accObj.Website = 'www.testurl.com';
        accObj.Account_Type__c = 'Academic';

        
        insert accObj;
        
        return accObj;
    }
    
    
    private static Id resolveOpportunityRecordType(Id inputRtId) {
        if (inputRtId == null || !RECORD_TYPE_SUBSTITUTIONS.containsKey(inputRtId)) {
            return inputRtId;
        }
        
        String developerName = RECORD_TYPE_SUBSTITUTIONS.get(inputRtId);
        Schema.RecordTypeInfo rtInfo = Schema.SObjectType.Opportunity
            .getRecordTypeInfosByDeveloperName()
            .get(developerName);
            
        return (rtInfo != null && rtInfo.isAvailable()) ? rtInfo.getRecordTypeId() : null;
    }
    
    public static Opportunity createOpportunity(Id accountId, Id oppRecordTypeId) {
        Id resolvedRtId = resolveOpportunityRecordType(oppRecordTypeId);
        
        Opportunity oppObj = new Opportunity(
            Name = 'Test Account',
            AccountId = accountId,
            StageName = 'Prospect',
            CloseDate = Date.today()
        );
        
        if (resolvedRtId != null) {
            oppObj.RecordTypeId = resolvedRtId;
        }
        
        insert oppObj;
        return oppObj;
    }
    public static SBQQ__Quote__c createQuote(opportunity opp){
        SBQQ__Quote__c quoteObj = new SBQQ__Quote__c();
        quoteObj.Equipment_Acquisition_Type__c = 'Reagent Rental';
        quoteObj.SBQQ__Opportunity2__c =opp.id;
        id pricebookId = Test.getStandardPricebookId();
        quoteObj.SBQQ__PriceBook__c =pricebookId;
        quoteObj.Sales_User_Segment__c = 'ID';
        quoteObj.Commitment_Structure__c = 'Annual Volume per Assay';
        insert quoteobj;
        return quoteobj;
        
    }
    public static SBQQ__QuoteLine__c createQuoteline( SBQQ__Quote__c quote, Product2 prd){
        
        SBQQ__QuoteLine__c Quoteline = new SBQQ__QuoteLine__c();
        Quoteline.SBQQ__Quote__c= quote.id;
        Quoteline.SBQQ__Product__c = prd.id;
        Quoteline.SBQQ__Quantity__c =100;
        
        insert Quoteline;
        return Quoteline;
        
        
    }
    public static Contact createContact(Id accountId) {
        
        Contact conObj = new Contact();
        conObj.LastName = 'Test Account';
        conObj.AccountId = accountId;
        
        insert conObj;
        
        return conObj;
    }
    public static Contact createUSAContact(Id accountId) {
        Contact conObj = new Contact();
        conObj.LastName = 'USA Account';
        conObj.FirstName = 'Test';
        conObj.AccountId = accountId;
        conobj.Title = 'Mr';
        conObj.Email = 'fnn@lnn.com';
        conObj.Phone = '5013789478';
        
        
        insert conObj;
        
        return conObj;
    }
    
    public static TriggerCustomSetting__c createTriggerCustomSetting(){
        
        TriggerCustomSetting__c tcs = new TriggerCustomSetting__c();
        tcs.Disable_All_Triggers__c = false;
        tcs.Disable_Account_Trigger__c = false;
        
        insert tcs;
        
        return tcs;
        
    }
    public static TriggerCustomSetting__c createTriggerCustomSetting1(){
        
        TriggerCustomSetting__c tcs1 = new TriggerCustomSetting__c();
        tcs1.Disable_All_Triggers__c = false;
        tcs1.Disable_Customer_Study_Trigger__c = false;
        
        
        
        insert tcs1;
        
        return tcs1;
        
    }
    public static TriggerCustomSetting__c Disableq2cprodTriggerCustomSetting1(){
        
        TriggerCustomSetting__c tcs2 = new TriggerCustomSetting__c();
        tcs2.Disable_All_Triggers__c = false;
        tcs2.Disable_Account_Trigger__c = true;
        tcs2.Disable_Q2C_Product_Trigger__c = true;
        
        
        
        
        insert tcs2;
        
        return tcs2;
        
    }
    
     public static TriggerCustomSetting__c createFieldsupportRequestTriggerCustomSetting(){
        
        TriggerCustomSetting__c tcs2 = new TriggerCustomSetting__c();
        tcs2.Disable_All_Triggers__c = false;
        tcs2.Disable_Field_Support_Request_Trigger__c = false;
        
        
        
        insert tcs2;
        
        return tcs2;
        
    }
    
    public static Product2 createProduct2(){
        
        Product2 prod = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
           isActive = true
        );
        insert prod;
        
        return prod;
        
    } 

    public static Product2 createIntegratedProduct2(){
        
        Product2 prod = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            Integrated_Asset__c = true,
           isActive = true
        );
        insert prod;
        
        return prod;
        
    } 
    

    
    public static Pricebook2 createPricebook2(){
        
        Pricebook2 pb = new Pricebook2(
            Name = 'United Kingdom_1075',
            isActive = true
        );
        insert pb;
        
        return pb;
        
    } 
    public static Pricebook2 createUSACustomPricebook2(){
        
        Pricebook2 pb = new Pricebook2(
            Name = 'Abbott DIRECT Price Book',
            isActive = true
        );
        insert pb;
        
        return pb;
        
    }
    public static Pricebook2 createJPNCustomPricebook2(){
        
        Pricebook2 pb = new Pricebook2(
            Name = 'Abbott Japan Pricebook',
            isActive = true
        );
        insert pb;
        
        return pb;
        
    }
    public static PricebookEntry createPricebookEntry(Id productId){
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            CurrencyIsoCode = 'EUR',
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        return pbEntry;
        
    } 
    
    public static PricebookEntry createJPNPricebookEntry(Id productId){
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            CurrencyIsoCode = 'JPN',
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        return pbEntry;
        
    } 
    
    public static PricebookEntry createUSAStdPricebookEntry(Id productId){
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            CurrencyIsoCode = 'USD',
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        return pbEntry;
        
    } 
    
    public static PricebookEntry createCustomPricebookEntry(Id productId, Id pricebookID){
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            UseStandardPrice = False,
            CurrencyIsoCode = 'EUR',
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        return pbEntry;
        
    } 
    
    public static PricebookEntry createUSACustomPricebookEntry(Id productId, Id pricebookID){
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            UseStandardPrice = False,
            CurrencyIsoCode = 'USD',
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        return pbEntry;
        
    } 
    
    public static OpportunityLineItem createOpportunityLineItem(Id opportunityId, Id pbEntryId,Integer unitPrice,Integer quantity){
        
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opportunityId,
            Quantity = quantity,
            PricebookEntryId = pbEntryId,
            TotalPrice = quantity * unitPrice
        );
        insert oli;
        
        return oli;
        
    } 
    
    public static List<CS_Account_Assignment__c> createAccountAssignmentSetting(){
        
        List<CS_Account_Assignment__c> accAssList = new List<CS_Account_Assignment__c>();
        
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        
        accAssList.add(c3);
        
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        
        accAssList.add(c);
        
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        
        accAssList.add(c1);
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        
        accAssList.add(c2);
        
        insert accAssList;
        
        return accAssList;
    }
    public static Zip_Code_Mapping__c createZipCodeUSA(Id UserId) {
        Zip_Code_Mapping__c zipObj = new Zip_Code_Mapping__c();
        zipObj.Name = '12345';
        zipObj.Zip_Code__c = '55311';
        zipObj.ID_HOS_AE__c = UserId;
        zipObj.ID_POL_AE__c =UserId;
        zipObj.ID_Technical_Consultant__c =UserId;
        zipObj.ID_SBE__c = UserId;
        
        insert zipObj;
        return zipObj;
    }
      public static User createTestUser1(){
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'testuser000@abbott.com',
            Username = System.now().getTime()+'testuser000@abbott.com',
            CompanyName = 'ABBOTT',
            SAP_Number__c = '1234567',
            Phone = '5105105435',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        return u;
    }
    public static User createTestUser2(Id UserId){
        User u1 = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'testuser001@abbott.com',
            Username = System.now().getTime()+'testuser001@abbott.com',
            CompanyName = 'ABBOTT',
            SAP_Number__c = '6789023',
            ManagerId=UserId,
            
            Phone = '1234567',
            Title = 'title',
            Alias = 'alias',
           TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        return u1;
    }
    public static User createTestUser3(Id UserId){
        User u1 = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = '\' ARDx Integration System Admin - Password Never Expires'].Id,
            LastName = 'last',
            Email = 'testuser001@abbott.com',
            Username = System.now().getTime()+'testuser001@abbott.com',
            CompanyName = 'ABBOTT',
            SAP_Number__c = '6789023',
            ManagerId=UserId,
            
            Phone = '1234567',
            Title = 'title',
            Alias = 'alias',
           TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        return u1;
    }
    
    
    
   
    
}