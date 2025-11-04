/**
 * @description       : 
 * @author            : sreenath Tella
 * @group             : 
 * @last modified on  : 07-10-2025
 * @last modified by  : sreenath Tella
**/
@isTest(seeAllData = false)
public class ClonePlusControllerTest {
    
    @testSetup
    public static void setUpMethod(){
        User us = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(us){
        User u = SC_DataFactory.createTestUser();
        insert u;
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        insert c2;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        Id recTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('USA Opportunity').getRecordTypeId();
        
        //creating account data for updating
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        acc.BillingCountry = 'Sudan';
        acc.Geography__c = 'AFR';
        insert acc;
        
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        con.MailingCity = 'Test City';
        con.MailingCountry = 'Test Country';
        con.MailingState = 'Test State';
        con.MailingStreet = 'Test Street';
        con.MailingPostalCode = '212111';
        insert con;
        
        Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        opp.RecordTypeId = recTypeId;
        insert opp;
        
    }
  } 
    public static testMethod void testMethod1(){
        test.startTest();
        
            Account acc = [Select Id from Account where Name = 'Test Account' limit 1];
            ApexPages.currentPage().getParameters().put('id', String.valueOf(acc.Id));
            ApexPages.currentPage().getParameters().put('childobjecttypes', 'Contact,Opportunity');
            ClonePlusController accController = new ClonePlusController();
            accController.initialiseObjectsForCloning();
            try{
            accController.doClone();}
        catch(Exception e){
            System.debug('Exception occurred: ' + e.getMessage());
        }
        
        test.stopTest();
    }
}