/** 
********************************************************************************
Apex Class Name - SC_DataFactory_Test
Version - 1.0
Created Date - Jan 21, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_DataFactory
* Modification: Added role on insertion of user.
********************************************************************************
**/
@isTest(seeAllData=false)
public class SC_DataFactory_Test {
    
    @testSetup
    public static void testSetUp(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
    	SC_DataFactory.createCustomSettingData();
    }
  }   
    @isTest
    public static void testmethod1(){
        Test.startTest();
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
            User user1=SC_DataFactory.createTestUser();
            insert user1;
            
            Account acc=SC_DataFactory.createTestAccount(user1.Id);
            insert acc;
            
            Contact con=SC_DataFactory.createTestContact(acc.Id);
            insert con;
            
            Opportunity opp=SC_DataFactory.createTestOpportunity(user1.Id, acc.Id, con.Id);
            insert opp;
            
            SC_Scorecard_Master__c questionBusiness=SC_DataFactory.createTestQuestionBusiness();
            insert questionBusiness;
            
            SC_Scorecard_Master__c  questionOpp=SC_DataFactory.createTestQuestionOpportunity();
            insert questionOpp;
            
            SC_Scorecard__c scorecard=SC_DataFactory.createTestScorecard(opp.Id);
            insert scorecard;
        	
        	Id q2cRecTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByName().get('Pricing Request - Contracted').getRecordTypeId();
        	Quote_to_Contract__c newQ2C = SC_DataFactory.createTestQ2C(opp.Id,acc.Id,q2cRecTypeId);
        	insert newQ2C;
            
            SC_Scorecard_Item__c response=SC_DataFactory.createTestScorecardResponse(scorecard.Id);
            insert response;
            System.assertEquals(response.SC_Response__c, 'Yes');
        Test.stopTest();
    }
  }
}