@isTest(seeAllData = false)
public class Mass_Realign_Account_Team_Test {
    @testSetup
    public static void setUpMethod(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        User u = SC_DataFactory.createTestUser();
        insert u;
        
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
        
        CS_Account_Assignment__c c21=new CS_Account_Assignment__c();
        c21.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c21.Value__c='USA';
        insert c21;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        
        
        //creating account data for updating
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        acc.BillingCountry = 'USA';
        acc.Lock_Account_Team__c = false;
        acc.Account_Type__c = 'Community';
        insert acc;
    }
  } 
    public static testMethod void testMethod1(){
        Test.startTest();
        Mass_Realign_Account_Team.mass_realign_at();
        Test.stopTest();
    }
}