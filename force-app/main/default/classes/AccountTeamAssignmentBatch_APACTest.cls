/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 11-02-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class AccountTeamAssignmentBatch_APACTest{
    @testsetup
    public static void setupTestData(){
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        //Insert Account
        Account accRec = new Account();
        accRec.Name = 'Testing';
        accRec.Account_Type__c = 'GPO';
        accRec.BillingPostalCode = '12345';
        accRec.ShippingPostalCode = '12345';
        accRec.BillingCountry = 'Zimbabwe';
        accRec.Geography__c = 'AFR';
        accRec.Reassign_Account_Team__c = true;
        insert accRec;
        accRec.Geography__c = 'APAC';
        accRec.ID_Region__c = '광주/전라도/제주도';
        accRec.BillingState = 'CA';
        accRec.Account_Region__c = 'Thailand';
        update accRec;
        Contact con = TestDataFactory.createContact(accRec.Id);
         
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(accRec.Id, afrIdOppRecordTypeId);
        opp.CurrencyIsoCode = 'EUR';
        //Update opp;
        
        Territory_Map__c terrMap = new Territory_Map__c();
        terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('APAC Territory Map').getRecordTypeId();
        terrMap.Country_Code__c = 'Thailand';
        terrMap.Geography__c = 'APAC';
        terrMap.ID_Region__c = '부산/울산/경상남도';
        terrMap.State_Province__c = 'CA';
        terrMap.Africa_Regions__c = 'Malaysia';
        terrMap.CM_Region__c = 'Greater Jakarta';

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
    
   
    public static testMethod void testAccountTeamAssignmentSchedular_APAC(){        
                      
        Test.startTest();
        AccountTeamAssignmentBatch_APAC newBatch = new AccountTeamAssignmentBatch_APAC();  
        Database.executeBatch(new ContractCreateRenewalQuoteBatch(),1);
        string cronExpr= '0 0 23 * * ?';
        string jobId= system.schedule('AccountTeamAssignmentSchedular_APAC_Test', cronExpr, new AccountTeamAssignmentSchedular_APAC());
        Database.QueryLocator ql = newBatch.start(null);
        Id job = Database.executeBatch(newBatch,5);
        Test.stopTest();
        
    }
}