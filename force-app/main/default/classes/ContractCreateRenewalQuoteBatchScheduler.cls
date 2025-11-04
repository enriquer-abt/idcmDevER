global class ContractCreateRenewalQuoteBatchScheduler implements Schedulable {
    global void execute(SchedulableContext ctx) {
        database.executebatch(new ContractCreateRenewalQuoteBatch(), 1); 
        Id batchId = Database.executeBatch(new ContractCreateRenewalQuoteBatch());
    }
}