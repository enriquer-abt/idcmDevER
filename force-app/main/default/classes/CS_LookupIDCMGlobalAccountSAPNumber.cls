/*
* Class Name:CS_LookupIDCMGlobalAccountSAPNumber
* Description: CS_LookupIDCMGlobalAccountSAPNumber is a controller class for LookupIDCMGlobalAccountSAPNumber
* Created By: Geetha Katta
* Created Date: 7/15/2020
* Modified By : 
* Modified Date 
* User Story Number/s : ARID-4444
*/public class CS_LookupIDCMGlobalAccountSAPNumber {
    public string searchAccountName{get;set;}
    public List<Account> acc{get;set;}
    public Boolean showNoAccsMsg{get;set;}
    //public Boolean validationError{get;set;}
    public String strValidationMsg{get;set;}
    
    //defining constructor
    public CS_LookupIDCMGlobalAccountSAPNumber(){
        acc = new List<Account>();
        showNoAccsMsg = false;
        strValidationMsg = '';
    }
   //Get method for field set
    public List<Schema.FieldSetMember> getAccFields(){
        return SObjectType.Account.FieldSets.Accounts_Search_SAP_Number.getFields();
    }
    // SOSL Query to Get accounts in using field set
    public List<Account> getAccount(){
        List<List<SObject>> listResultSOSL = new List<List<SObject>>();
        system.debug('### searchAccountName: '+searchAccountName);
        strValidationMsg = '';
        strValidationMsg = String.isBlank(searchAccountName)? 'Please enter Search criteria' : 
        					searchAccountName.length()<5? 'Search text must be at least 5 characters long' : '';
        if(String.isBlank(strValidationMsg)){
        	String strDynQuerySOSL = 'FIND \''+searchAccountName+'*\' IN ALL FIELDS RETURNING Account(';
            for(Schema.FieldSetMember loopField : this.getAccFields()){
                strDynQuerySOSL += loopField.getFieldPath() + ',';
            }
            strDynQuerySOSL = strDynQuerySOSL.removeEnd(',');
            strDynQuerySOSL += ' WHERE SAP_Number__c != null AND Geography__c IN (\'AUS\',\'EUR\'))';
            system.debug('### strDynQuerySOSL: '+strDynQuerySOSL);
            listResultSOSL = Search.query(strDynQuerySOSL);
            system.debug('### listResultSOSL.size: '+listResultSOSL.size());   
        }
        return listResultSOSL.isEmpty()? new List<Account>() : listResultSOSL[0];
	}
    public void currentAccount(){
       acc = new List<Account>();
       strValidationMsg = '';
       acc = getAccount();
       showNoAccsMsg = String.isNotBlank(strValidationMsg)? false : acc.isEmpty();
    }
    //page reference method for reset action
    public PageReference reset() {
        showNoAccsMsg = false;
        strValidationMsg = '';
        PageReference pg = new PageReference(System.currentPageReference().getURL());
        pg.setRedirect(true);
        return pg;
    }

}