/*
* Class Name: AccountTeamAssignmentBatch_LAM
* Description: AccountTeamAssignmentBatch_LAM class is a Batch Class
                This class fetch the Team Member records to update Account Team.
* Created By: Geetha Katta
*User Story Number/s : ARID-4207
* Modified By :
*/
public class AccountTeamAssignmentBatch_LAM implements Database.Batchable<sObject>, Database.Stateful {
   public List<Team_Member__c> lstTeamMember = new List<Team_Member__c>([Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c,Case_Access__c,
                                                                          Contact_Access__c,Opportunity_Access__c, IsChanged__c, Territory_Map__r.Sales_Organization__c,
                                                                          Territory_Map__r.Country_Code__c,Territory_Map__r.City_Code__c,Territory_Map__r.Geography__c 
                                                                          FROM Team_Member__c Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'LAM']);
    //private integer count = 0;
    Set<String> countryCodes = new Set<String>();
    public Database.QueryLocator start(Database.BatchableContext bc) {
        for(Team_Member__c lstmembers: lstTeamMember){
            countryCodes.add(lstmembers.Territory_Map__r.Country_Code__c);
        }
        System.debug('Size: '+countryCodes.size()+' List: '+countryCodes);
        
        //Get all the Team MEmber records which are updated in the system
        return Database.getQueryLocator(
            'Select ID,UserId,AccountId,Account.BillingCountry,Account.Geography__c,Account.Sales_Organization__c FROM AccountTeamMember WHERE Account.Geography__c = \'LAM\'AND Account.BillingCountry IN: countryCodes'
        ); 
    }
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        //Call the UpdateAccountTeam() and pass the records to update Account team
        //count++;
        System.debug('lstTeamMember: ' + lstTeamMember + 'Scope: ' + scope);
        AccountTeamAssignmentBatchHelper_AFR.UpdateAccountTeam(scope,lstTeamMember);
    }    
    public void finish(Database.BatchableContext bc){	
        // execute any post-processing operations
        //System.debug('Number of time execution method fired: '+ count);
        List<Team_Member__c> lstToUpdateMembers = new List<Team_Member__c>();
        for(Team_Member__c lstMember : lstTeamMember){
            lstMember.IsChanged__c = false;
            lstToUpdateMembers.add(lstMember);
        }
        try{
            database.update(lstToUpdateMembers,false);
        }catch (Exception ex){
            
        }
    } 

}