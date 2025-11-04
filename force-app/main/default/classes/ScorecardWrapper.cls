public class ScorecardWrapper{
    @AuraEnabled public List<QuestionWrapper> businessList{get;set;}
    @AuraEnabled public List<QuestionWrapper> oppList{get;set;}
    @AuraEnabled public Map<Id,SC_Scorecard_Item__c> dataWrapper{get;set;}
    @AuraEnabled public Integer businessTotal{get;set;}
    @AuraEnabled public List<SC_Scorecard__c> scorecardList{get;set;}
    @AuraEnabled public Boolean readOnly{get;set;}
    @AuraEnabled public Boolean hasError{get;set;}
    @AuraEnabled public Opportunity opp{get;set;}
    @AuraEnabled public String ownerName{get;set;}
    @AuraEnabled public List<SC_Scorecard_Item__c> savedResponses{get;set;}
    @AuraEnabled public String accountName{get;set;}
    @AuraEnabled public String errorMessage{get;set;}
    @AuraEnabled public Integer oppTotal{get;set;}
    @AuraEnabled public Integer businessSum{get;set;}
    @AuraEnabled public Integer oppSum{get;set;}
    @AuraEnabled public Integer totalSum{get;set;}
    @AuraEnabled public Integer scorecardTotal{get;set;}
    public ScorecardWrapper(){
        
    }
}