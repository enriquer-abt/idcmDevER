/*
* Class Name: AccountTeamAssignmentBatch
* Description: AccountTeamAssignmentBatch class is a Batch Class
                This class fetches Team Member records to update Account Team.
* Created By: Sumanta Das, Deloitte
* Modified By : Optimized for performance and governor limit compliance
*/
public class AccountTeamAssignmentBatch implements Database.Batchable<sObject>, Database.Stateful{
    // ARID- 1388 Start        
    private Set<String> salesOrgs = new Set<String>();
    private List<Team_Member__c> lstTeamMember = new List<Team_Member__c>();
    private Integer count = 0;
    
    // Store the batch context to use in finish method
    private Database.BatchableContext bc;
    
    public AccountTeamAssignmentBatch() {
        // Initialize the team member list in constructor to avoid immediate execution
        // This prevents governor limits in constructor
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        this.bc = bc;
        
        // Query team members in the start method to avoid immediate execution
        lstTeamMember = [
            Select ID, Member__c, Active__c, Team_Role__c, Account_Access__c, Case_Access__c,
                    Contact_Access__c, Opportunity_Access__c, IsChanged__c, Territory_Map__r.Sales_Organization__c,
                    Territory_Map__r.Country_Code__c, Territory_Map__r.Geography__c 
            FROM Team_Member__c 
            Where IsChanged__c = True AND Territory_Map__r.Geography__c = 'EUR'
        ];
        
        // Collect sales organizations from team members
        for(Team_Member__c lstmembers: lstTeamMember){
            if(lstmembers.Territory_Map__r != null && lstmembers.Territory_Map__r.Sales_Organization__c != null) {
                salesOrgs.add(lstmembers.Territory_Map__r.Sales_Organization__c);
            }
        }
        
        System.debug('Size: '+salesOrgs.size()+' List: '+salesOrgs);
        
        // Get all the AccountTeamMember records which are updated in the system
        String query = 'Select ID,UserId,AccountId,Account.Sales_Organization__c,Account.Geography__c FROM AccountTeamMember WHERE Account.Geography__c = \'EUR\'';
        
        // Only include IN clause if salesOrgs set is not empty
        if(!salesOrgs.isEmpty()) {
            query += ' AND Account.Sales_Organization__c IN :salesOrgs';
        }
        
        return Database.getQueryLocator(query); 
    }
    
    public void execute(Database.BatchableContext bc, List<AccountTeamMember> scope){
        // Call the UpdateAccountTeam() and pass the records to update Account team
        count++;
        
        // Validate scope is not empty before processing
        if(scope != null && !scope.isEmpty()) {
            AccountTeamAssignmentBatchHelper.UpdateAccountTeam(scope, lstTeamMember);
        }
        
        // ARID- 1388 Ends
    }    
    
    public void finish(Database.BatchableContext bc){
        // Execute any post-processing operations
        System.debug('Number of times execution method fired: '+ count);
        
        // Only update team members if we have records to update
        if(lstTeamMember != null && !lstTeamMember.isEmpty()) {
            List<Team_Member__c> lstToUpdateMembers = new List<Team_Member__c>();
            for(Team_Member__c lstMember : lstTeamMember){
                if(lstMember != null) {
                    lstMember.IsChanged__c = false;
                    lstToUpdateMembers.add(lstMember);
                }
            }
            
            try{
                if(!lstToUpdateMembers.isEmpty()) {
                    database.update(lstToUpdateMembers, false);
                }
            } catch (Exception ex){
                System.debug('Error updating team members: ' + ex.getMessage());
                // Log error to custom settings or use platform event if needed
            }
        }
    }    
}
