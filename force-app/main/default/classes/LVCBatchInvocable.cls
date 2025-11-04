public with sharing class LVCBatchInvocable {
    
    @InvocableMethod(label='Run LVC End Date Batch' description='Runs a batch to update large LVC member sets')
    public static void runBatch(List<Request> requests) {
        for (Request req : requests) {
            Database.executeBatch(
                new LVCMemberEndDateBatch(req.lvcId, req.newEndDate),
                200
            );
        }
    }

    public class Request {
        @InvocableVariable(required=true description='Id of LVC')
        public Id lvcId;

        @InvocableVariable(required=true description='New End Date')
        public Date newEndDate;
    }
}