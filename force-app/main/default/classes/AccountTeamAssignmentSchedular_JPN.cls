global class AccountTeamAssignmentSchedular_JPN implements Schedulable {
    global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_JPN myBatchObject = new AccountTeamAssignmentBatch_JPN(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }
}