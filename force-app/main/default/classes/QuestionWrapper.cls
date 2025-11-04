/*
* Class Name        : QuestionWrapper
* Description       : Wrapper class.
* Created By        : Mayur Jaiswal
* Created Date      : May 6, 2019
* History Version   : Created
*/
public class QuestionWrapper{
    @AuraEnabled 
    public SC_Scorecard_Master__c question {get;set;}
    
    @AuraEnabled 
    public String response {get;set;}
    
    /*******************************************************************************************************
    * @description : Constructor
    * @param       : SC_Scorecard_Master__c, string
    * @return      : 
    * 
    */
    public QuestionWrapper(SC_Scorecard_Master__c question, String response){
        this.question = question;
        this.response = response;
    }
}