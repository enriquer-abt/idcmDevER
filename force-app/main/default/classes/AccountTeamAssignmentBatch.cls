/*
* Class Name: AccountTeamAssignmentBatch
* Description: AccountTeamAssignmentBatch class is a Batch Class
                This class fetch the Team Member records to update Account Team.
* Created By: Sumanta Das, Deloitte
* Modified By :
*/
public class AccountTeamAssignmentBatch implements Database.Batchable<sObject>, Database.Stateful{
    // ARID- 1388 Start        
    public List<Team_Member__c> lstTeamMember = new List<Team_Member__c>([Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c,Case_Access__c,
                                                                          Contact_Access__c,Opportunity_Access__c, IsChanged__c, Territory_Map__r.Sales_Organization__c,
                                                                          Territory_Map__r.Country_Code__c,Territory_Map__r.Geography__c 
                                                                          FROM Team_Member__c Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'EUR']);
    private integer count = 0;
    Set<String> salesOrgs = new Set<String>();
    public Database.QueryLocator start(Database.BatchableContext bc) {
        for(Team_Member__c lstmembers: lstTeamMember){
            salesOrgs.add(lstmembers.Territory_Map__r.Sales_Organization__c);
            }
        System.debug('Size: '+salesOrgs.size()+' List: '+salesOrgs);
        
        //Get all the Team MEmber records which are updated in the system
        return Database.getQueryLocator(
            'Select ID,UserId,AccountId,Account.Sales_Organization__c,Account.Geography__c FROM AccountTeamMember WHERE Account.Geography__c = \'EUR\'AND Account.Sales_Organization__c IN: salesOrgs'
        ); 
    }
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        //Call the UpdateAccountTeam() and pass the records to update Account team
        count++;
        AccountTeamAssignmentBatchHelper.UpdateAccountTeam(scope,lstTeamMember);
        // ARID- 1388 Ends
    }    
    public void finish(Database.BatchableContext bc){
        // execute any post-processing operations
        System.debug('Number of time execution method fired: '+ count);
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