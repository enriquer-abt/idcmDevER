/**
 * @description       : 
 * @author            : sreenath Tella
 * @group             : 
 * @last modified on  : 06-04-2025
 * @last modified by  : sreenath Tella
**/
@isTest(seeAllData=false)
public class changeEURCaseOwnerController_Test {
    
    @testSetup
    public static void testSetUp(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        SC_DataFactory.createCustomSettingData();
    }
    } 
    @isTest
    static void testMethod1() {
        Test.startTest();
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        
        Profile p = [SELECT Id FROM Profile WHERE Name='EUR Sales - CM' LIMIT 1]; 
        User u = SC_DataFactory.createTestUser();
        u.ProfileId = p.Id;
        insert u;
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Type__c = 'TR';
        c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
        c3.Assign__c = true;
        c3.Team_Role_Name__c = 'ID - Technical Consultant';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Type__c = 'TR';
        c.Zip_Map_Field__c = 'ID_SBE__c';
        c.Assign__c = true;
        c.Team_Role_Name__c = 'ID - Molecular SBE';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c7= new CS_Account_Assignment__c();
        c7.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c7.Type__c = 'MAP';
        c7.Zip_Map_Field__c = 'ID_TC_Territory__c';
        c7.Value__c='012180000000cVx';
        insert c7;
        
        CS_Account_Assignment__c c8=new CS_Account_Assignment__c();
        c8.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c8.Zip_Map_Field__c = 'ID_SSM_Territory__c';
        c8.Type__c = 'MAP';
        c8.Value__c='';
        insert c8;
        
        CS_Account_Assignment__c c4=new CS_Account_Assignment__c();
        c4.Name='ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
        c4.Zip_Map_Field__c = 'n/a';
        c4.Type__c = 'Value';
        c4.Value__c='On';
        insert c4;
        
        CS_Account_Assignment__c c5=new CS_Account_Assignment__c();
        c5.Name='ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
        c5.Zip_Map_Field__c = 'n/a';
        c5.Type__c = 'Value';
        c5.Value__c= UserInfo.getuserId();
        insert c5;
       
        CS_Account_Assignment__c c6=new CS_Account_Assignment__c();
        c6.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c6.Zip_Map_Field__c = 'n/a';
        c6.Type__c = 'Value';
        c6.Value__c= 'EUR';
        insert c6;
           
        CS_Account_Assignment__c c9=new CS_Account_Assignment__c();
        c9.Name='ACCT_ASSIGNMENT_SalesOrg';
        c9.Zip_Map_Field__c = 'n/a';
        c9.Type__c = 'Value';
        c9.Value__c= '1087:1055:1044';
        insert c9;
        
        Id AccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account').getRecordTypeId();
        Id CaseRecordTypeId1 = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Invoice Query').getRecordTypeId();
        Id CaseRecordTypeId2 = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Masterdata request - pricing set up / change').getRecordTypeId();
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        acc.RecordTypeId = AccountRecordTypeId;
        acc.Name = 'Test EUR Account';
        acc.BillingStreet = 'Test';
        acc.BillingCity = 'Test';
        acc.BillingState = 'Test';
        acc.BillingCountry = 'Beligium';
        acc.Geography__c = 'EUR';
        acc.Sales_Organization__c = '1048';
        acc.Type = 'Distributor';
        acc.Business_Unit__c = 'CM';
        acc.Street_and_House_Number__c = 'Text';
        acc.SalesRepCM__c = 'Test';
        insert acc;
        
        Case c1 = new Case();
        c1.AccountId = acc.Id;
        c1.RecordTypeId = CaseRecordTypeId1;
        c1.Subcategory__c = 'Invoice Query';
        c1.Sales_Organization__c = '1048';
        c1.OwnerId = u.Id;
        insert c1;
        
        Case c2 = new Case();
        c2.AccountId = acc.Id;
        c2.RecordTypeId = CaseRecordTypeId2;
        c2.Subcategory__c = 'Pricing Creation';
        c2.OwnerId = u.Id;
        insert c2;
        
        changeEURCaseOwnerController.getCase(c1.Id);
        changeEURCaseOwnerController.getCase(c2.Id);
        changeEURCaseOwnerController.updateCaseOwner('Master Data Management',c2.Id);
        
        Test.stopTest();        
    }
  } 
}