/*
* Class Name: SC_ScorecardCtrl
* Description: SC_ScorecardCtrl is used to create a new Scorecard or edit the existing Scorecard on an Opportunity.
* Created By: Shubham Shandilya (Initial Version)
              Mayur Jaiswal (Updated to fetch previous responses for the same scorecard)
              Akash Tripathi(Updated System admin access to scorecard)
* Last Modified Date: 01/29/2019
* Reviewed By : Deepak Kumar Shyoran (21/01/2019)
*/

public class SC_ScorecardCtrl {
    
    //Public variables
    public List<scorecard> scCardBusinessList {get;set;} 
    public List<scorecard> scCardOpportunityList {get;set;}
    public Integer businessCriteriatotal {get;set;}
    public Integer businessCriteriaSum {get;set;}
    public Integer opportunityCriteriatotal {get;set;}
    public Integer opportunityCriteriaSum {get;set;}
    public Integer scorecardTotal {get;set;}
    public Opportunity oppty {get;set;}
    public Boolean readonly {get;set;}
    public Boolean ifselected {get;set;}
    
    //Private variables
    private Map<String,SC_Scorecard_Master__c> questionMap;
    private List<SC_Scorecard_Master__c> opp_scList;
    private List<SC_Scorecard_Item__c> savedResponses;
    private Map<Id,scorecard> scDatatoWrapper;
    private List<SC_Scorecard__c> scorecard;
    private String Response;
    private static String profileName;
    
    //Assigning user profile
    static {
        profileName = SC_Utility.currentUserProfile();
    }   
    
    // Fetch all the questions and related scorecard for that opportunity.
    public SC_ScorecardCtrl (ApexPages.StandardController stdCtlr) {
        Integer serialBusinessCounter = 1;
        Integer serialOpportunityCounter = 1;
        questionMap = new Map<String,SC_Scorecard_Master__c>();
        this.businessCriteriatotal = 0;
        this.opportunityCriteriatotal = 0;
        this.businessCriteriaSum = 0;
        this.opportunityCriteriaSum = 0;
        this.scorecardTotal = 0;
        this.response = 'null';
        this.ifselected = true;
        this.readonly = false;
        opp_scList = new List<SC_Scorecard_Master__c>();
        scorecard=new List<SC_Scorecard__c>();
        scCardBusinessList  = new List<scorecard>();
        scCardOpportunityList  = new List<scorecard>();
        scDatatoWrapper = new Map<Id,scorecard>();
                
        Id oppId = ApexPages.currentPage().getParameters().get('id');
        
        if(!String.isEmpty(oppId)){
            // Modified query to remove validation - removed SC_Opportunity_Status__c, SC_Scorecards__c, and SC_Scorecard_Total__c fields
            oppty = [select Id, Name, Amount, CloseDate, Account.Name, Owner.Name, 
                    StageName, RecordType.Name, ExpectedRevenue, RecordType.DeveloperName 
                    from Opportunity where Id=:oppId limit 1];
        }
        
        List<SC_Scorecard_Master__c> tempOpp_scList = [Select Name,SC_Status__c,SC_Weightage__c,SC_Type__c, SC_Description__c,SC_Question__c,SC_Version__c,SC_Available_Record_Types__c from SC_Scorecard_Master__c where SC_Status__c='Active' order by SC_Order__c asc];
        
        //Fetching Question Related To Opportunity Record Type 
        for(SC_Scorecard_Master__c question : tempOpp_scList) {
            if(String.isNotBlank(question.SC_Available_Record_Types__c) && question.SC_Available_Record_Types__c.containsIgnoreCase(oppty.RecordType.DeveloperName)) {
                opp_scList.add(question);
            }
        }
        tempOpp_scList = null;
        
        if(!Opp_scList.isEmpty()){      
            for(SC_Scorecard_Master__c question : opp_scList) {
                if(question.SC_Type__c == 'Business Criteria') {
                    businessCriteriaSum = businessCriteriaSum + Integer.valueOf(question.SC_Weightage__c);
                }
                else {
                    opportunityCriteriaSum = opportunityCriteriaSum + Integer.valueOf(question.SC_Weightage__c);
                }
            }
            // fetch scorecard of related opportunity
            if(!String.isEmpty(oppId)){
                scorecard = [Select SC_Status__c, Name, Id,SC_Opportunity__c from SC_Scorecard__c where SC_Opportunity__c =: oppId AND SC_Status__c = 'Active'];
            }
            // fetch saved responses from related opportunity.
            if(!scorecard.isEmpty()) {
                if(!String.isEmpty(oppId)){
                    savedResponses = [Select Name,SC_Question__c,SC_Response__c,SC_Scorecard_Master__r.SC_Opportunity__c,SC_Scorecard_Master__c,SC_Status__c from SC_Scorecard_Item__c where SC_Scorecard_Master__c =: scorecard ];
                }
                
                if(!Opp_scList.isEmpty()){
                    for(SC_Scorecard_Master__c question : opp_scList) {
                        questionMap.put(question.SC_Question__c, question);
                    }
                }
                // Check if responses is not empty.
                if(!savedResponses.isEmpty()){
                    for(SC_Scorecard_Item__c scData : savedResponses) {
                        SC_Scorecard_Master__c question = questionMap.get(scData.SC_Question__c);
                        if(question != null && question.SC_Type__c == 'Business Criteria') {
                            Scorecard temp;
                            // Removed validation checks for stage and ownership
                            temp = new Scorecard(serialBusinessCounter, question, scData.SC_Response__c);
                            scCardBusinessList.add(temp);
                            serialBusinessCounter++;
                            scDatatoWrapper.put(scData.Id,temp);
                            if(scData.SC_Response__c == 'yes') {
                                businessCriteriatotal = businessCriteriatotal + Integer.valueOf(question.SC_Weightage__c);
                            }   
                        }
                        else {
                            Scorecard temp;
                            // Removed validation checks for stage and ownership
                            temp = new Scorecard(serialOpportunityCounter, question, scData.SC_Response__c);
                            scCardOpportunityList.add(temp);
                            serialOpportunityCounter++;
                            scDatatoWrapper.put(scData.Id,temp);
                            System.debug(opportunityCriteriatotal+'-------'+question);
                            if(question != null && scData.SC_Response__c=='yes'){
                                opportunityCriteriatotal = opportunityCriteriatotal + Integer.valueOf(question.SC_Weightage__c);
                            } 
                        }
                    }
                }
                scorecardTotal = businessCriteriatotal + opportunityCriteriatotal;
            }
            
            else {
                // Removed validation logic for opportunity stages and ownership
                response = null;
                for(SC_Scorecard_Master__c question : opp_scList) {
                    if(question.SC_Type__c == 'Business Criteria') {
                        scCardBusinessList.add(new Scorecard(serialBusinessCounter,question,Response));
                        serialBusinessCounter++;
                    }
                    else {
                        scCardOpportunityList.add(new Scorecard(serialOpportunityCounter,question,Response));
                        serialOpportunityCounter++;
                    }
                }
            }
            
            // Removed all validation checks related to opportunity stages and ownership
            // Set readOnly to false unconditionally
            readonly = false;
        }  
        else{
            SC_Utility.createErrorMessage(ApexPages.Severity.Warning,Label.No_Question_Available);
            readonly = true;
        }
    }
    // Methods for Adding options into Visualforce.
    public List <SelectOption> getItems() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('Yes', 'Yes'));
        options.add(new SelectOption('No', 'No'));
        options.add(new SelectOption('Unknown', 'Unknown/NA'));
        return options;
    }
    //This method get Responses for Business Criteria type questions
    public void BusinessResponse() {
        ifselected = false;
        businessCriteriatotal = 0;
        for(scorecard sc: scCardBusinessList) {
            if(sc.Response == 'yes') {
                businessCriteriatotal = businessCriteriatotal + Integer.valueOf(sc.Oppsc.SC_Weightage__c);
            }
        }
        scorecardTotal = businessCriteriatotal + opportunityCriteriatotal;
    }
    // This method get Responses for Opportunity Criteria type questions
     public void OpportunityResponse() {
         ifselected = false;
         OpportunityCriteriatotal = 0;
         for(scorecard sc: scCardOpportunityList) {
             if(sc.Response == 'yes') {
                 opportunityCriteriatotal = opportunityCriteriatotal + Integer.valueOf(sc.Oppsc.SC_Weightage__c);
             }
         }  
         scorecardTotal = businessCriteriatotal + opportunityCriteriatotal;
     }
    
    //This method save set of responses in SCORECARD and total weightage in SCORECARD MASTER
    public PageReference saveScorecords() {
        SC_Scorecard__c scoreCardMaster;
        PageReference pg;
        try {
            List<SC_Scorecard_Item__c> scrDataList = new List<SC_Scorecard_Item__c>();
            List<scorecard> newwrapperList = new List<scorecard>();
            newwrapperList.addAll(scCardBusinessList);
            newwrapperList.addAll(scCardOpportunityList);
            
            // Check newwrapperList is empty or not.
            if(!newwrapperList.isEmpty() && newwrapperList != null) {
                if(scorecard.isEmpty()) {
                    scoreCardMaster=new SC_Scorecard__c();
                    scoreCardMaster.SC_Created_Date__c = Date.today();
                    scoreCardMaster.SC_Expected_Close_Date__c = oppty.CloseDate;
                    scoreCardMaster.SC_Opportunity__c = oppty.Id;
                    scoreCardMaster.SC_Status__c = 'Active';
                    scoreCardMaster.SC_Total_Score__c = this.ScorecardTotal;
                    
                   // save record in scorecard master 
                    insert scoreCardMaster;
                    
                    for(scorecard scr: newwrapperList) {
                        SC_Scorecard_Item__c scrDataObj = new SC_Scorecard_Item__c();
                        scrDataObj.SC_Current_Score__c = scr.Oppsc.SC_Weightage__c;
                        scrDataObj.SC_Question__c=scr.Oppsc.SC_Question__c;
                        // Removed validation on response values - accepting any value
                        scrDataObj.SC_Response__c = scr.Response;
                        scrDataObj.SC_Scorecard_Master__c = scoreCardMaster.Id;                        
                        scrDataList.add(scrDataObj);
                    }
                    insert scrDataList;
                }
                else {
                    for(SC_Scorecard_Item__c scData : savedResponses) {
                        scorecard temp=scDatatoWrapper.get(scData.Id);
                        scData.SC_Response__c = temp.Response;
                    }
                    update savedResponses;
                    scorecard[0].SC_Total_Score__c = this.scorecardTotal;
                    update scorecard;
                }
                
                pg = new PageReference('/'+oppty.Id);
                pg.setRedirect(true);
                SC_Utility.createErrorMessage(ApexPages.Severity.CONFIRM,Label.Scorecard_Created_Edited);
            }
            
        }
        catch(Exception e) {
            SC_Utility.createErrorMessage(ApexPages.Severity.ERROR,e.getMessage());
        }
        return pg;
    }
    // cancel button functionality
    public PageReference cancel() {
        PageReference pg = new PageReference('/'+oppty.Id);
        pg.setRedirect(true);
        return pg;
    }
    
    // This Wrapper Class consists of Scorecard Question, serialNumber and Responses. 
    //This class act as a container class to bind these variables and displaying them on Visualforce. 
    public class Scorecard {
        public Integer serialNumber {get;set;}
        public SC_Scorecard_Master__c Oppsc {get;set;}
        public String Response {get;set;}
        
        public scorecard(Integer serialNumber, SC_Scorecard_Master__c Oppsc, String Response) {
            this.serialNumber = serialNumber;
            this.oppsc = oppsc;
            this.response = Response;
        }    
    }   
}