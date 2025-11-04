/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 11-02-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class AccountTeamAssignmentBatch_INDTest{
    @testsetup
    public static void setupTestData(){
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        //Insert Account
        Account accRec = TestDataFactory.createAccount();
        accRec.Geography__c = 'IND';
        accRec.ID_Region__c = 'South';
        accRec.BillingState = 'CA';
        update accRec;
        Contact con = TestDataFactory.createContact(accRec.Id);
         
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(accRec.Id, afrIdOppRecordTypeId);
        opp.CurrencyIsoCode = 'EUR';
        //Update opp;
        
        Territory_Map__c terrMap = new Territory_Map__c();
        terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('IND Territory Map').getRecordTypeId();
        terrMap.Country_Code__c = 'India';
        terrMap.Geography__c = 'IND';
        terrMap.ID_Region__c = 'Central';
        terrMap.State_Province__c = 'India';

        insert terrMap;
            
        Team_Member__c teamMemb = new Team_Member__c();
        teamMemb.Member__c = UserInfo.getUserId();
        teamMemb.Territory_Map__c = terrMap.Id;
        teamMemb.Active__c = true;
        teamMemb.Account_Access__c = 'Edit';
        teamMemb.Team_Role__c = 'Country Manager';

        insert teamMemb;
        
        //SBQQ__Quote__c quote = TestDataFactory.createQuote(opp);
        AccountTeamMember atm = new AccountTeamMember(AccountId = accRec.Id, UserId = u1.id);
        insert atm;
    }
    
   
    public static testMethod void testAccountTeamAssignmentSchedular_IND(){        
                      
        Test.startTest();
        AccountTeamAssignmentBatch_IND newBatch = new AccountTeamAssignmentBatch_IND();  
        Database.executeBatch(new ContractCreateRenewalQuoteBatch(),1);
        string cronExpr= '0 0 23 * * ?';
        string jobId= system.schedule('AccountTeamAssignmentSchedular_IND_Test', cronExpr, new AccountTeamAssignmentSchedular_IND());
        Database.QueryLocator ql = newBatch.start(null);
        Id job = Database.executeBatch(newBatch,5);
        Test.stopTest();
        
    }
}