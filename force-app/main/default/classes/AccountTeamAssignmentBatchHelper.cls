/*
* Class Name: AccountTeamAssignmentBatchHelper
* Description: AccountTeamAssignmentBatchHelper class is a Helper Class
                This class is called from AccountTeamAssignmentBatch.
* Created By: Sumanta Das, Deloitte
* Modified By :
*/
public With Sharing class AccountTeamAssignmentBatchHelper {
    
    /**
    * ARID- 1338
    * This method is called from AccountTeamAssignmentBatch  
    * to update the account team members
    * @param : List<Account> , List<Team_Member__c>
    * @return : Void
    * Created By : Sumanta Das
    * Modified By :
    */
    Public static void UpdateAccountTeam(List<AccountTeamMember> lstAccountTeamMember, List<Team_Member__c> lstTeamMember){ 
        System.debug('Called from Batch class');
        Map<String,List<Team_Member__c>> teamMemberSalesOrgMap = new Map<String,List<Team_Member__c>>();
        List<Team_Member__c> teamMembersList = new List<Team_Member__c>();
        
        for(Team_Member__c tMember: lstTeamMember){
            teamMembersList = new List<Team_Member__c>();
            if(teamMemberSalesOrgMap.containsKey(tMember.Territory_Map__r.Sales_Organization__c)){
                    teamMembersList = teamMemberSalesOrgMap.get(tMember.Territory_Map__r.Sales_Organization__c);
                }
                teamMembersList.add(tMember);
                teamMemberSalesOrgMap.put(tMember.Territory_Map__r.Sales_Organization__c,teamMembersList);
        }
        
        List<Team_Member__c> relatedTeamMember = new List<Team_Member__c>();
        List<AccountTeamMember> relatedAccTeamMembers = new List<AccountTeamMember>();
        List<AccountTeamMember> delAccountTeamMember = new List<AccountTeamMember>();
        List<AccountTeamMember> lstAccountTeamToInsert = new List<AccountTeamMember>();
        AccountTeamMember atm;
        
        for(AccountTeamMember sObjectAtm: lstAccountTeamMember){
            if(teamMemberSalesOrgMap.containsKey(sObjectAtm.Account.Sales_Organization__c)){
                relatedTeamMember = new List<Team_Member__c>();
                relatedTeamMember = teamMemberSalesOrgMap.get(sObjectAtm.Account.Sales_Organization__c);
                //relatedAccTeamMembers = sObjectAtm.AccountTeamMembers;
                                
                for(Team_Member__c relTeamMember : relatedTeamMember){
                    if(relTeamMember.Active__c == false){
                        
                            if(relTeamMember.Member__c == sObjectAtm.UserId && relTeamMember.Active__c == false){
                                delAccountTeamMember.add(sObjectAtm);
                            }
                        
                    }
                    else {
                        atm = new AccountTeamMember();
                        atm.AccountId = sObjectAtm.AccountId;
                        atm.AccountAccessLevel = relTeamMember.Account_Access__c;
                        atm.TeamMemberRole = relTeamMember.Team_Role__c;
                        atm.UserId = relTeamMember.Member__c;
                        atm.CaseAccessLevel = relTeamMember.Case_Access__c;
                        //Commented this line to implement Sharing Settings for Contact from Private to Controlled by Parent.
                        //atm.ContactAccessLevel = member.Contact_Access__c;
                        atm.OpportunityAccessLevel = relTeamMember.Opportunity_Access__c;
                        lstAccountTeamToInsert.add(atm);
                    }
                }
                //relatedTeamMember.clear();
                //relatedAccTeamMembers.clear();
            }
        }
        
        if(!lstAccountTeamToInsert.IsEmpty()){
            System.debug('Calling create member method');
            try{
                Database.SaveResult[] DR_Ins = Database.insert(lstAccountTeamToInsert,false);
            }catch(Exception ex){
                System.debug('Exception: '+ ex.getMessage());
            }
        }
        if(!delAccountTeamMember.IsEmpty()){
            System.debug('Calling delete member method');
            try{
                Database.DeleteResult[] DR_Dels = Database.delete(delAccountTeamMember,false);
            }catch(Exception ex){
                System.debug('Exception: '+ ex.getMessage());
            }
        }
    }
}