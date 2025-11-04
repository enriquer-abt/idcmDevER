global class AccountTeamAssignmentSchedular_CHN implements Schedulable {
    global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_CHN myBatchObject = new AccountTeamAssignmentBatch_CHN(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }

}