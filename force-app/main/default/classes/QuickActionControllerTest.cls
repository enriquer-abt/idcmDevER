@isTest
public class QuickActionControllerTest {
    
    /*private static testmethod void fetchRecordTypeValuesTest(){
        
        List<RecordType> recordTypeList = QuickActionController.fetchRecordTypeValues('Account');
    }*/
    
    private static testmethod void getContactDetailsTest(){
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
        
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        //creating account data for updating
        Account acc= new Account();
        acc.RecordTypeId=accRecordType;
        acc.Name='Testing';
        acc.Account_Type__c='GPO';
        acc.BillingPostalCode='12345';
        acc.BillingCountry='Abc';
        acc.ShippingPostalCode='12345';
        insert acc;
       
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Standard_Opportunity').getRecordTypeId();
        Opportunity oppObj = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
                
        
        
        Opportunity opp = QuickActionController.getContactDetails(oppObj.Id,'Name','Opportunity');
        
        QuickActionController.fetchRecordTypeValues('Opportunity', opp.Id);
    }
}