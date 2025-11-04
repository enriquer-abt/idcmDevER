/*
* Class Name: ChatterPost
* Description:This Class is invoked via Process builder when Next Wellness Check is Overdue on Account
* Created Date: 04/07/2020
* Created By: Geetha Katta
* Version # : 1: 
* User Story Number/s : ARID-4050
ARID-4150-- Chatter post to Account mentioning AccountTeamMembers when Next Wellness Check is Overdue on Account.
*/
public without sharing class OverDue_Wellnesscheck_ChatterPost {
	@InvocableMethod
    public static void chatterPostToAccountTeamMembers(List<String> accIds){
        if(accIds.size() > 0 ){
            //List to add the TeammembersRole from customlabel to be used in SOQL
           List<String> Teamrole = System.Label.OverDue_Wellnesscheck_Team_Member_Role.Split('; ');
            system.debug('Teamrole'+Teamrole);
            //List to add the accounteamembers from AccountTeamMembersToaccount Map
             List<AccountTeamMember> listAccTeams;
            //Map of AccountTeamMembersToaccount
            Map<Id,List<AccountTeamMember>> mapAccToAccTeams = new Map<Id,List<AccountTeamMember>>();
             //get the AccountTeamMembers from account 
             for(AccountTeamMember loopAccTeam : [SELECT Id,UserId,TeamMemberRole,AccountId,Account.Next_Wellness_Check_Due__c
                                             FROM AccountTeamMember 
                                             WHERE AccountId IN :accIds 
                                             AND Account.Next_Wellness_Check_Due__c != null
                                             AND Account.Next_Wellness_Check_Due__c < TODAY
                                             AND User.Isactive = True
                                             AND TeamMemberRole IN :Teamrole]){
            listAccTeams = mapAccToAccTeams.containsKey(loopAccTeam.AccountId)? mapAccToAccTeams.get(loopAccTeam.AccountId) : new List<AccountTeamMember>();
            listAccTeams.add(loopAccTeam);
             mapAccToAccTeams.put(loopAccTeam.AccountId,listAccTeams);
             }
            system.debug('listAccTeams'+listAccTeams);
        
        for(Id loopAccId : mapAccToAccTeams.keySet()){
            // Define the FeedItemInput object to pass to postFeedElement
            ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
            feedItemInput.subjectId = loopAccId;
            ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();
            textSegmentInput.text = 'This account was due for a Wellness Check on '+String.valueOf(mapAccToAccTeams.get(loopAccId)[0].Account.Next_Wellness_Check_Due__c).replaceAll(' 00:00:00','')+' and is now overdue. Please discuss with your fellow Account Team members the next action. ';
            // The MessageBodyInput object holds the text in the post
            ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
            messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
            messageBodyInput.messageSegments.add(textSegmentInput);
            
            ConnectApi.MentionSegmentInput mentionSegment;
            for(AccountTeamMember loopAccTeamMem : mapAccToAccTeams.get(loopAccId)){
                mentionSegment = new ConnectApi.MentionSegmentInput();
                mentionSegment.id = loopAccTeamMem.UserId;
                messageBodyInput.messageSegments.add(mentionSegment);
            }
            
            feedItemInput.body = messageBodyInput;
            
            // Post the feed item.
            ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(null, feedItemInput);
            }
        
    }
  }
}