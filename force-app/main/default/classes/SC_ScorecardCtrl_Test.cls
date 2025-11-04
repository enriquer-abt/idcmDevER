/** 
********************************************************************************
Apex Class Name - SC_ScorecardCtrl_Test
Version - 1.0
Created Date - Jan 16, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_ScorecardCtrl
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
********************************************************************************
**/
@isTest(seeAlldata=false)
public class SC_ScorecardCtrl_Test {
    @testSetup
    public static void testSetUp(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        SC_DataFactory.createCustomSettingData();
        
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        insert con;
        
        Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        insert opp;
        
        List<SC_Scorecard_Master__c> questionList = new List<SC_Scorecard_Master__c>();
        
        SC_Scorecard_Master__c question1 = SC_DataFactory.createTestQuestionBusiness();
        questionList.add(question1);
        
        SC_Scorecard_Master__c question2 = SC_DataFactory.createTestQuestionBusiness();
        question2.SC_Question__c = 'Resources justified';
        questionList.add(question2);
        
        SC_Scorecard_Master__c question3 = SC_DataFactory.createTestQuestionOpportunity();
        question3.SC_Question__c = 'Potential influential customer';
        questionList.add(question3);
        
        SC_Scorecard_Master__c question4 = SC_DataFactory.createTestQuestionOpportunity();
        questionList.add(question4);
        
        insert questionList;
    }
 }   
    @isTest
    public static void test1(){
        Test.startTest();
            Opportunity opp = [Select Id,Name from Opportunity where Name = 'Test Opportunity'];
            PageReference scorecardPage = Page.SC_Scorecard;
            test.setCurrentPage(scorecardPage);
            ApexPages.currentPage().getParameters().put('Id', opp.Id);
            ApexPages.StandardController stdOpp = new ApexPages.StandardController(opp);
            SC_ScorecardCtrl objMyLeadsController = new SC_ScorecardCtrl(stdOpp);
            objMyLeadsController.getItems();
            objMyLeadsController.BusinessResponse();
            objMyLeadsController.OpportunityResponse();
            objMyLeadsController.saveScorecords();
            objMyLeadsController.cancel();
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            //System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
    
    @isTest
    public static void test2(){
        Test.startTest();
            Opportunity opp = [Select Id,Name from Opportunity where Name='Test Opportunity'];
            SC_Scorecard__c scorecard = SC_DataFactory.createTestScorecard(opp.Id);
            insert scorecard;

            List<SC_Scorecard_Item__c> savedResponses = new List<SC_Scorecard_Item__c>();
            
            SC_Scorecard_Item__c scData1 = SC_DataFactory.createTestScorecardResponse(scorecard.Id);
            savedResponses.add(scData1);
            
            SC_Scorecard_Item__c scData2 = SC_DataFactory.createTestScorecardResponse(scorecard.Id);
            scData2.SC_Question__c = 'Streamlined buying process';
            scData2.SC_Response__c = 'No';
            savedResponses.add(scData2);
            
            SC_Scorecard_Item__c scData3 = SC_DataFactory.createTestScorecardResponse(scorecard.Id);
            scData3.SC_Question__c = 'Resources justified';
            savedResponses.add(scData3);
            
            SC_Scorecard_Item__c scData4 = SC_DataFactory.createTestScorecardResponse(scorecard.Id);
            scData4.SC_Question__c = 'Potential influential customer';
            savedResponses.add(scData4);
            insert savedResponses;
            
            PageReference scorecardPage = Page.SC_Scorecard;
            Test.setCurrentPage(scorecardPage);
            ApexPages.currentPage().getParameters().put('Id', opp.Id);
            ApexPages.StandardController stdOpp = new ApexPages.StandardController(opp);
            SC_ScorecardCtrl objMyLeadsController = new SC_ScorecardCtrl(stdOpp);
            objMyLeadsController.getItems();
            objMyLeadsController.BusinessResponse();
            objMyLeadsController.OpportunityResponse();
            objMyLeadsController.saveScorecords();
            objMyLeadsController.cancel();
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
           // System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
    
    @isTest
    public static void test3(){
        
        Test.startTest();
            Opportunity opp = [Select Id,Name from Opportunity where Name='Test Opportunity'];
            PageReference scorecardPage = Page.SC_Scorecard;
            test.setCurrentPage(scorecardPage);
            ApexPages.currentPage().getParameters().put('Id', opp.Id);
            ApexPages.StandardController stdOpp = new ApexPages.StandardController(opp);
            SC_ScorecardCtrl objMyLeadsController = new SC_ScorecardCtrl(stdOpp);
            objMyLeadsController.getItems();
            objMyLeadsController.BusinessResponse();
            objMyLeadsController.OpportunityResponse();
            objMyLeadsController.saveScorecords();
            objMyLeadsController.cancel();                 
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
           // System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
}