global class ContractCreateRenewalQuoteBatch implements Database.Batchable <sObject> , Database.Stateful {
    global database.QueryLocator start(Database.Batchablecontext bc) {
        return database.getQueryLocator(
            'SELECT Id, SBQQ__Renewalforecast__c, SBQQ__Renewalquoted__c ' +
            'FROM Contract ' +
            'WHERE EndDate <= NEXT_N_DAYS:180 ' +
            'AND SBQQ__Renewalforecast__c = FALSE ' +
            'AND SBQQ__Renewalquoted__c = FALSE ' +
            'AND Renewal_Remaining__c = 0 ' +
            'AND Status = \'Activated\' '+
            'AND RecordType.DeveloperName = \'US_Contract\''
        );
    }

    global void execute(Database.Batchablecontext bc, List <Contract> scope) {
        List <contract> ContractsToUpdate = new List <Contract> ();
        List <SBQQ__Subscription__c> subscriptionsToUpdate = new List <SBQQ__Subscription__c> ();
        Map <String, PricebookEntry > productPriceMap = new Map <string, PricebookEntry> ();
        set <id> prodids = new set <id> ();
        system.debug(scope);
        for (Contract conRec: scope) {
            system.debug('SBQQ__RenewalQuoted__c' + conRec.SBQQ__RenewalQuoted__c);
            conRec.SBQQ__RenewalQuoted__c = TRUE;
            conRec.Updated_by_Renewal_Batch__c = TRUE;
            contractsToUpdate.add(conRec);
            system.debug('SBQQ__RenewalQuoted__c' + conRec.SBQQ__RenewalQuoted__c);
        }
        if (!contractsToUpdate.isEmpty()) {
            database.update(contractsToUpdate, false);
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        AsyncApexJob a = [Select Id, Status, ExtendedStatus, NumberOfErrors, JobItemsProcessed,
            TotalJobItems, CreatedBy.Email
            from AsyncApexJob where Id =: BC.getJobId()
        ];
    }
}