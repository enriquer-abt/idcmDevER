/** 
********************************************************************************
Apex Class Name - SC_OpenOpportunityValidationCtlr_test
Version - 1.0
Created Date - Jan 21, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_OpenOpportunityValidationCtlr
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
********************************************************************************
**/
@isTest(seeAllData=false)
public class SC_OpenOpportunityValidationCtlr_Test {
    
    @testSetup
    public static void testSetUp(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        tcsObj.Disable_All_Triggers__c = true;
        update tcsObj;
        SC_DataFactory.createCustomSettingData();
        
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
        Contact con = SC_DataFactory.createTestContact(acc.Id);
        insert con;
        
        Opportunity opp = SC_DataFactory.createTestOpportunity(u.Id, acc.Id, con.Id);
        insert opp;
        
        SC_Scorecard__c scorecard = SC_DataFactory.createTestScorecard(opp.Id);
        insert scorecard;
    }
  }
    
    public static testmethod void testMethod1(){
        SC_Scorecard__c scorecard = [Select Id,SC_Opportunity__r.StageName from SC_Scorecard__c where SC_Opportunity__r.name = 'Test Opportunity' limit 1];
        Test.startTest();
            PageReference scorecardPage = Page.SC_OpenOpportunityValidation;
            test.setCurrentPage(scorecardPage); 
            ApexPages.currentPage().getParameters().put('Id', scorecard.Id);
            ApexPages.standardController stdCon = new  ApexPages.standardController(scorecard);
            SC_OpenOpportunityValidationCtlr ctlr = new SC_OpenOpportunityValidationCtlr(stdCon);
            ctlr.validateOpportunity();
            System.assertEquals(scorecard.SC_Opportunity__r.StageName,'Qualify');
        Test.stopTest();
        
    }
    
    public static testmethod void testMethod2(){
        SC_Scorecard__c scorecard = [Select Id,SC_Opportunity__r.StageName from SC_Scorecard__c where SC_Opportunity__r.name='Test Opportunity' limit 1];
        Test.startTest();
            PageReference scorecardPage = Page.SC_OpenOpportunityValidation;
            test.setCurrentPage(scorecardPage); 
            ApexPages.currentPage().getParameters().put('Id', scorecard.Id);
            ApexPages.standardController stdCon = new  ApexPages.standardController(scorecard);
            SC_OpenOpportunityValidationCtlr ctlr = new SC_OpenOpportunityValidationCtlr(stdCon);
            ctlr.validateOpportunity();
            System.assertEquals(scorecard.SC_Opportunity__r.StageName,'Qualify');
        Test.stopTest();
    }
    
    public static testmethod void testMethod3(){
        Opportunity opp = [Select Id,StageName from Opportunity where name='Test Opportunity'];
        opp.StageName = 'Implement';
        //opp.SC_PO_Obtained_Date__c = Date.today();
        //opp.SC_Signed_Agreement_Date__c = Date.today();
        //opp.SC_Verbal_Commitment_Date__c = Date.today();
        update opp;
        SC_Scorecard__c scorecard=[Select Id,SC_Opportunity__r.StageName from SC_Scorecard__c where SC_Opportunity__c = :opp.Id limit 1];
        Test.startTest();
            PageReference scorecardPage = Page.SC_OpenOpportunityValidation;
            test.setCurrentPage(scorecardPage); 
            ApexPages.currentPage().getParameters().put('Id', scorecard.Id);
            ApexPages.standardController stdCon = new  ApexPages.standardController(scorecard);
            SC_OpenOpportunityValidationCtlr ctlr = new SC_OpenOpportunityValidationCtlr(stdCon);
            ctlr.validateOpportunity();
            System.assertEquals(scorecard.SC_Opportunity__r.StageName,'Implement');
        Test.stopTest();
    }
}