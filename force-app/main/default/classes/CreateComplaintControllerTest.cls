/*
* Class Name: CreateComplaintControllerTest 
* Description: CreateComplaintControllerTest   is a tester class for the CreateComplaintControllerTest  class 
* Created By: Deloitte
 *Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/@isTest(seeAllData = false)
public class CreateComplaintControllerTest {
	
    @testSetup
    public static void testSetup(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){

        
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
        
        TriggerCustomSetting__c tcs = new TriggerCustomSetting__c();
        tcs.Disable_All_Triggers__c = false;
        tcs.Disable_Account_Trigger__c = false;
        insert tcs;
        
        User tempUser1 = SC_DataFactory.createTestUser();
        insert tempUser1;
        
        Account acc = SC_DataFactory.createTestAccount(tempUser1.Id);
        insert acc;
        
        Id conRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Standard').getRecordTypeId();
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        con.RecordTypeId = conRecordTypeId;
        insert con;
    }
    } 
    public static testMethod void testMethod1(){
        Test.startTest();
        
        Contact con = [Select Id,Name from Contact where FirstName = 'Test' limit 1];
        CreateComplaintController.getContactInfo(String.valueOf(con.Id));
        
        Test.stopTest();
    }
}