/** 
********************************************************************************
Apex Class Name - UpdateAccountTeamController_Test
Version - 1.0
Created Date - May 9, 2019
Created By - Mayur Jaiswal
Function - Test Class for UpdateAccountTeamController
********************************************************************************
**/
@isTest(seeAlldata=false)
public class UpdateAccountTeamController_Test {
	
    @testSetup
    public static void testSetUp(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        //SC_DataFactory.createCustomSettingData();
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
        
        Id recTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('USA ID Opportunity').getRecordTypeId();
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
    }
   } 
    @isTest
    public static void test1(){
        Test.startTest();
        Account acc = [Select Id,Name,Reassign_Account_Team__c from Account where Name = 'Test Account' limit 1];
        String result = UpdateAccountTeamController.getAccountName(String.valueOf(acc.Id));
        Account tempAcc = (Account)System.JSON.deserialize(result, Account.class);
        System.assertEquals('Test Account', tempAcc.Name);
        Test.stopTest();
    }
    
    @isTest
    public static void test2(){
        Test.startTest();
        Account acc = [Select Id,Name,Reassign_Account_Team__c from Account where Name = 'Test Account' limit 1];
        String message = UpdateAccountTeamController.updateAccountTeam(System.JSON.serialize(acc));
        System.assertEquals('Success', message);
        Test.stopTest();
    }
	
    @isTest
    public static void test3(){
        Test.startTest();
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        String message = UpdateAccountTeamController.updateAccountTeam(System.JSON.serialize(acc));
        System.assertEquals('Account team can not be updated, please contact your System Administrator!', message);
        Test.stopTest();
    }
}