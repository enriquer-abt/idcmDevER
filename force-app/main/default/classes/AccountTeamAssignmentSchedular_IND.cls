global class AccountTeamAssignmentSchedular_IND implements Schedulable{
     global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_IND myBatchObject = new AccountTeamAssignmentBatch_IND(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }
}