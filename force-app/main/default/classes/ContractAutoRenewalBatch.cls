/*
* Class Name: ContractAutoRenewalBatch
* Description: ContractAutoRenewalBatch class is a Batch Class
                This class fetches Contract records for auto renewal.
* Created By: Sumanta Das, Deloitte
* Modified By : Deepak Kumar Shyoran, Deloitte
* Modified By : Jed Samaniego for ARID-4783 USA Contract - Auto-extend Product and Contract Member End Dates
* Modified By: Optimized for performance and governor limit compliance
*/
global class ContractAutoRenewalBatch implements Database.Batchable<sObject> {
   private Database.BatchableContext bc;
   
   // Constants for better readability and maintainability
   private static final String YES_VALUE = 'Yes';
   private static final String TODAY_DATE = 'TODAY';
   private static final String CONTRACT_TERM_NOT_NULL = 'ContractTerm != null';
   private static final String AUTO_RENEWAL_YES = 'Auto_renewal__c = \'Yes\'';
   private static final String RENEWAL_DUE_TODAY = 'Renewal_Due_Date__c = TODAY';
   private static final String AUTO_NON_RENEWAL_FALSE = 'Auto_Non_Renewal_Notice_Received__c = False';
   private static final String RENEWAL_REMAINING_GT_ZERO = 'Renewal_Remaining__c > 0';
   private static final String DEFAULT_RENEWAL_MONTHS = '12';

   global Database.QueryLocator start(Database.BatchableContext context){
       this.bc = context;
       
       // Build query dynamically for better performance and readability
       String query = 'SELECT Id, Renewal_Term_months__c, EndDate, Auto_renewal__c, ContractTerm,Initial_Contract_Term__c, Number_Of_Time_Renewed__c '+
                'FROM Contract WHERE ' + CONTRACT_TERM_NOT_NULL + ' AND ' + AUTO_RENEWAL_YES + ' AND ' + RENEWAL_DUE_TODAY + ' AND ' + 
                AUTO_NON_RENEWAL_FALSE + ' AND ' + RENEWAL_REMAINING_GT_ZERO;
                
       return Database.getQueryLocator(query);
   }

   global void execute(Database.BatchableContext BC, List<Contract> scope){
        // Validate input scope
        if(scope == null || scope.isEmpty()) {
            return;
        }
        
        List<Contract> lstContractToRenewe = new List<Contract>();
        Database.SaveResult[] saveResult;
        
        // Get timezone and current time once
        TimeZone userTimezone = UserInfo.getTimeZone();
        DateTime currentTime = Datetime.now();
        // Correct timezone calculation
        currentTime = currentTime.addSeconds((userTimezone.getOffset(currentTime)/1000));
        
        //ARID-4783 variables
        Map<Id,Date> conOldEndDate = new Map<Id,Date>();
        Map<Id,Date> conNewEndDate = new Map<Id,Date>();
        Set<Id> contractSet = new Set<Id>();
        List<Contract_Product__c> contractProdToUpdate = new list<Contract_Product__c>();
        List<Indirect_Contract__c> contractMemberToUpdate = new list<Indirect_Contract__c>();
        List<SBQQ__Subscription__c> subscriptionsToUpdate = new list<SBQQ__Subscription__c>();
        
        // Process contracts in batches to avoid governor limits
        for(Contract con : scope){
           // Validate contract before processing
           if(con == null) continue;
           
           con.Number_Of_Time_Renewed__c = con.Number_Of_Time_Renewed__c != null ? con.Number_Of_Time_Renewed__c + 1 : 1;
           con.Last_Renewal_date__c = currentTime;
           con.Initial_Contract_Term__c = con.Initial_Contract_Term__c == null? con.ContractTerm : con.Initial_Contract_Term__c;
           con.ContractTerm += 12;
           
            //ARID-4783 USA Contract - Auto-extend Product and Contract Member End Dates
           conOldEndDate.put(con.Id, con.EndDate); 
           contractSet.add(con.Id); 
           Integer renewalMonths = con.Renewal_Term_months__c != null ? Integer.valueOf(con.Renewal_Term_months__c) : 12;
           con.EndDate = con.EndDate.addMonths(renewalMonths);
           conNewEndDate.put(con.Id, con.EndDate); 
           lstContractToRenewe.add(con);
        }
        
        // Validate that we have contracts to process
        if(lstContractToRenewe.isEmpty()) {
            return;
        }
        
        // Process Contract Products
        if(!contractSet.isEmpty()) {
            List<Contract_Product__c> contractProductList = [
                SELECT Id, Contract__c, End_Date__c 
                FROM Contract_Product__c 
                WHERE Contract__c IN : contractSet 
                AND End_Date__c != null
            ];
            
            if (!contractProductList.isEmpty()) {
                for (Contract_Product__c cp : contractProductList) {
                    if (cp.End_Date__c == conOldEndDate.get(cp.Contract__c)) {
                        cp.End_Date__c = conNewEndDate.get(cp.Contract__c);
                        contractProdToUpdate.add(cp); 
                    } 
                } 
            }
        }
        
        // Process Subscriptions
        if(!contractSet.isEmpty()) {
            List<SBQQ__Subscription__c> subscriptionList = [
                SELECT Id, SBQQ__Contract__c, SBQQ__EndDate__c, SBQQ__SubscriptionEndDate__c 
                FROM SBQQ__Subscription__c 
                WHERE SBQQ__Contract__c IN : contractSet 
                AND SBQQ__SubscriptionEndDate__c != null
            ];
            
            if (!subscriptionList.isEmpty()) {
                for (SBQQ__Subscription__c s : subscriptionList) {
                    if (s.SBQQ__SubscriptionEndDate__c == conOldEndDate.get(s.SBQQ__Contract__c)) {
                        s.SBQQ__SubscriptionEndDate__c = conNewEndDate.get(s.SBQQ__Contract__c);
                        subscriptionsToUpdate.add(s);
                    } 
                } 
            }
        }
        
        // Process Contract Members
        if(!contractSet.isEmpty()) {
            List<Indirect_Contract__c> contractMemberList = [
                SELECT Id, Contract__c, End_Date__c 
                FROM Indirect_Contract__c 
                WHERE Contract__c IN : contractSet 
                AND End_Date__c != null
            ];
             
            if (!contractMemberList.isEmpty()) {
                for (Indirect_Contract__c cm : contractMemberList) {
                    if (cm.End_Date__c == conOldEndDate.get(cm.Contract__c)) {
                        cm.End_Date__c = conNewEndDate.get(cm.Contract__c);
                        contractMemberToUpdate.add(cm);
                    } 
                } 
            }
        }
        
        // Perform DML operations with proper error handling
        try {
            if(!lstContractToRenewe.isEmpty()){
                saveResult = Database.update(lstContractToRenewe, false);
                logDmlResults(saveResult, 'Contract Update');
            }
            
            //ARID-4783 record update
            if(!contractProdToUpdate.isEmpty()){
                saveResult = Database.update(contractProdToUpdate, false);
                logDmlResults(saveResult, 'Contract Product Update');
            }
            
            if(!contractMemberToUpdate.isEmpty()){
                saveResult = Database.update(contractMemberToUpdate, false);
                logDmlResults(saveResult, 'Contract Member Update');
            }
            
            if(!subscriptionsToUpdate.isEmpty()){
                saveResult = Database.update(subscriptionsToUpdate, false);
                logDmlResults(saveResult, 'Subscription Update');
            }
        } catch (Exception e) {
            System.debug('Error in ContractAutoRenewalBatch execute: ' + e.getMessage());
            // Re-throw or handle appropriately based on requirements
            throw e;
        }
   }

   global void finish(Database.BatchableContext BC){
       try {
           AsyncApexJob a = [
               Select Id, Status, ExtendedStatus, NumberOfErrors, JobItemsProcessed,
               TotalJobItems, CreatedBy.Email
               from AsyncApexJob where Id =:BC.getJobId()
           ];
            
           if (a.NumberOfErrors > 0) {
               Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
               List<String> lstEmail = Label.ContractAutoRenewalBatch_Failure_Recipient.split(',');
               mail.setToAddresses(lstEmail);
               mail.setSubject('Contract Auto Renewal Batch ' + a.Status + ' with Failure(s)');
               mail.setPlainTextBody('The batch Apex job had '+ a.NumberOfErrors + ' failure(s).');
               Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            }
       } catch (Exception e) {
           System.debug('Error in ContractAutoRenewalBatch finish: ' + e.getMessage());
           // Log error but don't fail the job if email sending fails
       }
   }
   
   /**
    * Helper method to log DML results for debugging
    */
   private void logDmlResults(Database.SaveResult[] results, String operationName) {
       if(results != null) {
           for(Database.SaveResult result : results) {
               if(!result.isSuccess()) {
                   for(Database.Error error : result.getErrors()) {
                       System.debug(operationName + ' Error: ' + error.getMessage());
                   }
               }
           }
       }
   }
}
