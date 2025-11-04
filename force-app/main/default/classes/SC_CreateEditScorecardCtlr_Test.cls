/** 
********************************************************************************
Apex Class Name - SC_CreateEditScorecardCtlr_Test
Version - 1.0
Created Date - Mar 8, 2019
Created By - Mayur Jaiswal
Function - Test Class for SC_CreateEditScorecardCtlr
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
********************************************************************************
**/
@isTest(seeAlldata=false)
public class SC_CreateEditScorecardCtlr_Test {
    
    @testSetup
    public static void testSetUp(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        tcsObj.Disable_All_Triggers__c = true;
        update tcsObj;
        //SC_DataFactory.createCustomSettingData();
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
            SC_CreateEditScorecardCtlr.getScorecardQuestions(opp.Id);
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            System.assertEquals(responseList.size(),0);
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
            
            String scorecardWrapper = SC_CreateEditScorecardCtlr.getScorecardQuestions(opp.Id);
            SC_CreateEditScorecardCtlr.saveScorecard(scoreCardWrapper);
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
    
    @isTest
    public static void test3(){
        Test.startTest();
            Opportunity opp = [Select Id,Name from Opportunity where Name='Test Opportunity'];
        	opp.StageName = 'Close';
        	update opp;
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
            
            String scorecardWrapper = SC_CreateEditScorecardCtlr.getScorecardQuestions(opp.Id);
            SC_CreateEditScorecardCtlr.saveScorecard(scoreCardWrapper);
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            //System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
    
    @isTest
    public static void test5(){
        Test.startTest();
            Opportunity opp = [Select Id,Name from Opportunity where Name='Test Opportunity'];
        	opp.StageName = 'Close';
        	update opp;
            
            
            String scorecardWrapper = SC_CreateEditScorecardCtlr.getScorecardQuestions(opp.Id);
            SC_CreateEditScorecardCtlr.saveScorecard(scoreCardWrapper);
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            //System.assertEquals(responseList.size(),4);
        Test.stopTest();
    }
    
    @isTest
    public static void test4(){
        Test.startTest();
		User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            UserRoleId =[Select Id from UserRole WHERE Name ='System Administrator'].Id,
            LastName = 'lastTest',
            Email = 'lastTest000@abbott.com',
            Username = System.now().getTime()+'lastTest000@abbott.com',
            CompanyName = 'ABBOTT',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        	insert u;
        System.runAs(u){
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
            
            String scorecardWrapper = SC_CreateEditScorecardCtlr.getScorecardQuestions(opp.Id);
            SC_CreateEditScorecardCtlr.saveScorecard(scoreCardWrapper);
            List<SC_Scorecard_Item__c> responseList = [Select Id from SC_Scorecard_Item__c];
            //System.assertEquals(responseList.size(),4);
        }
            
        Test.stopTest();
    }
    
    
    
}