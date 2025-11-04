@isTest(seeAllData = false)
public class Q2CTriggerHandlerTest {
    
    @testSetup
    public static void testSetup() {
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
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
        
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
        
        
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        insert con;
        
        Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        opp.RecordTypeId = recTypeId;
        insert opp;
        
        Id q2cRecTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByName().get('Pricing Request - Contracted').getRecordTypeId();
        
        Quote_to_Contract__c newQ2C = SC_DataFactory.createTestQ2C(opp.Id,acc.Id,q2cRecTypeId);
        insert newQ2C;
    }
  }  
    @isTest
    public static void testMethod1(){
        Test.startTest();
        Account acc = [Select Id,Name from Account where name = 'Test Account'];
        Opportunity opp = [Select Id,Name from Opportunity where name = 'Test Opportunity'];
        Quote_to_Contract__c existingQ2C = [Select Id,Name,Open_Q2C__c from Quote_to_Contract__c where Opportunity__r.Name = 'Test Opportunity'];
        Id q2cRecTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByName().get('Pricing Request - Contracted').getRecordTypeId();
        Quote_to_Contract__c newQ2C = SC_DataFactory.createTestQ2C(opp.Id,acc.Id,q2cRecTypeId);
        try{
            insert newQ2C;
        }
        catch(Exception e){
            System.debug('++++++++++'+e.getMessage());
        }
        System.assertEquals(existingQ2C.Open_Q2C__c, 'Open');
        Test.stopTest();
    }
    
}