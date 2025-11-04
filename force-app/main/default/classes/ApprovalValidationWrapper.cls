/*
* Class Name: ApprovalValidationWrapper 
* Description: ApprovalValidationWrapper class is helper class for ApprovalValidationController
* Created By: Deloitte
* Created Date: 01/27/2020
* Modified By : 
* Modified Date : 01/27/2020
* User Story Number/s : 1338
*/
public class ApprovalValidationWrapper {
    @AuraEnabled public String msg;
    @AuraEnabled public Boolean hasError;
    @AuraEnabled public String objName;
    @AuraEnabled public Order orderRecord;
    @AuraEnabled public Approval_Requests__c spricingRecord;
    public ApprovalValidationWrapper(){
        
    }
}