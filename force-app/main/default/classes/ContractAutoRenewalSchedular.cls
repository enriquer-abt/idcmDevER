/*
* Class Name: ContractAutoRenewalSchedular
* Description: ContractAutoRenewalSchedular class is a Schedulable Class
                This class executes ContractAutoRenewalBatch class.
* Created By: Sumanta Das, Deloitte
*/
global class ContractAutoRenewalSchedular implements Schedulable {
    global void execute(SchedulableContext ctx) {
        ContractAutoRenewalBatch myBatchObject = new ContractAutoRenewalBatch(); 
        Id batchId = Database.executeBatch(myBatchObject, 100);
    }
}