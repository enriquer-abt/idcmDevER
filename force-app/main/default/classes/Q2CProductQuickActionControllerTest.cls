/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 12-20-2024
 * @last modified by  : sreenath Tella
**/
@isTest(seeAllData=true)
public class Q2CProductQuickActionControllerTest {

    private static testmethod void fetchRecordTypeValuesTest(){
        List<RecordType> recordTypeList = Q2CProductQuickActionController.fetchRecordTypeValues('Account');
    }
    
    private static testmethod void getOppLineItemsTest(){
        
        
       
        
        //inserting Territory Map 
        Id trRecordType = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('EU_Territory_Map').getRecordTypeId();
        Territory_Map__c tr = new Territory_Map__c();
        tr.Sales_Organization__c = '1129';
        tr.Geography__c = 'EUR';
        tr.RecordTypeId = trRecordType; 
        
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account').getRecordTypeId();
        //creating account data for updating
        Account acc= new Account();
        acc.RecordTypeId=accRecordType;
        acc.Name='Testing';
        acc.Geography__c='EUR';
        acc.BillingPostalCode='12345';
        acc.BillingCity = 'City';
        acc.BillingCountry='Germany';
        acc.ShippingPostalCode='12345';
        acc.Sales_Organization__c = '1129';
        insert acc;
       
        //get standard pricebook
        Pricebook2  standardPb = [select id, name, isActive from Pricebook2 where IsStandard = true limit 1];
        
        Pricebook2 pbk1 = new Pricebook2 (Name='Test Pricebook Entry 1',Description='Test Pricebook Entry 1', isActive=true);
        insert pbk1;
        
        Product2 prd1 = new Product2 (Name='Test Product Entry 1',Description='Test Product Entry 1',productCode = 'ABC', isActive = true);
        insert prd1;
         Test.startTest();
        
        PricebookEntry pbe1 = new PricebookEntry (Product2ID=prd1.id,Pricebook2ID=standardPb.id,UnitPrice=50, isActive=true);
        insert pbe1;
                
        
        Id eurCMOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('EMEA_Opportunity').getRecordTypeId();
        Opportunity oppObj = new Opportunity();
        oppObj.Name = 'Test Account';
        oppObj.AccountId = acc.Id;
        oppObj.RecordTypeId = eurCMOppRecordTypeId ;
        oppObj.StageName = 'Prospect';
        oppObj.CloseDate = date.today();
        oppObj.Pricebook2Id = standardPb.id;
        insert oppObj ;
        
        OpportunityLineItem lineItem1 = new OpportunityLineItem (OpportunityID=oppObj.id,PriceBookEntryID=pbe1.id, quantity=4,UnitPrice=50);
        insert lineItem1;
        
        Id eurq2cRecordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
        Quote_to_Contract__c q2c = new Quote_to_Contract__c();
        q2c.RecordTypeId = eurq2cRecordTypeId;
        q2c.Account__c = acc.Id;
        q2c.Opportunity__c = oppObj.Id;
        q2c.Equipment_Acquisition_Type__c = 'N/A - Non Instrumented';
        q2c.Request_Type__c = 'Pricing Request - Contracted';
        q2c.Request_Subtype__c = 'New';
        q2c.Contract_Length_months__c = '12';
        insert q2c;
        test.stopTest();    
        Id q2cProdRecordTypeId = Schema.SObjectType.Quote_to_Contract_Product__c.getRecordTypeInfosByDeveloperName().get('Sale_Item_Direct').getRecordTypeId();
        List<String> strList = New List<String>();
        String wrapperClass = Q2CProductQuickActionController.getOppLineItems(q2c.Id);
        List<q2cProductWrapper> q2cwrapList = new List<q2cProductWrapper>();
        q2cwrapList = (List<q2cProductWrapper>) System.JSON.deserialize(wrapperClass, List<q2cProductWrapper>.class);
        q2cwrapList[0].recordTypeId = q2cProdRecordTypeId;
        wrapperClass = System.JSON.serialize(q2cwrapList);
        strList.add(wrapperClass);
        try{
        String saveQ2CProductsStr = Q2CProductQuickActionController.saveQ2CProducts(wrapperClass,q2c.Id);
        }catch(Exception e){
            
        }
    }
}