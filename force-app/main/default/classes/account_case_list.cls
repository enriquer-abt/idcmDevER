/***
	Author:Amit Dahiya
	Created Date: 10 June 2011
	Desc : Account case list.
	Change History:

**/
public class account_case_list{
    //VF controller to display case information on an account
	public String acct_id {get;set;}
    public Account acct {get;set;}
	private Map<String, Schema.SObjectField> accountCaseFieldsMap {get;set;}
    private String soqlQuery;
    public String searchFinalSOQL{get;set;} 
    public Integer columnsSize{get;set;}
    public String maxRecords{get;set;}
    private String initialRecords{get;set;}
    public boolean isMaxRecords{get;set;}
    //list variables
    public List<AccountCaseColumnsWrapper> fieldFilterWrapperList {get;set;}
    private List<String> columnAPINameList ;
    private Map<String,String> apiNameLabelMap; 
    public List<DataRowWrapper> accountCaseList{get;set;}
    public List<ColumnNameList> columnNameList{get;set;}
    //for sorting
    // the current sort direction. defaults to asc
	  public String sortDir {
	    get  { if (sortDir == null) {  sortDir = 'asc'; } return sortDir;  }
	    set;
	  }
	 
	  // the current field to sort by. defaults to product name
	  public String sortField {
	    get  { if (sortField == null) {sortField = 'CaseNumber'; } return sortField;  }
	    set;
	  }
	//constructor
    public account_case_list() {
        acct_id = ApexPages.currentPage().getParameters().get('aid');
        //initialize Product2 fields Map
	    accountCaseFieldsMap = Schema.SObjectType.Case.fields.getMap();
	    
        //retrieve search filters and product columns to be displayed
	    Hierarchy_Setting__c hs = Hierarchy_Setting__c.getInstance();
	    //handle search result columns   
	    handleAccountCaseColumns(hs.CS_Account_Case_Columns1__c,hs.CS_Account_Case_Columns2__c);
	    //form soql query
	    soqlQuery = 'Select '+getFieldsAPINameString(columnAPINameList) +' from Case ';
		
		searchFinalSOQL = soqlQuery +' where AccountId = '+getStringForSOQL(acct_id)+' ';
		System.debug('****EnhancedProductSearchController*****searchFinalSOQL='+searchFinalSOQL);
		//initialRecords = '10';
		//maxRecords = '500';
		isMaxRecords = false;
		runQuery(searchFinalSOQL);
    }
    //method to convert string array into comma seperated string
	private String getFieldsAPINameString(List<String> strList){
		String str = null;
		for(String s:strList){
			if(str == null){
				str = s;
			}else{
				str += ','+s;
			}
		}
		return str;
	}
	// toggles the sorting of query from asc<-->desc
  	public void toggleSort() {
	    // simply toggle the direction
	    sortDir = sortDir.equals('asc') ? 'desc' : 'asc';
	    // run the query again
	    system.debug('ER- toggleSort');
	    
	    runQuery(searchFinalSOQL);
  	}
	//method to return quoted string
	private String getStringForSOQL(String str){
		return '\''+String.escapeSingleQuotes(str)+'\'';
	}
	//method for cheking field API name integrity
	private boolean isFieldVaild(String fieldAPIName){
		boolean flag = true;
		if(!accountCaseFieldsMap.containsKey(fieldAPIName)){
			flag = false;
		}
		return flag;
	}
    //method to handle search filters specified in custom settings
	private void handleAccountCaseColumns(String set1,String set2){
		if(columnAPINameList == null){
			columnAPINameList = new List<String>();
		}
		//iterate set1
		if(set1 != null){
			List<String> fieldList = set1.split(',');
			for(String field:fieldList){
				if(field != ''  && isFieldVaild(field)){
					columnAPINameList.add(field);
				}
			}
		}
		
		//iterate set2
		if(set2 != null){
			List<String> fieldList = set2.split(',');
			for(String field:fieldList){
				if(field != ''  && isFieldVaild(field)){
					columnAPINameList.add(field);
				}
			}
		}
		
		//populate api name and field label map
		apiNameLabelMap = new Map<String,String>();
		columnNameList = new List<ColumnNameList>();
		for(String apiName:columnAPINameList){
			Schema.SObjectField accountCaseField = accountCaseFieldsMap.get(apiName);
			Schema.DescribeFieldResult fieldDescribeResult = accountCaseField.getDescribe();
			//get label
			apiNameLabelMap.put(apiName,fieldDescribeResult.getLabel());
			columnNameList.add(new ColumnNameList(fieldDescribeResult.getLabel(),apiName));
		}
		
		columnsSize = columnAPINameList.size();
	}
    //method to run query and populate list
	private void runQuery(String finalSOQLQuery){
		
		accountCaseList = new List<DataRowWrapper>();
		try{	
			for(SObject accountCase:Database.query(finalSOQLQuery + ' order by ' + sortField + ' ' + sortDir)){
				//declare new list of ProductSearchColumnsWrapper
				List<AccountCaseColumnsWrapper> accountCaseColumnWrapperList = new List<AccountCaseColumnsWrapper>();
				//fetch value for each defined column in custom setting
				Id accountCaseId = accountCase.Id;
				String nameValue ;
				for(String fieldAPIName:columnAPINameList){
					AccountCaseColumnsWrapper columnWrapper = new AccountCaseColumnsWrapper(apiNameLabelMap.get(fieldAPIName),fieldAPIName,accountCase.Id,String.valueOf(accountCase.get(fieldAPIName)),accountCaseFieldsMap);
					if(fieldAPIName.equalsIgnoreCase('CaseNumber')){
						nameValue = (String)accountCase.get(fieldAPIName);
					}
					accountCaseColumnWrapperList.add(columnWrapper);
				}
				accountCaseList.add(new DataRowWrapper(accountCaseId,nameValue,accountCaseColumnWrapperList));
				if(accountCaseList.size() == 500) {
					isMaxRecords = true;
				}else{
					isMaxRecords = false;
				}
			}
		}catch(Exception e){
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Ooops!' + e));
		}
	
	}
	//determine the count of return products.
	public Integer getpcount(){
	      Integer my_count = 0;
	      if(accountCaseList != null){
		      if(accountCaseList.size()>0){
		          my_count = accountCaseList.size();
		      }
	      }    
	      return my_count;
	  }
    //wrapper class for account case columns
	public class AccountCaseColumnsWrapper{
		public String coloumnHeaderLabel {get;set;}
		public String value {get;set;}
		public Id recordId {get;set;}
		public Boolean isNameField {get;set;}
		public String fieldAPIName {get;set;}
		public Boolean isBoolean {get;set;}
		public Boolean isDate {get;set;}
		public Task task{get;set;}
		public AccountCaseColumnsWrapper(String coloumnHeaderLabel,String fieldAPIName,Id recordId,String value,Map<String, Schema.SObjectField> accountCaseFieldsMap1){
			isBoolean = false;
			isDate = false;
			this.coloumnHeaderLabel = coloumnHeaderLabel;
			this.value = value;
			this.fieldAPIName =  fieldAPIName;
			this.recordId = recordId;
			if(fieldAPIName.equalsIgnoreCase('CaseNumber')){
				isNameField = true; 
			}else{
				isNameField = false;
			}
			
			//check for field type
			Schema.SObjectField accountCaseField = accountCaseFieldsMap1.get(fieldAPIName); 
			Schema.DescribeFieldResult fieldDescribeResult = accountCaseField.getDescribe();
			Schema.DisplayType fieldType = fieldDescribeResult.getType();
			//for checkbox field
			if(fieldType == Schema.DisplayType.BOOLEAN){
				isBoolean = true;
				task = new Task();
				task.IsRecurrence = Boolean.valueOf(this.value);
			}
			//for date fields
			if(fieldType == Schema.DisplayType.DATE || fieldType == Schema.DisplayType.DATETIME){
				isDate = true;
				task = new Task();
				if(this.value != null){
					task.ActivityDate = Date.valueOf(this.value);
				}
			}
		}	
	}

	//wrapper class for column headers
	public class ColumnNameList{
		public String coloumnHeaderLabel {get;set;}
		public String fieldAPIName {get;set;}
		public ColumnNameList(String header,String apiName){
			coloumnHeaderLabel = header;
			fieldAPIName = apiName;
		}
	}
	
	//wrapper for displaying one record in one row of table
	public class DataRowWrapper{
		public String value {get;set;}
		public Id recordId {get;set;}
		public List<AccountCaseColumnsWrapper> dataRow{get;set;}
		public DataRowWrapper(Id aCaseId,String v,List<AccountCaseColumnsWrapper> aCaseFieldList){
			recordId = aCaseId;
			value = v;
			dataRow = aCaseFieldList;
		}
	}

}