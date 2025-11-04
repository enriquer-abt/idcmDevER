public class AccountTeamAssignmentBatchHelper_CHN {
  public static void UpdateAccountTeam(List<AccountTeamMember> lstAccountTeamMember, List<Team_Member__c> lstTeamMember){ 
        system.debug('Called from Batch class');
        system.debug('lstAccountTeamMember'+lstAccountTeamMember);
        Map<String,List<Team_Member__c>> teamMemberStateCodeMap = new Map<String,List<Team_Member__c>>();
        Map<String,List<Team_Member__c>> teamMemberProvinceCodeMap = new Map<String,List<Team_Member__c>>();
        List<Team_Member__c> teamMembersList = new List<Team_Member__c>();
      List<Team_Member__c> teamMembersstatecodeList = new List<Team_Member__c>();
        for(Team_Member__c tMember: lstTeamMember){
             if(teamMemberStateCodeMap.containsKey(tMember.Territory_Map__r.State_Province__c)){
                teamMembersstatecodeList = teamMemberStateCodeMap.get(tMember.Territory_Map__r.State_Province__c);
             }
             teamMembersstatecodeList.add(tMember);
             teamMemberStateCodeMap.put(tMember.Territory_Map__r.State_Province__c,teamMembersstatecodeList);
            system.debug('teamMemberStateCodeMap'+teamMemberStateCodeMap);
           if(teamMemberProvinceCodeMap.containsKey(tMember.Territory_Map__r.CHN_Province__c)){
                teamMembersList = teamMemberProvinceCodeMap.get(tMember.Territory_Map__r.CHN_Province__c);
           }teamMembersList.add(tMember);
           
            system.debug('teamMembersList'+teamMembersList.size());
            teamMemberProvinceCodeMap.put(tMember.Territory_Map__r.CHN_Province__c,teamMembersList); 
           
            system.debug('teamMemberStateCodeMap'+teamMemberProvinceCodeMap);
        }
        List<Team_Member__c> relatedTeamMember = new List<Team_Member__c>();
        List<AccountTeamMember> relatedAccTeamMembers = new List<AccountTeamMember>();
        List<AccountTeamMember> delAccountTeamMember = new List<AccountTeamMember>();
        List<AccountTeamMember> lstAccountTeamToInsert = new List<AccountTeamMember>();
        AccountTeamMember atm;
        
        for(AccountTeamMember sObjectAtm: lstAccountTeamMember){
            if(teamMemberStateCodeMap.containsKey(sObjectAtm.Account.BillingState)){
               relatedTeamMember = teamMemberStatecodeMap.get(sObjectAtm.Account.BillingState);
            }else if(teamMemberProvinceCodeMap.containsKey(sObjectAtm.Account.BillingState)){
             relatedTeamMember = teamMemberProvincecodeMap.get(sObjectAtm.Account.BillingState);
            }
                
            for(Team_Member__c relTeamMember : relatedTeamMember){
                    if(relTeamMember.Active__c == false){
                        
                        if(relTeamMember.Member__c == sObjectAtm.UserId && relTeamMember.Active__c == false){
                            System.debug('sObjectAtm: '+sObjectAtm);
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