/** 
********************************************************************************
Apex Class Name - SC_EditQuestionCtrl_Test
Version - 1.0
Created Date - Jan 21, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_EditQuestionCtrl
********************************************************************************
**/
@isTest(seeAllData=false)
public class SC_EditQuestionCtrl_Test {
    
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
    public static testmethod void testSearch(){
        Test.startTest();
	        SC_Scorecard_Master__c businessQuestion = [Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,SC_Type__c, 
	                                                    SC_Description__c,SC_Question__c,SC_Region__c,SC_Order__c
	                                                    from SC_Scorecard_Master__c where SC_Question__c='Resources justified' limit 1];
	        SC_Scorecard_Master__c oppQuestion = [Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,SC_Type__c, 
	                                                    SC_Description__c,SC_Question__c,SC_Region__c,SC_Order__c
	                                                    from SC_Scorecard_Master__c where SC_Question__c='Potential influential customer' limit 1];
	        
	        SC_Scorecard_Master__c question10 = new SC_Scorecard_Master__c();
	        
	        PageReference addEditPage = Page.SC_EditQuestion;
	        Test.setCurrentPage(addEditPage);
	        ApexPages.currentPage().getParameters().put('Id', businessQuestion.Id);
	        ApexPages.StandardController stdQuestion = new ApexPages.StandardController(question10);
	        SC_EditQuestionCtrl editController = new SC_EditQuestionCtrl(stdQuestion);
	        editController.updateQuestions();
	        editController.question = question10;
	        editController.searchQuestions();
	        editController.updateWeightageBusiness();
	        editController.updateWeightageOpp();
	        
	        oppQuestion.SC_Weightage__c = 7.0;
	        update oppQuestion;
	        
	        editController.updateQuestions();
	        businessQuestion.SC_Weightage__c = 7.0;
	        update businessQuestion;
	        
	        editController.updateQuestions();
	        
	        editController.updateQuestions();
	        
	        
	        editController.updateQuestions();
	
	        SC_Scorecard_Master__c question101 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion=question101;
	        
	        SC_Scorecard_Master__c question13 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question13;
	        
	        SC_Scorecard_Master__c question131 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question131;
	        
	        SC_Scorecard_Master__c question132 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question132;
	        
	        SC_Scorecard_Master__c question133 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question133;
	        
	        SC_Scorecard_Master__c question134 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question134;
	        
	        SC_Scorecard_Master__c question135 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question135;
	        
	        SC_Scorecard_Master__c question136 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion=question136;
	        
	        SC_Scorecard_Master__c question12 = SC_DataFactory.createTestQuestionBusiness();
	        editController.newQuestion = question12;
	        editController.questionName = 'Identified key stakeholders personal wins';
	        editController.cancel();
	        
	        List<SC_Scorecard_Master__c> questionList = [Select Id from SC_Scorecard_Master__c where SC_Type__c='Business Criteria'];
	        System.assertEquals(questionList.size(), 2);
        Test.stopTest();
    }
    
    public static testmethod void testAddEdit(){
        Test.startTest();
	        SC_Scorecard_Master__c businessQuestion = [Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,SC_Type__c, 
	                                                    SC_Description__c,SC_Question__c,SC_Region__c,SC_Order__c
	                                                    from SC_Scorecard_Master__c where SC_Question__c='Resources justified' limit 1];
	        SC_Scorecard_Master__c oppQuestion = [Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,SC_Type__c, 
	                                                    SC_Description__c,SC_Question__c,SC_Region__c,SC_Order__c
	                                                    from SC_Scorecard_Master__c where SC_Question__c='Potential influential customer' limit 1];
	        
	        SC_Scorecard_Master__c question10 = new SC_Scorecard_Master__c();
	        
	        PageReference addEditPage = Page.SC_EditQuestion;
	        Test.setCurrentPage(addEditPage);
	        ApexPages.currentPage().getParameters().put('Id', businessQuestion.Id);
	        ApexPages.StandardController stdQuestion = new ApexPages.StandardController(question10);
	        SC_EditQuestionCtrl editController = new SC_EditQuestionCtrl(stdQuestion);
	        editController.updateQuestions();
	        editController.question=question10;
	        editController.searchQuestions();
	        editController.updateWeightageBusiness();
	        editController.updateWeightageOpp();
	        
	        oppQuestion.SC_Weightage__c = 7.0;
	        update oppQuestion;
	        editController.updateQuestions();
	        
	        businessQuestion.SC_Weightage__c = 7.0;
	        update businessQuestion;
	        editController.updateQuestions();
	        
	        
	        editController.updateQuestions();
	                
	       
	        editController.updateQuestions();
	        
	        SC_Scorecard_Master__c question101 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question101;
	        
	        SC_Scorecard_Master__c question13 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question13;
	        
	        SC_Scorecard_Master__c question131 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question131;
	        
	        SC_Scorecard_Master__c question132 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question132;
	        
	        SC_Scorecard_Master__c question133 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question133;
	        
	        SC_Scorecard_Master__c question134 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question134;
	        
	        SC_Scorecard_Master__c question135 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question135;
	        
	        SC_Scorecard_Master__c question136 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question136;
	        
	        SC_Scorecard_Master__c question12 = SC_DataFactory.createTestQuestionOpportunity();
	        editController.newQuestion = question12;
	        editController.questionName = 'Streamlined buying process';
	        editController.cancel();
	        
	        List<SC_Scorecard_Master__c> questionList = [Select Id from SC_Scorecard_Master__c where SC_Type__c = 'Opportunity Criteria'];
	        System.assertEquals(questionList.size(), 2);
        Test.stopTest();
    }
}