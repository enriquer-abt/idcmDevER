global class AccountTeamAssignmentSchedular_AFR implements Schedulable {
    global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_AFR myBatchObject = new AccountTeamAssignmentBatch_AFR(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }
}