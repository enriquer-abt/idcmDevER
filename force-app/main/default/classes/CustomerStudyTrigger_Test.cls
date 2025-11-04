/*
* Class Name        : CustomerStudyTriggerTest
* Description       : Test class for CustomerStudyTriggerHandler and CustomerStudyCallout.
* Created By        : Geetha Katta
* Created Date      : Nov 18th, 2020
* History Version   : Created
* History Version   : Updated on 1/25 per 4769
*/@isTest
public class CustomerStudyTrigger_Test {
    @testSetup
    public static void setupData(){
       TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting1();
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
    public static testMethod void testCus(){
        Account  acc = [Select id, Name from Account where Name = 'Test Acc'];
        Contact con = [Select id, Name from Contact where Name = 'Test USA Account'];
        Customer_Study__c objCS = new Customer_Study__c(); 
        objCS.Request_Status__c = 'Access Requested';
        objCS.RecordTypeId = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('CM_EUR_Inside_Sales_Neukunden').getRecordTypeId();
        objCS.Connect_Access__c = 'Testing Sites';
        objCS.Contact__c = con.Id;
        objCS.Account__c = acc.Id;
        insert objCS;
        Test.startTest();
            update objCS;
        Test.stopTest();
    }
    public static testMethod void testBeforeInsertHandler(){
        String exceptionType = '';
        String exceptionMessage = '';
        Account  acc = [Select id, Name from Account where Name = 'Test Acc'];
        Contact con = [Select id, Name from Contact where Name = 'Test USA Account'];
        Customer_Study__c csEUR = new Customer_Study__c(); 
        csEUR.Request_Status__c = 'Access Requested';
        csEUR.RecordTypeId = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('CM_EUR_Segmentation_Update').getRecordTypeId();
        csEUR.Connect_Access__c = 'Testing Sites';
        csEUR.Contact__c = con.Id;
        csEUR.Account__c = acc.Id;
        insert csEUR;
        Customer_Study__c csEUR2 = new Customer_Study__c(); 
        csEUR2.Request_Status__c = 'Access Requested';
        csEUR2.RecordTypeId = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('CM_EUR_Segmentation_Update').getRecordTypeId();
        csEUR2.Connect_Access__c = 'Testing Sites';
        csEUR2.Contact__c = con.Id;
        csEUR2.Account__c = acc.Id;
        Test.startTest();
            try{
                insert csEUR2;
            }
            catch(Exception e){
                exceptionType = e.getTypeName();
                exceptionMessage = e.getMessage();
                System.debug('exceptionMessage: ' + exceptionMessage); 
                System.assertEquals(exceptionMessage.contains('A Customer Study with Record Type CM EUR Segmentation Update already exists. Only one such record is allowed at a time.'), true);      
            }
        Test.stopTest();
    }
    public static testMethod void testEmail(){
        List<String> listSS;
        try{
            listSS.size();
        }
        catch(Exception pObjExc){
            CustomerStudyCallout.notifySysAdmins(pObjExc,'req body here');
        }
    }
}