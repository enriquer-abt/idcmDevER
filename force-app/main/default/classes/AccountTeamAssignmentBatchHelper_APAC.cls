public class AccountTeamAssignmentBatchHelper_APAC {
        public static void UpdateAccountTeam(List<AccountTeamMember> lstAccountTeamMember, List<Team_Member__c> lstTeamMember){ 
        System.debug('Called from Batch class');
        Map<String,List<Team_Member__c>> teamMemberAccountRegionMap = new Map<String,List<Team_Member__c>>();
        Map<String,List<Team_Member__c>> teamMemberIDRegionMap = new Map<String,List<Team_Member__c>>();
        Map<String,List<Team_Member__c>> teamMemberCMRegionMap = new Map<String,List<Team_Member__c>>();
        Map<String,List<Team_Member__c>> teamMemberBillingStateMap = new Map<String,List<Team_Member__c>>();
        List<Team_Member__c> teamMembersList = new List<Team_Member__c>();
        
        for(Team_Member__c tMember: lstTeamMember){
            teamMembersList = new List<Team_Member__c>();
            if(tMember.Territory_Map__r.Africa_Regions__c!=null){
            if(teamMemberAccountRegionMap.containsKey(tMember.Territory_Map__r.Africa_Regions__c)){
                teamMembersList = teamMemberAccountRegionMap.get(tMember.Territory_Map__r.Africa_Regions__c);
            }
            teamMembersList.add(tMember);
            teamMemberAccountRegionMap.put(tMember.Territory_Map__r.Africa_Regions__c,teamMembersList);
            }if(tMember.Territory_Map__r.ID_Region__c!=null){
                if(teamMemberIDRegionMap.containsKey(tMember.Territory_Map__r.ID_Region__c)){
                teamMembersList = teamMemberIDRegionMap.get(tMember.Territory_Map__r.ID_Region__c);
            }
            teamMembersList.add(tMember);
            teamMemberIDRegionMap.put(tMember.Territory_Map__r.ID_Region__c,teamMembersList);
        } if(tMember.Territory_Map__r.CM_Region__c!=null){
            if(teamMemberCMRegionMap.containsKey(tMember.Territory_Map__r.CM_Region__c)){
                teamMembersList = teamMemberCMRegionMap.get(tMember.Territory_Map__r.CM_Region__c);
            }
            teamMembersList.add(tMember);
            teamMemberCMRegionMap.put(tMember.Territory_Map__r.CM_Region__c,teamMembersList);
        } if(tMember.Territory_Map__r.State_Province__c!=null){
            if(teamMemberBillingStateMap.containsKey(tMember.Territory_Map__r.State_Province__c)){
                teamMembersList = teamMemberBillingStateMap.get(tMember.Territory_Map__r.State_Province__c);
            }
            teamMembersList.add(tMember);
            teamMemberBillingStateMap.put(tMember.Territory_Map__r.State_Province__c,teamMembersList);
        }
        
        List<Team_Member__c> relatedTeamMember = new List<Team_Member__c>();
        List<AccountTeamMember> relatedAccTeamMembers = new List<AccountTeamMember>();
        List<AccountTeamMember> delAccountTeamMember = new List<AccountTeamMember>();
        List<AccountTeamMember> lstAccountTeamToInsert = new List<AccountTeamMember>();
        AccountTeamMember atm;
        
        for(AccountTeamMember sObjectAtm: lstAccountTeamMember){
            if(sObjectAtm.Account.Account_Region__c!=null){
            if(teamMemberAccountRegionMap.containsKey(sObjectAtm.Account.Account_Region__c)){
                relatedTeamMember = new List<Team_Member__c>();
                relatedTeamMember = teamMemberAccountRegionMap.get(sObjectAtm.Account.Account_Region__c);
                //relatedAccTeamMembers = sObjectAtm.AccountTeamMembers;
                  }
            }if(sObjectAtm.Account.ID_Region__c != null){
                if(teamMemberIDRegionMap.containsKey(sObjectAtm.Account.ID_Region__c)){
               
                relatedTeamMember = teamMemberIDRegionMap.get(sObjectAtm.Account.ID_Region__c);
                //relatedAccTeamMembers = sObjectAtm.AccountTeamMembers;
                 }
            }if(sObjectAtm.Account.CM_Region__c != null){
                if(teamMemberCMRegionMap.containsKey(sObjectAtm.Account.CM_Region__c)){
                
                relatedTeamMember = teamMemberCMRegionMap.get(sObjectAtm.Account.CM_Region__c);
                //relatedAccTeamMembers = sObjectAtm.AccountTeamMembers;
                }
            }if(sObjectAtm.Account.BillingState != null){
                if(teamMemberBillingStateMap.containsKey(sObjectAtm.Account.BillingState)){
                
                relatedTeamMember = teamMemberBillingStateMap.get(sObjectAtm.Account.BillingState);
                //relatedAccTeamMembers = sObjectAtm.AccountTeamMembers;
              }
            }                
            for(Team_Member__c relTeamMember : relatedTeamMember){
                    if(relTeamMember.Active__c == false){
                        
                        if(relTeamMember.Member__c == sObjectAtm.UserId && relTeamMember.Active__c == false){
                            System.debug('sObjectAtm: '+sObjectAtm.Id);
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

}