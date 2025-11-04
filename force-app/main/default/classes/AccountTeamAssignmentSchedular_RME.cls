global class AccountTeamAssignmentSchedular_RME implements Schedulable{
        global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_RME myBatchObject = new AccountTeamAssignmentBatch_RME(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }

}