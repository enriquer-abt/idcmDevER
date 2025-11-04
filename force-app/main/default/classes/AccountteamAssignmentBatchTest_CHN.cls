@isTest
public class AccountteamAssignmentBatchTest_CHN {
    @testSetup
    public static void setUpMethod(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
        User u = SC_DataFactory.createTestUser();
        insert u;
        Id userProfileId = [SELECT Id FROM Profile WHERE Name = 'CHN Sales - ID'].Id;
        Id UserRoleId =[Select Id from UserRole WHERE Name ='CHN Sales and Marketing'].Id;
        List<User> standardUserList = new List<User>();
        User stdUser;
        for(Integer i = 0; i < 3; i++){
            stdUser = new User();
            stdUser.ProfileId = userProfileId;
            stdUser.UserRoleId = UserRoleId;
            stdUser.LastName = 'testlast '+i;
            stdUser.Email = 'testuser00001@abbott.com';
            stdUser.Username = i+'testuser00001@abbott.com';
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
        //CS_Account_Assignment__c CSAccAssign = SC_DataFactory.createCustomSettingData();
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
        
        
        List<Territory_Map__c> mapList = new List<Territory_Map__c>();
        Territory_Map__c tmap1 = SC_DataFactory.createTestCHNTerritoryMap();
           maplist.add(tmap1);
            Territory_Map__c tmap2 = SC_DataFactory.createTestCHNTerritoryMap2();
           maplist.add(tmap2);
           insert maplist;
        
        List<Team_Member__c> memberList = new List<Team_Member__c>();
        Team_Member__c member1 = new Team_Member__c();
        member1.CurrencyIsoCode = 'CNY';
        member1.Account_Access__c = 'Edit';
        member1.Case_Access__c = 'Edit';
        member1.Contact_Access__c = 'Edit';
        //member1.Opportunity_Access__c = 'Edit';
        member1.Active__c = true;
        member1.Team_Role__c = 'Account Manager';
        member1.Member__c = standardUserList[0].Id;
        member1.Territory_Map__c = tmap1.Id;
        memberList.add(member1);
        
        Team_Member__c member2 = new Team_Member__c();
        member2.CurrencyIsoCode = 'CNY';
        member2.Account_Access__c = 'Edit';
        member2.Case_Access__c = 'Edit';
        member2.Contact_Access__c = 'Edit';
        //member2.Opportunity_Access__c = 'Edit';
        member2.Active__c = true;
        member2.Team_Role__c = 'CM - Account Executive';
        member2.Territory_Map__c = tmap1.Id;
        member2.Member__c = standardUserList[1].Id;
        memberList.add(member2);
        
        Team_Member__c member3 = new Team_Member__c();
        member3.CurrencyIsoCode = 'CNY';
        member3.Account_Access__c = 'Edit';
        member3.Case_Access__c = 'Edit';
        member3.Contact_Access__c = 'Edit';
        //member3.Opportunity_Access__c = 'Edit';
        member3.Active__c = true;
        member3.Team_Role__c = 'CM - Technical Consultant';
        member3.Territory_Map__c = tmap2.Id;
        member3.Member__c = standardUserList[2].Id;
        memberList.add(member3);
        
        insert memberList;
        
        
        Account acc = SC_DataFactory.createCHNTestAccount();
         System.runAs(standardUserList[0]){
            insert acc;
        }
    }
   } 
    @isTest 
    static void AccountTeamAssignmentSchedularTest_CHN(){
        Team_Member__c teamMember = [SELECT id, Active__c, Team_Role__c FROM Team_Member__c WHERE Team_Role__c = 'CM - Account Executive' limit 1];
        teamMember.Active__c = false;
        update teamMember;
        List<AccountTeamMember> atm = [Select Id, AccountId FROM AccountTeamMember WHERE Account.Name = 'CHN Test Account'];
        System.debug('Account Team Members : '+atm);
        String CRON_EXP = '0 0 23 * * ?';
        AccountTeamAssignmentSchedular_CHN accTeamSch = new AccountTeamAssignmentSchedular_CHN();
        Test.startTest();
        String jobId = system.schedule('ScheduledApexTest',CRON_EXP, accTeamSch);
        Test.stopTest();
        
    }
    
    @isTest static void userTriggerTest(){
        user u = [SELECT ID, Username, IsActive FROM USER Where Username = '0testuser00001@abbott.com' limit 1];
        u.IsActive = false;
        Test.startTest();
        update u;
        Test.stopTest();
    }
    

}