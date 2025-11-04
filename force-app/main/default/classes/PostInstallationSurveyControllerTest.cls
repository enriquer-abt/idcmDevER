@isTest
public class PostInstallationSurveyControllerTest {
    
    @testSetup static void setup(){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        tcsObj.Disable_All_Triggers__c = true;
        update tcsObj;
       insert new CS_Account_Assignment__c(Name = 'ACCOUNT_ASSIGNMENT_ON_OFF', Value__c = 'Off');
       insert new CS_Account_Assignment__c(Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING', Value__c = 'Off');
       insert new CS_Account_Assignment__c(Name = 'ACCT_ASSIGNMENT_RECORD_TYPES', Value__c = '012180000000cVx');
       insert new CS_Account_Assignment__c(Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC', Value__c = '');

       Account acc = new Account(Name= 'Test Account', BillingPostalCode = '12345', BillingCountry = 'Canada', Lock_Account_Team__c = true);
       insert acc;
       
       Contact con = new Contact();
       con.AccountId = acc.Id;
       con.LastName = 'My Test Contact';
       con.Email = 'test@email.com';
       con.Phone = '9988001234';
       insert con;
        
       ID cmSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('CM_Support_Request').getRecordTypeId();
       ID idSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('ID_Support_Request').getRecordTypeId(); 
       
       Field_Support_Request__c fsr = new Field_Support_Request__c();
       fsr.Account__c = acc.Id;
       fsr.Primary_Account_Contact__c = con.Id;
       fsr.Trainer_Consultant_Requested__c = UserInfo.getUserId();
       fsr.RecordTypeId = cmSupport;
       insert fsr;
       
       Field_Support_Request__c fsr2 = new Field_Support_Request__c();
       fsr2.Account__c = acc.Id;
       fsr2.Primary_Account_Contact__c = con.Id;
       fsr2.Trainer_Consultant_Requested__c = UserInfo.getUserId();
       fsr2.RecordTypeId = idSupport;
       insert fsr2;
        
    }
    
    @isTest static void testMethodCMSupport(){
        ID cmSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('CM_Support_Request').getRecordTypeId();
        Field_Support_Request__c fsrRec = [Select Id,Name from Field_Support_Request__c Where RecordTypeId =: cmSupport Limit 1];
        PostInstallationSurveyController.sendPostInstallationSurvey(fsrRec.Id);
    }
    
    @isTest static void testMethodIDSupport(){
        ID idSupport = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('ID_Support_Request').getRecordTypeId();
        Field_Support_Request__c fsrRec = [Select Id,Name from Field_Support_Request__c Where RecordTypeId =: idSupport Limit 1];
        PostInstallationSurveyController.sendPostInstallationSurvey(fsrRec.Id);
    }

}