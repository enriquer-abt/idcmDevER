/*
* Class Name: AccountTeamAssignmentSchedular
* Description: AccountTeamAssignmentSchedular class is a Schedulable Class
				This class executes AccountTeamAssignmentBatch class.
* Created By: Sumanta Das, Deloitte
* User Story Number/s : ARID-259
*/
global class AccountTeamAssignmentSchedular_LAM implements Schedulable {
     global void execute(SchedulableContext ctx) {
        AccountTeamAssignmentBatch_LAM myBatchObject = new AccountTeamAssignmentBatch_LAM(); 
        Id batchId = Database.executeBatch(myBatchObject,1000);
    }

}