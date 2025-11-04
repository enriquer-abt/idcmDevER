/*
* Class Name: ApproverNotificationBatch
* Description: ApproverNotificationBatch class is a Batchable Class
* Created By: Jed Samaniego
* User Story Number/s : ARID-5247
*/
global class ApproverNotificationBatch implements Database.Batchable<sObject>, Database.Stateful{
    
    // Variable Declaration
    String query;
    Map<id,string> prcsInstMap = new Map<id,string>();
    Map<id,id> prcInsWrkItmMap = new Map<id,id>();
    Map<id,String> userMap = new Map<id,String>();
    Set<Id> approversSet = new Set<Id>();
    List<FeedItem> chatterPostList = new List<FeedItem>();
    Set<Id> objids= new Set<Id>();
    
    // Batch method start implemented  
    global Database.querylocator start(Database.BatchableContext BC) {
        query = 'SELECT Id,  TargetObjectId, Status, ProcessDefinitionId FROM ProcessInstance where status = \'Pending\' ';        
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        
        for(ProcessInstance prcInsList : (List<ProcessInstance>)scope) {
            if(string.valueof(prcInsList.TargetObjectId).StartsWith('a1I') || string.valueof(prcInsList.TargetObjectId).StartsWith('801')) {
                prcsInstMap.put(prcInsList.Id,prcInsList.TargetObjectId);
            }           
        }
        for (ProcessInstanceWorkitem prcInsWrkItmList : [SELECT Id, ActorId, ProcessInstanceId, ElapsedTimeInHours FROM ProcessInstanceWorkitem where ProcessInstanceId  in: prcsInstMap.keySet()]) {
            if(!Test.isRunningTest()){
                if(prcInsWrkItmList.ElapsedTimeInHours >= 24) {
                    approversSet.add(prcInsWrkItmList.ActorId);
                    prcInsWrkItmMap.put(prcInsWrkItmList.ProcessInstanceId,prcInsWrkItmList.ActorId);
                }
             } else {
                 approversSet.add(prcInsWrkItmList.ActorId);
                 prcInsWrkItmMap.put(prcInsWrkItmList.ProcessInstanceId,prcInsWrkItmList.ActorId);
             }           
        }
        system.debug('@@@@@ - ' + prcInsWrkItmMap);
        for (User userDetailsList : [SELECT Id, Name, Geography__c FROM User where Id in: approversSet]) {
            if(userDetailsList.Geography__c == 'EUR') {
                userMap.put(userDetailsList.Id,userDetailsList.Id);
            }           
        }
        system.debug('@@@@@ - ' + userMap);
        if (userMap.size() > 0) {
            for (String s : prcInsWrkItmMap.keySet()) {
                if(userMap.containsKey(prcInsWrkItmMap.get(s)) && (objids.size()==0 || !objids.contains(prcsInstMap.get(s)))) {
                    
                    ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                    ConnectApi.MentionSegmentInput mentionSegmentInput = new ConnectApi.MentionSegmentInput();
                    ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
                    ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();
                     
                    messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                    system.debug('@@@@@ - ' + userMap.get(prcInsWrkItmMap.get(s))); 
                    mentionSegmentInput.id = userMap.get(prcInsWrkItmMap.get(s));
                    messageBodyInput.messageSegments.add(mentionSegmentInput);
                     
                    textSegmentInput.text = +' ' + Label.Approver_Notification_Chatter;
                    messageBodyInput.messageSegments.add(textSegmentInput);
                     
                    feedItemInput.body = messageBodyInput;
                    feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                    feedItemInput.subjectId = prcsInstMap.get(s);
                    if(!Test.isRunningTest()){ 
                        ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput);
                    }
                    objids.add(prcsInstMap.get(s));
                }
            }       
        }        
    }
    
    // Batch method finish implemented   
    global void finish(Database.BatchableContext BC) {
       
        
    }
}