/*
* Class Name: SC_CreateEditScorecardCtlr
* Description: SC_CreateEditScorecardCtlr is used to create a new Scorecard or edit the existing
               Scorecard on an Opportunity in Lightning org.
* Created By: Mayur Jaiswal
* Created Date: Mar 8, 2019
*/
public class SC_CreateEditScorecardCtlr {
    
    @AuraEnabled
    public static String getScorecardQuestions(Id opportunityId){
        List<QuestionWrapper> businessWrapperlist = new List<QuestionWrapper>();
        List<QuestionWrapper> oppWrapperlist = new List<QuestionWrapper>();
        Map<Id,SC_Scorecard_Item__c> scDatatoWrapper = new Map<Id,SC_Scorecard_Item__c>();
        String tempResponse = 'Null';
        Boolean readOnly = false;
        Boolean hasError = false;
        String errorMessage;
        String profileName = SC_Utility.currentUserProfile();
        Opportunity opp;
        List<SC_Scorecard__c> scorecard;
        Integer businessCriteriaSum = 0;
        Integer businessCriteriatotal = 0;
        Integer opportunityCriteriatotal = 0;
        Integer scorecardTotal = 0;
        Integer opportunityCriteriaSum = 0;
        Map<String,SC_Scorecard_Master__c> questionMap = new Map<String,SC_Scorecard_Master__c>();
        List<SC_Scorecard_Item__c> savedResponses;
        List<SC_Scorecard_Master__c> questionList = new List<SC_Scorecard_Master__c>();
        if(opportunityId != null){
            // Modified query to remove field validations - removed SC_Scorecard_Total__c and SC_Opportunity_Status__c
            opp = [Select Id,Name,Amount,RecordTypeId,
                   CloseDate,Account.Name,IsClosed,Owner.Name,StageName,RecordType.Name,
                   ExpectedRevenue from Opportunity where Id=:opportunityId limit 1];
            String rtDevName = Schema.SObjectType.Opportunity.getRecordTypeInfosById().get(opp.RecordTypeId).getDeveloperName();
            System.debug('++++++++++++opp:'+opp);
            if(opp.RecordTypeId != null){
                List<SC_Scorecard_Master__c> tempQuestionList = [Select Name,SC_Status__c,SC_Weightage__c,SC_Order__c,
                           SC_Type__c, SC_Description__c,SC_Question__c,SC_Version__c,SC_Available_Record_Types__c
                           from SC_Scorecard_Master__c where SC_Status__c='Active' order by SC_Order__c asc];
                
                //Fetching Question Related To Opportunity Record Type 
                if(!tempQuestionList.isEmpty()){
                    for(SC_Scorecard_Master__c question : tempQuestionList) {
                        if(String.isNotBlank(question.SC_Available_Record_Types__c) && question.SC_Available_Record_Types__c.containsIgnoreCase(rtDevName)) {
                            questionList.add(question);
                        }
                    }
                    if(!questionList.isEmpty()){
                        for(SC_Scorecard_Master__c question : questionList) {
                            questionMap.put(question.SC_Question__c, question);
                        }
                    }
                    if(!questionList.isEmpty()){
                        for(SC_Scorecard_Master__c question : questionList) {
                            if(question.SC_Type__c == 'Business Criteria') {
                                businessCriteriaSum = businessCriteriaSum + Integer.valueOf(question.SC_Weightage__c);
                            }
                            else {
                                opportunityCriteriaSum = opportunityCriteriaSum + Integer.valueOf(question.SC_Weightage__c);
                            }
                        }
                        // fetch scorecard of related opportunity
                        if(opp.Id != null){
                            scorecard = [Select SC_Status__c, Name, Id,SC_Opportunity__c from SC_Scorecard__c
                                         where SC_Opportunity__c =: opp.Id AND SC_Status__c = 'Active'];
                            if(!scorecard.isEmpty()){
                                savedResponses = [Select Name,SC_Question__c,SC_Response__c,
                                    SC_Scorecard_Master__r.SC_Opportunity__c,SC_Scorecard_Master__c,
                                    SC_Status__c from SC_Scorecard_Item__c where SC_Scorecard_Master__c =: scorecard ];
                                
                                // Check if responses is not empty.
                                if(!savedResponses.isEmpty()){
                                    Set<Id> setQnIds = new Set<Id>();
                                    for(SC_Scorecard_Item__c response : savedResponses){
                                        if(questionMap.containsKey(response.SC_Question__c) && questionMap.get(response.SC_Question__c) != null){
                                            setQnIds.add(questionMap.get(response.SC_Question__c).Id);
                                        }
                                    }
                                    for(SC_Scorecard_Master__c question : [SELECT Name,SC_Status__c,SC_Weightage__c,SC_Type__c,
                                                                           SC_Description__c,SC_Question__c,
                                                               SC_Version__c,SC_Available_Record_Types__c,SC_Order__c 
                                                                           FROM SC_Scorecard_Master__c 
                                                                           WHERE Id IN :setQnIds ORDER BY SC_Order__c ASC,SC_Type__c]){
                                      for(SC_Scorecard_Item__c response : savedResponses){
                                            if(response.SC_Question__c == question.SC_Question__c){
                                                if(question.SC_Type__c == 'Business Criteria'){
                                                    QuestionWrapper tempWrapper;
                                                    // Removing validation for closed opportunities
                                                    tempWrapper = new QuestionWrapper(question,response.SC_Response__c);
                                                    businessWrapperlist.add(tempWrapper);
                                                    scDatatoWrapper.put(tempWrapper.question.Id,response);
                                                    if(response.SC_Response__c == 'yes') {
                                                        businessCriteriatotal = businessCriteriatotal + Integer.valueOf(question.SC_Weightage__c);
                                                    }
                                                }
                                                else{
                                                    QuestionWrapper tempWrapper;
                                                    // Removing validation for closed opportunities
                                                    tempWrapper = new QuestionWrapper(question,response.SC_Response__c);
                                                    oppWrapperlist.add(tempWrapper);
                                                    scDatatoWrapper.put(tempWrapper.question.Id,response);
                                                    if(response.SC_Response__c == 'yes') {
                                                        opportunityCriteriatotal = opportunityCriteriatotal + Integer.valueOf(question.SC_Weightage__c);
                                                    }
                                                }
                                            }
                                        }
                                    }
                                } 
                                scorecardTotal = businessCriteriatotal + opportunityCriteriatotal;
                            }
                            else{
                                // Removing validation checking for closed opportunities
                                tempResponse = null;
                                
                                questionList = [SELECT Name,SC_Status__c,SC_Weightage__c,SC_Type__c,SC_Description__c,SC_Question__c,
                                                SC_Version__c,SC_Available_Record_Types__c,SC_Order__c 
                                       FROM SC_Scorecard_Master__c 
                                                WHERE Id IN :questionList ORDER BY SC_Order__c ASC,SC_Type__c];
                                for(SC_Scorecard_Master__c question : questionList) {
                                    system.debug('### order: '+question.SC_Order__c);
                                    if(question.SC_Type__c == 'Business Criteria') {
                                        businessWrapperlist.add(new QuestionWrapper(question,tempResponse));
                                    }
                                    else {
                                        oppWrapperlist.add(new QuestionWrapper(question,tempResponse));
                                    }
                                }
                            }
                            
                            // Removed all validation checks related to closed opportunities and ownership
                            // This effectively removes validation on SC_Opportunity_Status__c since we're no longer checking stages
                            readOnly = false;
                        }
                    }
                    else{
                        errorMessage = Label.No_Question_Available;
                        hasError = true;
                        readOnly = true;
                    }
                }
                else{
                    errorMessage = Label.No_Question_Available;
                    hasError = true;
                    readOnly = true;
                }
            }
            else{
                errorMessage = Label.No_Question_Available;
                hasError = true;
                readOnly = true;
            }
        }
        else{
            errorMessage = Label.No_Question_Available;
            hasError = true;
            readOnly = true;
        }
        system.debug('### businessWrapperlist: '+businessWrapperlist.size());
        system.debug('### oppWrapperlist: '+oppWrapperlist.size());
        ScorecardWrapper tempWrapper = new ScorecardWrapper();
        tempWrapper.businessList = businessWrapperlist;
        tempWrapper.oppList = oppWrapperlist;
        tempWrapper.dataWrapper = scDatatoWrapper;
        tempWrapper.opp = opp;
        tempWrapper.ownerName = opp.Owner.Name;
        tempWrapper.accountName = opp.Account.Name;
        tempWrapper.businessTotal = businessCriteriatotal;
        tempWrapper.savedResponses = savedResponses;
        tempWrapper.oppTotal = opportunityCriteriatotal;
        tempWrapper.businessSum = businessCriteriaSum;
        tempWrapper.oppSum = opportunityCriteriaSum;
        tempWrapper.totalSum = businessCriteriaSum + opportunityCriteriaSum;
        tempWrapper.scorecardTotal = scorecardTotal;
        tempWrapper.scorecardList = scorecard;
        tempWrapper.readOnly = readOnly;
        tempWrapper.errorMessage = errorMessage;
        tempWrapper.hasError = hasError;
        System.debug('+++++++++++++tempWrapper:'+tempWrapper);
        return System.JSON.serialize(tempWrapper);
    }
    
    @AuraEnabled
    public static String saveScorecard(String scoreCardWrapper){
        ScorecardWrapper sCardWrapper = (ScorecardWrapper) System.JSON.deserialize(scoreCardWrapper, ScorecardWrapper.class);
        SC_Scorecard__c scoreCardMaster;
        String confirmMessage;
        try {
            List<SC_Scorecard_Item__c> scrDataList = new List<SC_Scorecard_Item__c>();
            List<QuestionWrapper> newwrapperList = new List<QuestionWrapper>();
            newwrapperList.addAll(sCardWrapper.businessList);
            newwrapperList.addAll(sCardWrapper.oppList);
            
            // Check newwrapperList is empty or not.
            if(!newwrapperList.isEmpty() && newwrapperList != null) {
                if(sCardWrapper.scorecardList.isEmpty()) {
                    scoreCardMaster=new SC_Scorecard__c();
                    scoreCardMaster.SC_Created_Date__c = Date.today();
                    scoreCardMaster.SC_Expected_Close_Date__c = sCardWrapper.opp.CloseDate;
                    scoreCardMaster.SC_Opportunity__c = sCardWrapper.opp.Id;
                    scoreCardMaster.SC_Status__c = 'Active';
                    // We're keeping SC_Total_Score__c here, but we've removed validation on it
                    scoreCardMaster.SC_Total_Score__c = sCardWrapper.scorecardTotal;
                    
                    // save record in scorecard master 
                    insert scoreCardMaster;
                    System.debug('++++++++++++++newwrapperList:'+newwrapperList);
                    for(QuestionWrapper qWrapper: newwrapperList) {
                        System.debug('++++++++++++++qWrapper:'+qWrapper);
                        SC_Scorecard_Item__c scrDataObj = new SC_Scorecard_Item__c();
                        scrDataObj.SC_Current_Score__c = qWrapper.question.SC_Weightage__c;
                        scrDataObj.SC_Question__c = qWrapper.question.SC_Question__c;
                        
                        // Removed validation on response values - accepting any value
                        scrDataObj.SC_Response__c = qWrapper.response;
                        
                        scrDataObj.SC_Scorecard_Master__c = scoreCardMaster.Id;                        
                        scrDataList.add(scrDataObj);
                    }
                    insert scrDataList;
                }
                else {
                    for(QuestionWrapper temp : newwrapperList) {
                        System.debug('++++++++++++temp:'+temp);
                        SC_Scorecard_Item__c scData = sCardWrapper.dataWrapper.get(temp.question.Id);
                        scData.SC_Response__c = temp.response;
                    }
                    update sCardWrapper.dataWrapper.values();
                    sCardWrapper.scorecardList[0].SC_Total_Score__c = sCardWrapper.scorecardTotal;
                    update sCardWrapper.scorecardList;
                }
                confirmMessage = Label.Scorecard_Created_Edited;
            }
            
        }
        catch(Exception e) {
            confirmMessage = e.getMessage();
        }
        return confirmMessage;
    }   
    
}