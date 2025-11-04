global class AccountTeamAssignmentSchedular_APAC implements Schedulable{
    global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_APAC myBatchObject = new AccountTeamAssignmentBatch_APAC(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }

}