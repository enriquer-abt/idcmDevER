/*
* Class Name: ApproverNotificationScheduler
* Description: ApproverNotificationScheduler class is a Schedulable Class
        This class executes ApproverNotificationBatch class.
* Created By: Jed Samaniego
* User Story Number/s : ARID-5247
*/
global class ApproverNotificationScheduler implements Schedulable {
  global void execute(SchedulableContext ctx) {
        ApproverNotificationBatch myBatchObject = new ApproverNotificationBatch(); 
        Id batchId = Database.executeBatch(myBatchObject,200);
    }
}