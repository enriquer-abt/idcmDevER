/*
* Class Name: SC_OpenOpportunityValidationCtlr
* Description: SC_OpenOpportunityValidationCtlr class is
               used to check whether current scorecard has any open opportunity.
* Created By: Mayur Jaiswal, Deloitte
*/

public class SC_OpenOpportunityValidationCtlr {
    
    public SC_Scorecard__c scorecard {get;set;}
    
    //This method is used to fetch current scorecard.
    public SC_OpenOpportunityValidationCtlr(ApexPages.StandardController stdCtlr){
        Id scorecardId = ApexPages.currentPage().getParameters().get('Id');
        scorecard = [Select Id,Name,SC_Opportunity__c from SC_Scorecard__c where Id =:scorecardId and SC_Status__c ='Active' limit 1];
        this.validateOpportunity();
    }
    
    //validateOpportunity method used to notify the user whether current scorecard has any open opportunity.
    public void validateOpportunity() {
        Opportunity opp = [Select Id,Name,StageName,OwnerId,Owner.FirstName,Owner.Email from Opportunity where Id =:scorecard.SC_Opportunity__c];
        
        if(opp.StageName == 'Implement' || opp.StageName == 'Close Lost' || opp.StageName == 'Close'){
            SC_Utility.createErrorMessage(ApexPages.Severity.Confirm,Label.No_open_opportunities);
        }
        else{
            SC_Utility.createErrorMessage(ApexPages.Severity.WARNING,Label.Open_opportunities_available);
        }
    } 
}