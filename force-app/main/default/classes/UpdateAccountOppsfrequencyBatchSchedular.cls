/*
* Class Name: UpdateAccountOppsfrequencyBatchSchedular
* Description: UpdateAccountOppsfrequencyBatchSchedular class is a Schedulable Class
                This class executes UpdateAccountFrequencyBatch class.
* Created By: Geetha Katta
* User Story Number/s : ARID-6692
*/
global class UpdateAccountOppsfrequencyBatchSchedular implements Schedulable {
   global void execute(SchedulableContext ctx) {
        UpdateAccountFrequencyBatch myBatchObject = new UpdateAccountFrequencyBatch(); 
        Id batchId = Database.executeBatch(myBatchObject,200);
    }
}