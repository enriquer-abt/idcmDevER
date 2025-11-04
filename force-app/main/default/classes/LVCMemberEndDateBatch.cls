public with sharing class LVCMemberEndDateBatch implements Database.Batchable<SObject> {

    private Id   lvcId;
    private Date newEndDate;

    // Constructor receives the LVC Id and the new End Date we want to apply.
    public LVCMemberEndDateBatch(Id lvcId, Date newEndDate) {
        this.lvcId     = lvcId;
        this.newEndDate = newEndDate;
    }

    // Return a QueryLocator over the child records where EDI_Member_Status__c is 'A' or 'C'.
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, EDI_Member_Status__c, Member_End_Date__c
            FROM LVC_Member_Site__c
            WHERE Alere_LVC_Number__c = :lvcId
              AND EDI_Member_Status__c IN ('A','C')
        ]);
    }

    // Update the Member_End_Date__c on each record in this chunk (scope).
    public void execute(Database.BatchableContext bc, List<LVC_Member_Site__c> scope) {
        for (LVC_Member_Site__c member : scope) {
            member.Member_End_Date__c = newEndDate;
        }
        update scope;
    }

    // Optional finish logic
    public void finish(Database.BatchableContext bc) {
        
    }
}