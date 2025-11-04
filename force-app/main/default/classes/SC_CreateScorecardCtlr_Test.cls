/** 
********************************************************************************
Apex Class Name - SC_CreateScorecardCtlr_Test
Version - 1.0
Created Date - Jan 21, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_CreateScorecardCtlr
********************************************************************************
**/
@istest
public class SC_CreateScorecardCtlr_Test {
    
    @testSetup
    public static void testSetUp(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        SC_DataFactory.createCustomSettingData();
        
        User u=SC_DataFactory.createTestUser();
        insert u;
        
        Account acc=SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
        Contact con=SC_DataFactory.createTestContact(acc.Id);
        insert con;
        
        Opportunity opp=SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        insert opp;
        
    }
  }    
    public static testmethod void test_createscorecardctlrPositive(){
        Test.startTest();
            Opportunity opp=[Select Id,StageName from Opportunity where name='Test Opportunity'];
            SC_CreateScorecardCtlr.getPageURL(opp.Id);
            System.assertEquals(opp.StageName,'Qualify');
        Test.stopTest();
    }
    
    public static testmethod void test_createscorecardctlrNegative(){
        Test.startTest();
            Opportunity oppty = new Opportunity();
            SC_CreateScorecardCtlr.getPageURL(oppty.Id);
            System.assertEquals(oppty.StageName,null);
        Test.stopTest();
    }
}