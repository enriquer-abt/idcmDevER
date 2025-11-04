/*
* Class Name: SC_CreateScorecardCtlr
* Description: SC_CreateScorecardCtlr class is linked with SC_CreateScorecard lightning component and is used 
                to redirect user from Opportunity detail page to Create/Edit Scorecard page in Lightning UI.
* Created By: Mayur Jaiswal, Deloitte
*/ 
public class SC_CreateScorecardCtlr {
    
    //getPageURL method is used to fetch URL of SC_Scorecard VisualForce page.
    @auraEnabled
    public static String getPageURL(Id oppId) {
        if(oppId != null){
            String url = System.URL.getSalesforceBaseURL().toExternalForm() +'/apex/SC_ScorecardLtng'+'?id='+String.valueOf(oppId);
            return url;
        }
        else{
            return Label.Invalid_Opportunity_Id;
        }
    }
}