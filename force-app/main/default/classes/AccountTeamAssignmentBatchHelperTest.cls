/*
* Class Name: AccountTeamAssignmentBatchHelperTest
* Description: AccountTeamAssignmentBatchHelperTest class is a Test class for AccountTeamAssignmentBatchHelper 
* Created By: Deloitte
* Created Date: 6/11/2019
* Modified By : Geetha Katta
* Modified Date : 1/14/2021
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/
@isTest
public class AccountTeamAssignmentBatchHelperTest {
     @testSetup
    public static void setUpMethod(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        User u = SC_DataFactory.createTestUser();
        insert u;
        Id userProfileId = [SELECT Id FROM Profile WHERE Name = 'EUR Sales - CM'].Id;
        Id UserRoleId =[Select Id from UserRole WHERE Name ='EUR ID Director - Nordics'].Id;
        List<User> standardUserList = new List<User>();
        User stdUser;
        for(Integer i = 0; i < 3; i++){
            stdUser = new User();
            stdUser.ProfileId = userProfileId;
            stdUser.UserRoleId = UserRoleId;
            stdUser.LastName = 'testlast '+i;
            stdUser.Email = 'testuser000@abbott.com';
            stdUser.Username = i+'testuser000@abbott.com';
            stdUser.CompanyName = 'ABBOTT';
            stdUser.Title = 'title';
            stdUser.Alias = 'alias';
            stdUser.TimeZoneSidKey = 'America/Los_Angeles';
            stdUser.EmailEncodingKey = 'UTF-8';
            stdUser.LanguageLocaleKey = 'en_US';
            stdUser.LocaleSidKey = 'en_US';
            standardUserList.add(stdUser);
        }
        
        insert standardUserList;
        List<CS_Account_Assignment__c> CSAccAssign = new List<CS_Account_Assignment__c>();
        
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        CSAccAssign.add(c3);

        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        CSAccAssign.add(c);
        
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        CSAccAssign.add(c1);
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        CSAccAssign.add(c2);
        
        CS_Account_Assignment__c c4=new CS_Account_Assignment__c();
        c4.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c4.Value__c='USA:EUR';
        CSAccAssign.add(c4);
           
        CS_Account_Assignment__c c5=new CS_Account_Assignment__c();
        c5.Name='ACCT_ASSIGNMENT_SalesOrg';
        c5.Value__c='1087:1057:1044:1054:1048:1049:1067';
        CSAccAssign.add(c5);
        
        Insert CSAccAssign;
        
        TriggerCustomSetting__c tcs = new TriggerCustomSetting__c();
        tcs.Disable_All_Triggers__c = false;
        tcs.Disable_Account_Trigger__c = false;
        insert tcs;
        
        List<Territory_Map__c> mapList = new List<Territory_Map__c>();
        Id recTypeTM = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('EU Territory Map').getRecordTypeId();
        Territory_Map__c tmap1 = new Territory_Map__c();
        tmap1.Geography__c = 'EUR';
        tmap1.Country_Code__c = 'UK';
        tmap1.Sales_Organization__c = '1075';
        tmap1.CurrencyIsoCode = 'USD';
        tmap1.RecordTypeId = recTypeTM;
        Insert tmap1;

        
        List<Team_Member__c> memberList = new List<Team_Member__c>();
        Team_Member__c member1 = new Team_Member__c();
        member1.CurrencyIsoCode = 'USD';
        member1.Account_Access__c = 'Edit';
        member1.Case_Access__c = 'Edit';
        member1.Contact_Access__c = 'Edit';
        member1.Opportunity_Access__c = 'Edit';
        member1.Active__c = true;
        member1.Team_Role__c = 'Account Manager';
        member1.Member__c = standardUserList[0].Id;
        member1.Territory_Map__c = tmap1.Id;
        memberList.add(member1);
        
        Team_Member__c member2 = new Team_Member__c();
        member2.CurrencyIsoCode = 'USD';
        member2.Account_Access__c = 'Edit';
        member2.Case_Access__c = 'Edit';
        member2.Contact_Access__c = 'Edit';
        member2.Opportunity_Access__c = 'Edit';
        member2.Active__c = true;
        member2.Team_Role__c = 'CM - Account Executive';
        member2.Territory_Map__c = tmap1.Id;
        member2.Member__c = standardUserList[1].Id;
        memberList.add(member2);
        
        Team_Member__c member3 = new Team_Member__c();
        member3.CurrencyIsoCode = 'USD';
        member3.Account_Access__c = 'Edit';
        member3.Case_Access__c = 'Edit';
        member3.Contact_Access__c = 'Edit';
        member3.Opportunity_Access__c = 'Edit';
        member3.Active__c = true;
        member3.Team_Role__c = 'CM - Technical Consultant';
        member3.Territory_Map__c = tmap1.Id;
        member3.Member__c = standardUserList[2].Id;
        memberList.add(member3);
        
        insert memberList;
        System.debug('Member 1: '+standardUserList[0].Id+' Member 2: '+standardUserList[1].Id+' Member 3: '+standardUserList[2].Id );
        Id recTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account').getRecordTypeId();
        Account acc = New Account();
        acc.RecordTypeId = recTypeId;
        acc.Name = 'Test Account2';
        acc.Geography__c = 'EUR';
        acc.Sales_Organization__c = '1075';
        acc.BillingStreet = '123';
        acc.BillingCity = 'Test';
        acc.BillingState = 'Test';
        acc.BillingPostalCode = '12345';
        acc.BillingCountry = 'Italy';
        acc.Account_Type__c = 'Hospital';
        acc.Business_Unit__c = 'CM';
        acc.SalesRepCM__c = 'TestCM';
        
        System.runAs(standardUserList[0]){
            insert acc;
        }
    }
  }
    @isTest static void AccountTeamAssignmentSchedularTest(){
        Team_Member__c teamMember = [SELECT id, Active__c, Team_Role__c FROM Team_Member__c WHERE Team_Role__c = 'CM - Account Executive' limit 1];
        teamMember.Active__c = false;
        update teamMember;
        List<AccountTeamMember> atm = [Select Id, AccountId FROM AccountTeamMember WHERE Account.Name = 'Test Account2'];
        System.debug('Account Team Members : '+atm);
        String CRON_EXP = '0 0 23 * * ?';
        AccountTeamAssignmentSchedular accTeamSch = new AccountTeamAssignmentSchedular();
        test.startTest();
        String jobId = System.schedule('ScheduledApexTest',CRON_EXP, accTeamSch);
        test.stopTest();
    
    }
    
    @isTest static void userTriggerTest(){
        user u = [SELECT ID, Username, IsActive FROM USER Where Username = '0testuser000@abbott.com' limit 1];
        u.IsActive = false;
        test.startTest();
        update u;
        test.stopTest();
    }

}