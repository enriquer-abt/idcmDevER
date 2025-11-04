public class AccountTeamAssignmentBatch_RME implements Database.Batchable<sObject>, Database.Stateful {
    public List<Team_Member__c> lstTeamMember = new List<Team_Member__c>([Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c,Case_Access__c,
                                                                          Contact_Access__c,Opportunity_Access__c, IsChanged__c, Territory_Map__r.Sales_Organization__c,
                                                                          Territory_Map__r.Country_Code__c,Territory_Map__r.City_Code__c,Territory_Map__r.Geography__c, Territory_Map__r.Africa_Regions__c
                                                                          FROM Team_Member__c Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'RME']);
    private integer count = 0;
    Set<String> accountregions = new Set<String>();
    public Database.QueryLocator start(Database.BatchableContext bc) {
        for(Team_Member__c lstmembers: lstTeamMember){
            accountregions.add(lstmembers.Territory_Map__r.Africa_Regions__c);
        }
        System.debug('Size: '+accountregions.size()+' List: '+accountregions);
        
        //Get all the Team MEmber records which are updated in the system
        return Database.getQueryLocator(
            'Select ID,UserId,AccountId, Account.Account_Region__c,Account.City_Code__c,Account.Geography__c,Account.Sales_Organization__c FROM AccountTeamMember WHERE Account.Geography__c = \'RME\'AND Account.Account_Region__c IN: accountregions'
        ); 
    }
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        //Call the UpdateAccountTeam() and pass the records to update Account team
        //count++;
        System.debug('lstTeamMember: ' + lstTeamMember + 'Scope: ' + scope);
        AccountTeamAssignmentBatchHelper_RME.UpdateAccountTeam(scope,lstTeamMember);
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