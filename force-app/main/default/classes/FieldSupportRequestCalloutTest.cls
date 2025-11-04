/*
* Class Name        : FieldSupportRequestCalloutTest 
* Description       : Test class for FieldSupportRequestTriggerHandler and FieldSupportRequestCallout.
* Created By        : Geetha Katta
* Created Date      : Apr 7th, 2022
* History Version   : Created
* Story number      : ARID-6282
* 
*/
@isTest
public class FieldSupportRequestCalloutTest {
    @testSetup
    public static void setupData(){
       TriggerCustomSetting__c tcsObj = TestDataFactory.createFieldsupportRequestTriggerCustomSetting();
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
        
        CS_Account_Assignment__c c4=new CS_Account_Assignment__c();
        c4.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c4.Value__c='USA';
        insert c4;
        Account acc = TestDataFactory.createUSAAccount();
        Contact con = TestDataFactory.CreateUSAContact(acc.id);
        
        
    }
    public static testMethod void testNavicaOutboundMessage(){
        Account  acc = [Select id, Name from Account where Name = 'Test Acc'];
        Contact con = [Select id, Name from Contact where Name = 'Test USA Account'];
        
        Field_Support_Request__c objFR = new Field_Support_Request__c(); 
        objFR.Request_Status__c = 'Access Requested';
        objFR.Trainer_Consultant_Requested__c='0055b00000O9etdAAB';
        objFR.TC_Manager_Email__c='test@abbott.com';
        objFR.RecordTypeId = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('ID_Support_Request').getRecordTypeId();
        objFR.Connect_Access__c = 'Testing Sites';
        objFR.Primary_Account_Contact__c = con.Id;
        objFR.Account__c = acc.Id;
        insert objFR;
        
        Test.startTest();
            update objFR;
        Test.stopTest();
    }
    public static testMethod void testEmail(){
        List<String> listSS;
        
        try{
            listSS.size();
        }
        catch(Exception pObjExc){
            FieldSupportRequestCallout.notifySysAdmins(pObjExc,'req body here');
        }
    
    }
    
    public static testMethod void testFrIntegrationupdate(){
        id contactId = [SELECT Id, Name FROM Contact LIMIT 1][0].Id;
        FieldSupportRequestCallout.frIntegrationupdate(contactId);
    }

}