global class MarkExeedsSLACheckedafter24hoursBatch implements 
    Database.Batchable<sObject>, Database.Stateful {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Datetime hourBack = Datetime.now().addHours(-48);
        List<ID> recordTypeIDList = new List<ID>();
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Delivery').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Invoice_Query').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Masterdata_request_change_to_customer_account').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Masterdata_request_new_customer_set_up').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Masterdata_request_pricing_set_up_change').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Non_Complaint').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Order_Query').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Other').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Pricing_Query').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Return').getRecordTypeId();
        recordTypeIDList.add(recordTypeId);
        String query = 'SELECT ID, OwnerId, CreatedDate, Status, Exceeds_SLA__c, (Select CaseId, CreatedDate, Field, OldValue, NewValue From Histories ORDER BY CreatedDate desc) FROM Case Where RecordTypeId In: recordTypeIDList AND LastModifiedDate >:hourBack';
        system.debug('!!!!!!!!!'+query);
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<Case> scope){
        // process each batch of records
        system.debug('@@@@@@@@@@@@@@'+scope);
        List<Case> updatedCheckedCases = new List<Case>();
        Set<Case> casesTobeChecked = new Set<Case>();
        Set<Case> casesTobeUnchecked = new Set<Case>();
        List<Case> updatedUnCheckedCases = new List<Case>();
        for (Case caseObj : scope) {
            DateTime now;
            Datetime cre;
            List<CaseHistory> caseHistoryList = caseObj.Histories;
            List<CaseHistory> tempList = new List<CaseHistory>();
            system.debug('inside for Case record:'+caseObj);
            if(caseObj.Status == 'Closed' && caseObj.Exceeds_SLA__c == true){
                system.debug('inside for');
                caseObj.Exceeds_SLA__c = false;
                casesTobeUnchecked.add(caseObj);
            }
            else{
                for(CaseHistory chObj : caseHistoryList){
                    system.debug('inside second for');
                    if(chObj.field == 'Owner'){
                        system.debug('inside if');
                        tempList.add(chObj);
                    }                    
                }
                if(!tempList.isEmpty()){  
                    for(CaseHistory caseHistoryObj : tempList){
                        system.debug('inside second if:'+caseObj);
                        DateTime nowHistory = Datetime.now();
                        Datetime creHistory = caseHistoryObj.CreatedDate;
                        if(((nowHistory.getTime()-creHistory.getTime())-(1000*60*60*24)) > 24 && caseObj.Status != 'Closed'){
                            caseObj.Exceeds_SLA__c = true;   
                            casesTobeChecked.add(caseObj);
                            break;
                        }                
                    }
                }
                else{
                    now = Datetime.now();
                    system.debug('inside third if:'+caseObj);
                    cre = caseObj.CreatedDate;
                    if(((now.getTime()-cre.getTime())-(1000*60*60*24)) > 24 && caseObj.Status != 'Closed'){
                        system.debug('inside forth if');
                        caseObj.Exceeds_SLA__c = true;
                        casesTobeChecked.add(caseObj);
                    }
                }
        }
        
        }
        system.debug('@@@@@@@@@@@@@@'+casesTobeChecked);
        system.debug('!!!!!!!!!!!!!!'+casesTobeUnchecked);
        updatedCheckedCases.addAll(casesTobeChecked);
        updatedUnCheckedCases.addAll(casesTobeUnchecked); 
        Update updatedCheckedCases;
        Update updatedUnCheckedCases;
    }    
    global void finish(Database.BatchableContext bc){
       
    }    
}