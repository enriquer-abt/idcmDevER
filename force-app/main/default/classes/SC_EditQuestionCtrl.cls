/*
* Class Name: SC_EditQuestionCtrl
* Description: This controller is accessible to admin only to create a new Question or edit the existing questions.
* Created By: Mayur Jaiswal
* Last Modified Date: 01/15/2019
*/

public class SC_EditQuestionCtrl {
    
    //Public Variables
    public SC_Scorecard_Master__c question {get;set;}
    public Integer businessWeightage {get;set;}
    public Integer oppWeightage {get;set;}
    public boolean addNewQuestion {get;set;}
    public String questionName {get;set;}
    public SC_Scorecard_Master__c newQuestion {get;set;}
    public List<SC_Scorecard_Master__c> newQuestionList {get;set;}
    public List<SC_Scorecard_Master__c> questions {get;set;}
    public List<QuestionWrapper> businessList {get;set;}
    public List<QuestionWrapper> oppList {get;set;}
    public Integer totalWeightage {get;set;}
    
    //Private Variables
    private Id questionId;
    private Integer version;
    private Map<Id,SC_Scorecard_Master__c> tempQuestions;
    
    // The constructor is used to fetch current questionId and make a call to searchQuestions method.
    public SC_EditQuestionCtrl(ApexPages.StandardController stdCtlr){
        question = new SC_Scorecard_Master__c();
        newQuestion = new SC_Scorecard_Master__c();
        questions = new List<SC_Scorecard_Master__c>();
        newQuestionList = new List<SC_Scorecard_Master__c>();
        tempQuestions = new Map<Id,SC_Scorecard_Master__c>();
        totalWeightage = 0;
        businessWeightage = 0;
        oppWeightage = 0;
        addNewQuestion = false;
        version = 0;
        businessList = new List<QuestionWrapper>();
        oppList = new List<QuestionWrapper>();
        questionId = ApexPages.currentPage().getParameters().get('id');
        this.searchQuestions();
    }
   
    //This method fetches all the 20 questions and divide them based on their type, i.e. Business Criteria and Opportunity Criteria.
    public void searchQuestions(){
        version = 0;
        totalWeightage = 0;
        businessWeightage = 0;
        oppWeightage = 0;
        newQuestion = new SC_Scorecard_Master__c();
        addNewQuestion = false;
        businessList = new List<QuestionWrapper>();
        oppList = new List<QuestionWrapper>();
        
        questions = [Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,SC_Type__c, 
                   SC_Description__c,SC_Question__c,SC_Order__c,SC_Available_Record_Types__c
                   from SC_Scorecard_Master__c where SC_Status__c='Active' order by SC_Order__c asc];
        
        if(!questions.isEmpty()){
            Integer businessCount = 1;
            Integer oppCount = 1;
            
            for(SC_Scorecard_Master__c question : questions){
                if(question.SC_Type__c == 'Business Criteria'){
                    if(question.SC_Status__c == 'Active'){
                        businessWeightage+=Integer.valueOf(question.SC_Weightage__c);
                        totalWeightage+=Integer.valueOf(question.SC_Weightage__c);
                    }
                    QuestionWrapper qWrapper = new QuestionWrapper();
                    qWrapper.serial = businessCount;
                    qWrapper.question = question;
                    businessList.add(qWrapper);
                    businessCount += 1;
                }
                else{
                    if(question.SC_Status__c == 'Active'){
                        totalWeightage += Integer.valueOf(question.SC_Weightage__c);
                    }
                    QuestionWrapper qWrapper = new QuestionWrapper();
                    qWrapper.serial = oppCount;
                    qWrapper.question = question;
                    oppList.add(qWrapper);
                    oppCount += 1;
                }
                if(Integer.valueOf(question.SC_Version__c) > version){
                    version = Integer.valueOf(question.SC_Version__c);
                }
            }
            oppWeightage = totalWeightage-businessWeightage;
        }
        else{
            SC_Utility.createErrorMessage(ApexPages.Severity.Warning,Label.No_questions_found);
        }
    }
    
    //This method is used to dynamically update weightage of Business Criteria question.
    public void updateWeightageBusiness(){
        Integer tempTotal = 0;
        Integer tempBusiness = 0;
        for(QuestionWrapper qWrapper : businessList){
            if(qWrapper.question.SC_Status__c == 'Active'){
                tempBusiness += Integer.valueOf(qWrapper.question.SC_Weightage__c);
                tempTotal += Integer.valueOf(qWrapper.question.SC_Weightage__c);
            }
        }
        businessWeightage = tempBusiness;
        totalWeightage = tempTotal+oppWeightage;
    }
    
    //This method is used to dynamically update weightage of Opportunity Criteria question.
    public void updateWeightageOpp(){
        Integer tempTotal = 0;
        Integer tempOpp = 0;
        for(QuestionWrapper qWrapper : oppList){
            if(qWrapper.question.SC_Status__c == 'Active'){
                tempOpp += Integer.valueOf(qWrapper.question.SC_Weightage__c);
                tempTotal += Integer.valueOf(qWrapper.question.SC_Weightage__c);
            }
        }
        oppWeightage = tempOpp;
        totalWeightage = tempTotal+businessWeightage;
    }
    
    //This method is used to validate changes in question and updating the question with updating their versions.
    public void updateQuestions(){
        Boolean escapeUpdate=false;
        Boolean updated = false;
        List<SC_Scorecard_Master__c> updateQuestions = new List<SC_Scorecard_Master__c>();
        
        tempQuestions = new Map<Id,SC_Scorecard_Master__c>([Select Name,SC_Status__c,SC_Weightage__c,SC_Version__c,
                                                          SC_Type__c, SC_Description__c,SC_Question__c,
                                                          SC_Order__c,SC_Available_Record_Types__c
                                                          from SC_Scorecard_Master__c where SC_Status__c='Active'
                                                          order by SC_Order__c asc]);
        for(QuestionWrapper qWrapper : businessList){
            updateQuestions.add(qWrapper.question);
            SC_Scorecard_Master__c question = tempQuestions.get(qWrapper.question.Id);
            if(question.SC_Available_Record_Types__c != qWrapper.question.SC_Available_Record_Types__c){
                updated=true;
            }
            else if(question.SC_Weightage__c != qWrapper.question.SC_Weightage__c){
                updated=true;
            }
        }
        
        for(QuestionWrapper qWrapper : oppList){
            updateQuestions.add(qWrapper.question);
            SC_Scorecard_Master__c question = tempQuestions.get(qWrapper.question.Id);
            if(question.SC_Available_Record_Types__c != qWrapper.question.SC_Available_Record_Types__c){
                updated=true;
            }
            else if(question.SC_Weightage__c != qWrapper.question.SC_Weightage__c){
                updated = true;
            }
        }
        if(updated == true){
            Map<String,Schema.RecordTypeInfo> rtNames=Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();
            Set<String> recordTypeList=rtNames.keySet();
            Set<String> rtList=new Set<String>();
            for(String rtName : recordTypeList){
                String recrodType=rtName.toLowerCase();
                rtList.add(recrodType);
            }
            for(SC_Scorecard_Master__c question : updateQuestions){
                question.SC_Version__c = version+1;
                Boolean match = true;
                if(question.SC_Available_Record_Types__c != null){
                    String inputRT = question.SC_Available_Record_Types__c;
                    List<String> inputRTList=inputRT.split(';');
                    for(String inputRTName : inputRTList){
                        String rtInput=inputRTName.toLowerCase();
                        if(!rtList.contains(rtInput)){
                            match=false;
                        }
                    }
                    if(match == false){
                        question.addError(Label.Invalid_Record_Type);
                        escapeUpdate=true;
                    }
                }
            }
            if(escapeUpdate == false){
                try{
                    update updateQuestions;
                    SC_Utility.createErrorMessage(ApexPages.Severity.Confirm,Label.Questions_Updated);
                    this.searchQuestions();
                }
                catch(Exception e){
                    SC_Utility.createErrorMessage(ApexPages.Severity.Warning,e.getMessage());
                }
            }
        }
        else{
            SC_Utility.createErrorMessage(ApexPages.Severity.Warning,Label.Change_at_least_one_question);
        }
    }
    
    /* This method enable the admin to add a new question in SCORECARD MASTER
    public void addQuestion(){
        
        if(question.SC_BU_Designation__c != null && question.SC_Business_Unit__c != null){
            addNewQuestion = true;
            newQuestion=new SC_Scorecard_Master__c();
            newQuestion.SC_BU_Designation__c = question.SC_BU_Designation__c;
            newQuestion.SC_Business_Unit__c = question.SC_Business_Unit__c;
        }
        else if(question.SC_Business_Unit__c == null){
            question.SC_Business_Unit__c.addError(Label.Select_Valid_BU);
        }
        else{
            question.SC_BU_Designation__c.addError(Label.Select_Valid_Designation);
        }
    } */
    
    /* This helper method is used to remove the newly added question from the temporary list.
    public void removeQuestion(){
        Integer index;
        for(SC_Scorecard_Master__c question : newQuestionList){
            if(question.SC_Question__c == questionName){
                index=newQuestionList.indexOf(question);
            }
        }
        newQuestionList.remove(index);
    } */
    
    /* This helper method is used to add the newly added question in a temporary list.
    public void saveAndNew(){
        if(newQuestion.SC_Question__c == null){
            newQuestion.SC_Question__c.addError(Label.Enter_Question_Name);
        }
        else if(newQuestion.SC_Description__c == null){
            newQuestion.SC_Description__c.addError(Label.Enter_Question_Description);
        }
        else if(newQuestion.SC_Status__c == null){
            newQuestion.SC_Status__c.addError(Label.Enter_Question_Status);
        }
        else if(newQuestion.SC_Type__c == null){
            newQuestion.SC_Type__c.addError(Label.Enter_Question_Type);
        }
        else if(newQuestion.SC_Weightage__c == null){
            newQuestion.SC_Weightage__c.addError(Label.Enter_Question_Weightage);
        }
        else if(newQuestion.SC_Order__c == null){
            newQuestion.SC_Weightage__c.addError(Label.Enter_Question_Order);
        }
        else{
            if(question.SC_BU_Designation__c != null && question.SC_Business_Unit__c != null){
                newQuestionList.add(newQuestion);
                newQuestion=new SC_Scorecard_Master__c();
                newQuestion.SC_BU_Designation__c = question.SC_BU_Designation__c;
                newQuestion.SC_Business_Unit__c = question.SC_Business_Unit__c;
            }
            else if(question.SC_Business_Unit__c == null){
                question.SC_Business_Unit__c.addError(Label.Select_Valid_BU);
            }
            else{
                question.SC_BU_Designation__c.addError(Label.Select_Valid_Designation);
            }
        }
    } */
    
    /*This method validate the newly added questions and permanently saving them in SCORECARD MASTER database.
    public void saveQuestion(){
        try{
            if(newQuestion.SC_Question__c == null){
                newQuestion.SC_Question__c.addError(Label.Enter_Question_Name);
            }
            else if(newQuestion.SC_Description__c == null){
                newQuestion.SC_Description__c.addError(Label.Enter_Question_Description);
            }
            else if(newQuestion.SC_Status__c == null){
                newQuestion.SC_Status__c.addError(Label.Enter_Question_Status);
            }
            else if(newQuestion.SC_Type__c == null){
                newQuestion.SC_Type__c.addError(Label.Enter_Question_Type);
            }
            else if(newQuestion.SC_Weightage__c == null){
                newQuestion.SC_Weightage__c.addError(Label.Enter_Question_Weightage);
            }
            else if(newQuestion.SC_Order__c == null){
                newQuestion.SC_Weightage__c.addError(Label.Enter_Question_Order);
            }
            else{
                version += 1;
                newQuestionList.add(newQuestion);
                for(SC_Scorecard_Master__c question : newQuestionList){
                    question.SC_Version__c = version;
                }
                for(QuestionWrapper questionWrapper : businessList){
                    questionWrapper.question.SC_Version__c = version;
                    newQuestionList.add(questionWrapper.question);
                }
                for(QuestionWrapper questionWrapper : oppList){
                    questionWrapper.question.SC_Version__c = version;
                    newQuestionList.add(questionWrapper.question);
                }
                upsert newQuestionList;
                SC_Utility.createErrorMessage(ApexPages.Severity.Confirm,Label.Question_inserted);
                
                this.searchQuestions();
            }
        }
        catch(Exception e){
            SC_Utility.createErrorMessage(ApexPages.Severity.Warning,e.getMessage());
            
        }
    } */
    
    //This method is to revert the control back to question detail page.
    public PageReference cancel() {
        PageReference pg = new PageReference('/'+questionId);
        pg.setRedirect(true);
        return pg;
    }
    
    //The Wrapper Class Definition consisting serial and questions. 
    //This class act as a container class to bind these variables and displaying them on Visualforce.
    public class QuestionWrapper{
        public Integer serial{get;set;}
        public SC_Scorecard_Master__c question{get;set;}
        public QuestionWrapper(){
            
        }
    }
    
}