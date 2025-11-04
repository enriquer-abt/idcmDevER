/*
* Class Name: ContractAutoRenewalBatch
* Description: ContractAutoRenewalBatch class is a Batch Class
                This class fetch the Contract records for auto renewal.
* Created By: Sumanta Das, Deloitte
* Modified By : Deepak Kumar Shyoran, Deloitte
* Modified By : Jed Samaniego for ARID-4783 USA Contract - Auto-extend Product and Contract Member End Dates
*/
global class ContractAutoRenewalBatch implements Database.Batchable<sObject> {
   public String query;

   global Database.QueryLocator start(Database.BatchableContext context){
       query = 'SELECT Id, Renewal_Term_months__c, EndDate, Auto_renewal__c, ContractTerm,Initial_Contract_Term__c, Number_Of_Time_Renewed__c '+
                'FROM Contract Where ContractTerm != null AND Auto_renewal__c = \'Yes\' AND Renewal_Due_Date__c = TODAY AND Auto_Non_Renewal_Notice_Received__c = False AND Renewal_Remaining__c > 0 ';
      return Database.getQueryLocator(query);
   }

   global void execute(Database.BatchableContext BC, List<Contract> scope){
        List<Contract> lstContractToRenewe = new List<Contract>();
        Database.SaveResult[] saveResult;
        
        TimeZone userTimezone = UserInfo.getTimeZone();
        DateTime currentTime = Datetime.now();
        currentTime.addSeconds((userTimezone.getOffset(currentTime)/1000));
        
        //ARID-4783 variables
        Map<Id,Date> conOldEndDate = new Map<Id,Date>();
        Map<Id,Date> conNewEndDate = new Map<Id,Date>();
        Set<Id> contractSet = new Set<Id>();
        List<Contract_Product__c> contractProdToUpdate = new list<Contract_Product__c>();
        List<Indirect_Contract__c> contractMemberToUpdate = new list<Indirect_Contract__c>();
        List<SBQQ__Subscription__c> subscriptionsToUpdate = new list<SBQQ__Subscription__c>();
        
        for(Contract con : scope){
           con.Number_Of_Time_Renewed__c = con.Number_Of_Time_Renewed__c != null ? con.Number_Of_Time_Renewed__c + 1 : 1;
           con.Last_Renewal_date__c = currentTime;
           con.Initial_Contract_Term__c = con.Initial_Contract_Term__c == null? con.ContractTerm : con.Initial_Contract_Term__c;
           con.ContractTerm += 12;
           
            //ARID-4783 USA Contract - Auto-extend Product and Contract Member End Dates
           conOldEndDate.put(con.Id,con.EndDate); 
           contractSet.add(con.Id); 
           con.EndDate = con.EndDate.addMonths(con.Renewal_Term_months__c != null? integer.valueof(con.Renewal_Term_months__c) : 12);
           conNewEndDate.put(con.Id,con.EndDate); 
           lstContractToRenewe.add(con);
        }
        
        //ARID-4783 USA Contract - Auto-extend Product and Contract Member End Dates
        List<Contract_Product__c> contractProductList = new List<Contract_Product__c>([select Id, Contract__c, End_Date__c from Contract_Product__c WHERE Contract__c IN : contractSet ]);
        
        if (!contractProductList.isEmpty()) {
            for (Contract_Product__c cp : contractProductList) {
                if (cp.End_Date__c == conOldEndDate.get(cp.Contract__c)) {
                    cp.End_Date__c = conNewEndDate.get(cp.Contract__c);
                    contractProdToUpdate.add(cp); 
                } 
            } 
        }
        
        List<SBQQ__Subscription__c> subscriptionList = new List<SBQQ__Subscription__c>([select Id, SBQQ__Contract__c, SBQQ__EndDate__c, SBQQ__SubscriptionEndDate__c from SBQQ__Subscription__c WHERE SBQQ__Contract__c IN : contractSet ]);
        
        if (!subscriptionList.isEmpty()) {
            for (SBQQ__Subscription__c s : subscriptionList) {
                if (s.SBQQ__SubscriptionEndDate__c == conOldEndDate.get(s.SBQQ__Contract__c)) {
                    s.SBQQ__SubscriptionEndDate__c = conNewEndDate.get(s.SBQQ__Contract__c);
                    subscriptionsToUpdate.add(s);
                } 
            } 
        }
        
        List<Indirect_Contract__c> contractMemberList = new List<Indirect_Contract__c>([select Id, Contract__c, End_Date__c from Indirect_Contract__c WHERE Contract__c IN : contractSet ]);
         
        if (!contractMemberList.isEmpty()) {
            for (Indirect_Contract__c cm : contractMemberList) {
                if (cm.End_Date__c == conOldEndDate.get(cm.Contract__c)) {
                    cm.End_Date__c = conNewEndDate.get(cm.Contract__c);
                    contractMemberToUpdate.add(cm);
                } 
            } 
        }
        
        if(!lstContractToRenewe.isEmpty()){
           saveResult = Database.update(lstContractToRenewe, false);
        }
        
        //ARID-4783 record update
        if(!contractProdToUpdate.isEmpty()){
           saveResult = Database.update(contractProdToUpdate, false);
        }
        
        if(!contractMemberToUpdate.isEmpty()){
           saveResult = Database.update(contractMemberToUpdate, false);
        }
        
        if(!subscriptionsToUpdate.isEmpty()){
           saveResult = Database.update(subscriptionsToUpdate, false);
        }
        
   }

   global void finish(Database.BatchableContext BC){
       AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,
       TotalJobItems, CreatedBy.Email
       from AsyncApexJob where Id =:BC.getJobId()];
        
       if (a.NumberOfErrors > 0) {
           Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
           List<String> lstEmail = Label.ContractAutoRenewalBatch_Failure_Recipient.split(',');
           mail.setToAddresses(lstEmail);
           mail.setSubject('Contract Auto Renewal Batch ' + a.Status + ' with Failure(s)');
           mail.setPlainTextBody('The batch Apex job had '+ a.NumberOfErrors + ' failure(s).');
           Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
   }
}