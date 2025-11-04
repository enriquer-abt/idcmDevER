/*
* Class Name: SC_DataFactory
* Description: SC_DataFactory class is used to create test setup data for test classes.
* Created By: Mayur Jaiswal, Deloitte
*Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: Added role on insertion of user.
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/
public class SC_DataFactory {
    
    // Create Test User For Test Classes
    public static User createTestUser(){
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            UserRoleId =[Select Id from UserRole WHERE Name ='System Administrator'].Id,
            LastName = 'last',
            Email = 'testuser000@abbott.com',
            Username = System.now().getTime()+'testuser000@abbott.com',
            CompanyName = 'ABBOTT',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        return u;
    }
    
    //Create Account Record For Test Classes  
    public static Account createTestAccount(Id userId){
        Account acc = new Account(Name = 'Test Account');
        Id ausAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
        acc.RecordTypeId = ausAccountRecordTypeId;
        acc.Billingstreet ='test';
        acc.Billingcity ='test';
        acc.BillingPostalCode ='52435';
        acc.BillingState = 'test';
        acc.BillingCountry = 'USA';
        acc.Geography__c = 'USA';
        acc.OwnerId = userId;
        return acc;
    }
     public static Account createRMETestAccount(){
        Account acc = new Account(Name = 'RME Test Account');
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.RecordTypeId = customerAccountRecordTypeId;
        acc.Geography__c = 'RME';
        acc.Account_Region__c = 'Middle East';
        acc.BillingPostalCode ='52435';
        acc.BillingCountry = 'test';
        acc.Account_Type__c = 'Hospital';
        acc.Business_Unit__c = 'CM';
        acc.SalesRepCM__c = 'TestCM';

        return acc;
    }
    
    public static Account createCHNTestAccount(){
        Account acc = new Account(Name = 'CHN Test Account');
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.RecordTypeId = customerAccountRecordTypeId;
        acc.Geography__c = 'CHN';
        acc.BillingPostalCode ='52435';
        acc.BillingCountry = 'test';
        acc.BillingState ='Beijing';
        acc.BillingCity = 'test';
        acc.Account_Type__c = 'Hospital';
        acc.Business_Unit__c = 'CM';
        acc.SalesRepCM__c = 'TestCM';

        return acc;
    }
    
        public static Account createAPACTestAccount(){
        Account acc = new Account(Name = 'APAC Test Account');
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.RecordTypeId = customerAccountRecordTypeId;
        acc.Geography__c = 'APAC';
        acc.Account_Region__c = 'Indonesia';
        acc.Billingstate = 'test';
        acc.CM_Region__c = '부산울산경남';
        acc.ID_Region__c= '대구/경상북도';
        acc.BillingPostalCode ='52435';
        acc.BillingCountry = 'Brunei';
        acc.BillingCity = 'Test';
        acc.Account_Type__c = 'Hospital';
        acc.Business_Unit__c = 'CM';
        acc.SalesRepCM__c = 'TestCM';

        return acc;
    }
    
     public static Account createAPACTestAccount2(){
        Account acc = new Account(Name = 'APAC Test Account2');
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        acc.RecordTypeId = customerAccountRecordTypeId;
        acc.Geography__c = 'APAC';
        acc.Account_Region__c = 'Indonesia';
        acc.BillingState = 'test';
        acc.CM_Region__c = '부산울산경남';
        acc.ID_Region__c ='부산/울산/경상남도';
        acc.BillingPostalCode ='52435';
        acc.BillingCountry = 'Brunei';
        acc.BillingCity = 'test';
        acc.Account_Type__c = 'Hospital';
        acc.Business_Unit__c = 'CM';
        acc.SalesRepCM__c = 'TestCM';

        return acc;
    }
    
    
    
    //Create Contact Record For Test Classes 
    public static Contact createTestContact(Id accId){
      //  Id usaContactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('AUS Contact').getRecordTypeId();
        Contact con = new Contact();
        con.FirstName = 'Test';
        con.LastName = 'Contact';
        con.AccountId = accId;
     //   con.RecordTypeId = usaContactRecordTypeId;
        return con;
    }

    //Create Opportunity Record For Test Classes     
    public static Opportunity createTestOpportunity(Id userId, Id accId,Id conId){
        Opportunity opp = new Opportunity();
        Opp.This_is_NOT_a_Contract_Renewal__c = TRUE;
        opp.OwnerId = userId;
        opp.Name = 'Test Opportunity';
        opp.AccountId = accId;
        opp.Primary_Contact__c = conId;
        opp.StageName = 'Qualify';
        opp.CloseDate = Date.today();
        return opp;
    }
    
    //Create Scorecsrd Master Record For Test Classes 
    public static SC_Scorecard_Master__c createTestQuestionBusiness(){
        SC_Scorecard_Master__c question = new SC_Scorecard_Master__c();
        question.SC_Question__c = 'Identified key stakeholders personal wins';
        question.SC_Description__c = 'Customer has communicated personal reasons to support change.';
        Schema.DescribeSObjectResult rtType = Opportunity.SObjectType.getDescribe();
        List<Schema.RecordTypeInfo> rtInfo = rtType.getRecordTypeInfos();
        String masterType = rtInfo[0].getDeveloperName();
        question.SC_Available_Record_Types__c='AUS_Opportunity;US_CM_Opportunity;USA_Opportunity;USA_Loss_Risk;'+masterType;
        question.SC_Status__c = 'Active';
        question.SC_Type__c = 'Business Criteria';
        question.SC_Order__c = 1.0;
        question.SC_Weightage__c = 4.0;
        return question;
    }
    
    //Create Opportunity Criteria Scorecsrd Master Record For Test Classes
    public static SC_Scorecard_Master__c createTestQuestionOpportunity(){
        SC_Scorecard_Master__c question = new SC_Scorecard_Master__c();
        question.SC_Question__c = 'Streamlined buying process';
        question.SC_Description__c = 'Customer buying process can be easily defined and navigated.';
        question.SC_Status__c = 'Active';
        question.SC_Type__c = 'Opportunity Criteria';
        Schema.DescribeSObjectResult rtType = Opportunity.SObjectType.getDescribe();
        List<Schema.RecordTypeInfo> rtInfo = rtType.getRecordTypeInfos();
        String masterType = rtInfo[0].getDeveloperName();
        question.SC_Available_Record_Types__c='AUS_Opportunity;US_CM_Opportunity;USA_Opportunity;USA_Loss_Risk;'+masterType;
        question.SC_Order__c = 1.0;
        question.SC_Weightage__c = 4.0;
        return question;
    }
    
    //Create Scorecsrd Data For Test Classes
    public static SC_Scorecard__c createTestScorecard(Id oppId){
        SC_Scorecard__c scorecard = new SC_Scorecard__c();
        scorecard.SC_Opportunity__c = oppId;
        scorecard.SC_Status__c = 'Active';
        scorecard.SC_Total_Score__c = 12.0;
        return scorecard; 
    }
    public static Territory_Map__c createTestRMETerritoryMap(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('RME_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap1 = new Territory_Map__c();
        tmap1.Geography__c = 'RME';
        tmap1.Africa_Regions__c = 'Middle East';
        tmap1.CurrencyIsoCode = 'USD';
        tmap1.RecordTypeId = recTypeTM;
        return tmap1;
    }
     public static Territory_Map__c createTestCHNTerritoryMap(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('CHN_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap1 = new Territory_Map__c();
        tmap1.Geography__c = 'CHN';
        tmap1.Country_Code__c = 'China';
        tmap1.State_Province__c = 'Beijing';
        tmap1.CHN_Province__c ='北京';
        tmap1.CurrencyIsoCode = 'CNY';
        tmap1.RecordTypeId = recTypeTM;
        return tmap1;
    }
    
    public static Territory_Map__c createTestCHNTerritoryMap2(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('CHN_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap2 = new Territory_Map__c();
        tmap2.Geography__c = 'CHN';
        tmap2.Country_Code__c = 'China';
        tmap2.State_Province__c = 'Tianjin';
        tmap2.CHN_Province__c ='天津';
        tmap2.CurrencyIsoCode = 'CNY';
        tmap2.RecordTypeId = recTypeTM;
        return tmap2;
        
    }
     public static Territory_Map__c createTestEURTerritoryMap(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('EU_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap4 = new Territory_Map__c();
        tmap4.Geography__c = 'EUR';
        tmap4.Sales_Organization__c = '1075';
        tmap4.CurrencyIsoCode = 'USD';
        tmap4.RecordTypeId = recTypeTM;
        return tmap4;
    }
    
    public static Territory_Map__c createTestRMETerritoryMap2(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('RME_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap1 = new Territory_Map__c();
        tmap1.Geography__c = 'RME';
        tmap1.Africa_Regions__c = 'Russia';
        tmap1.CurrencyIsoCode = 'USD';
        tmap1.RecordTypeId = recTypeTM;
        return tmap1;
    }
     public static Territory_Map__c createTestAPACTerritoryMap(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('APAC_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap2 = new Territory_Map__c();
        tmap2.Geography__c = 'APAC';
        tmap2.Africa_Regions__c = 'Indonesia';
        tmap2.CurrencyIsoCode = 'USD';
        tmap2.RecordTypeId = recTypeTM;
        return tmap2;
    }
    public static Territory_Map__c createTestAPACTerritoryMap1(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('APAC_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap3 = new Territory_Map__c();
        tmap3.Geography__c = 'APAC';
        tmap3.ID_Region__c = '대구/경상북도';
        tmap3.CurrencyIsoCode = 'USD';
        tmap3.RecordTypeId = recTypeTM;
        return tmap3;
    }
    public static Territory_Map__c createTestAPACTerritoryMap2(){
       Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByDeveloperName().get('APAC_Territory_Map').getRecordTypeId();
        Territory_Map__c tmap4 = new Territory_Map__c();
        tmap4.Geography__c = 'APAC';
        tmap4.ID_Region__c = '대전/충청도';
        tmap4.CurrencyIsoCode = 'USD';
        tmap4.RecordTypeId = recTypeTM;
        return tmap4;
    }
    
    
    //Create Q2C Data For Test Classes
    public static Quote_to_Contract__c createTestQ2C(Id oppId, Id accId, Id recTypeId){
        Quote_to_Contract__c q2c = new Quote_to_Contract__c();
        q2c.Account__c = accId;
        q2c.Opportunity__c = oppId;
        q2c.RecordTypeId = recTypeId;
        q2c.Sales_User_Segment__c = 'ID POL';
        q2c.Request_Subtype__c = 'New';
        q2c.Status__c = 'Not Submitted';
        q2c.Equipment_Acquisition_Type__c = 'Reagent Rental';
        q2c.Distributor_Name__c = 'FDI';
        q2c.Contract_Length_months__c = '12';
        q2c.Original_Contract_Start_Date__c = Date.today();
		q2c.This_is_NOT_a_Contract_Renewal__c = TRUE;
        q2c.CurrencyIsoCode = 'USD';
        q2c.Distributor_Customer_Code__c = '212345678';
        q2c.Distributor_Name__c ='DIRECT SALE';
        return q2c;
    }
    
    //Create Scorecsrd Item Record Test Classes
    public static SC_Scorecard_Item__c createTestScorecardResponse(Id scorecardId){
        SC_Scorecard_Item__c scData = new SC_Scorecard_Item__c();
        scData.SC_Current_Score__c = 6.0;
        scData.SC_Scorecard_Master__c = scorecardId;
        scData.SC_Question__c = 'Identified key stakeholders personal wins';
        scData.SC_Response__c = 'Yes';
        return scData;
    }
    
    
    //Create Required Custom Settign Data For Test Classes
    public static Void createCustomSettingData() {
        RecordType accRecType = [Select Id from RecordType where SObjectType =: 'Account' Limit 1];
        Custom_Setting__c csc = new Custom_Setting__c();
        csc.Name = 'OPPT_HISTORY_DETAIL_ON_OFF';
        csc.Parameter_Value__c = 'ON';
        insert csc;
        
        CS_Account_Assignment__c cs_acct_on_off = new CS_Account_Assignment__c();
        cs_acct_on_off.Name ='ACCOUNT_ASSIGNMENT_ON_OFF' ;
        cs_acct_on_off.Value__c = 'On';
        insert cs_acct_on_off;
        
        CS_Account_Assignment__c cs_acct_on_off_testing = new CS_Account_Assignment__c();
        cs_acct_on_off_testing.Name ='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING' ;
        cs_acct_on_off_testing.Value__c = 'On';
        insert cs_acct_on_off_testing;
        
        CS_Account_Assignment__c cs_acct_assign_record = new CS_Account_Assignment__c();
        cs_acct_assign_record.Name ='ACCT_ASSIGNMENT_RECORD_TYPES' ;
        cs_acct_assign_record.Value__c = accRecType.Id;
        insert cs_acct_assign_record;
        
        CS_Account_Assignment__c cs_acct_assign_acct = new CS_Account_Assignment__c();
        cs_acct_assign_acct.Name ='ACCT_ASSIGNMENT_ACCT_TYPE_EXC' ;
        cs_acct_assign_acct.Value__c = 'testText';
        insert cs_acct_assign_acct;
    }
    
}