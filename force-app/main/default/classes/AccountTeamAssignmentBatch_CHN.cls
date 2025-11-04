/*
* Class Name: AccountTeamAssignmentBatch CHN
* Description: AccountTeamAssignmentBatch class is a Batch Class
                This class fetch the Team Member records to update Account Team.
* Created By: Geetha Katta
* Created Date: 01-21-2022
* Modified By :
*/
public class AccountTeamAssignmentBatch_CHN implements Database.Batchable<sObject>, Database.Stateful{
    
    public List<Team_Member__c> lstTeamMember = new List<Team_Member__c>([Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c,Case_Access__c,
                                                                          Contact_Access__c,Opportunity_Access__c, IsChanged__c, Territory_Map__r.State_Province__c,
                                                                          Territory_Map__r.CHN_Province__c,Territory_Map__r.Geography__c 
                                                                          FROM Team_Member__c Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'CHN']);
    //private integer count = 0;
    Set<String> statecodes = new Set<String>();
    Set<String> provinceCodes = new Set<String>();
    public Database.QueryLocator start(Database.BatchableContext bc) {
        for(Team_Member__c lstmembers: lstTeamMember){
            if(lstmembers.Territory_Map__r.State_Province__c!=null){
            stateCodes.add(lstmembers.Territory_Map__r.State_Province__c);
            }if(lstmembers.Territory_Map__r.CHN_Province__c!=null){
            provinceCodes.add(lstmembers.Territory_Map__r.CHN_Province__c);
         }
             System.debug('Size: '+provinceCodes.size()+' List: '+provinceCodes);
       }
        //Get all the Team MEmber records which are updated in the system
        return Database.getQueryLocator(
            'Select ID,UserId,AccountId,Account.BillingState,Account.Geography__c,Account.Sales_Organization__c FROM AccountTeamMember WHERE Account.Geography__c = \'CHN\' AND (Account.BillingState IN: provinceCodes OR Account.BillingState IN: stateCodes)'
        );
        
    }
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        //Call the UpdateAccountTeam() and pass the records to update Account team
        //count++;
        System.debug('lstTeamMember: ' + lstTeamMember + 'Scope: ' + scope);
        AccountTeamAssignmentBatchHelper_CHN.UpdateAccountTeam(scope,lstTeamMember);
        system.debug('entered batch helper');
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