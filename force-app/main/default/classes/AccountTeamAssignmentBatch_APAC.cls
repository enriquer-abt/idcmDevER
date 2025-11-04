public class AccountTeamAssignmentBatch_APAC implements Database.Batchable<sObject>, Database.Stateful {
    public List<Team_Member__c> lstTeamMember = new List<Team_Member__c>([Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c,Case_Access__c,
                                                                          Contact_Access__c,Opportunity_Access__c, IsChanged__c, Territory_Map__r.Sales_Organization__c,
                                                                          Territory_Map__r.Country_Code__c,Territory_Map__r.City_Code__c,Territory_Map__r.Geography__c, Territory_Map__r.ID_Region__c,
                                                                          Territory_Map__r.Africa_Regions__c, Territory_Map__r.CM_Region__c, Territory_Map__r.State_Province__c
                                                                          FROM Team_Member__c Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'APAC']);
    private integer count = 0;
    Set<String> accountregions = new Set<String>();
    Set<String> idRegions = new Set<String>();
    Set<String> cmRegions = new Set<String>();
    Set<String> billingStates = new Set<String>();
    public Database.QueryLocator start(Database.BatchableContext bc) {
        for(Team_Member__c lstmembers: lstTeamMember){
            if(lstmembers.Territory_Map__r.Africa_Regions__c != null){
            accountregions.add(lstmembers.Territory_Map__r.Africa_Regions__c);
            }if(lstmembers.Territory_Map__r.ID_Region__c !=null ){
            idRegions.add(lstmembers.Territory_Map__r.ID_Region__c);
            }if(lstmembers.Territory_Map__r.CM_Region__c !=null){
            cmRegions.add(lstmembers.Territory_Map__r.CM_Region__c);
             }if(lstmembers.Territory_Map__r.State_Province__c != null){
            billingStates.add(lstmembers.Territory_Map__r.State_Province__c);
             }      
        }
        System.debug('Size: '+accountregions.size()+' List: '+accountregions);
        
        //Get all the Team MEmber records which are updated in the system
         return Database.getQueryLocator(
            'Select ID,UserId,AccountId, Account.BillingState, Account.ID_Region__c, Account.Account_Region__c, Account.CM_Region__c, Account.Geography__c,Account.Sales_Organization__c FROM AccountTeamMember WHERE Account.Geography__c = \'APAC\'AND (Account.ID_Region__c IN: idRegions OR  Account.BillingState IN: billingStates)' 
        );
    } 
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        //Call the UpdateAccountTeam() and pass the records to update Account team
        //count++;
        System.debug('lstTeamMember: ' + lstTeamMember + 'Scope: ' + scope);
        AccountTeamAssignmentBatchHelper_APAC.UpdateAccountTeam(scope,lstTeamMember);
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