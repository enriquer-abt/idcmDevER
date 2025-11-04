/*
* Class Name: OverDue_Wellnesscheck_ChatterPost_Test
* Description: Test class for the class OverDue_Wellnesscheck_ChatterPost.
* Created Date: 04/07/2020
* Created By: Geetha Katta
* Version # : 1: 
* User Story Number/s : ARID-4050
*/
@isTest(SeeAllData=true)
public class OverDue_Wellnesscheck_ChatterPost_Test {
      public static testMethod void testClone(){       
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'EUR';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Angola';
        acc.BillingPostalCode = '31234';
        acc.Geography__c= 'EUR';
        acc.Next_Wellness_Check_Due__c = Datetime.now().addDays(-1).date();
        insert acc;
        
        AccountTeamMember teamMemb = new AccountTeamMember();
        teamMemb.UserId = UserInfo.getUserId();
        teamMemb.AccountId = acc.id;
        teamMemb.TeamMemberRole = 'ID - Hospital Account Executive';
        teamMemb.AccountAccessLevel = 'Edit';
        teamMemb.CaseAccessLevel = '';
        insert teamMemb;
        OverDue_Wellnesscheck_ChatterPost.chatterPostToAccountTeamMembers(new List<Id>{acc.Id});
    }
}