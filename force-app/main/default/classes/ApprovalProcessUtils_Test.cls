@isTest
public class ApprovalProcessUtils_Test {
    public static testMethod void testUnlock(){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        Account acc = TestDataFactory.createAccount();
        
        Approval.Lock(acc.Id);
        
        ApprovalProcessUtils.hasUnlockPermission(acc.Id);
        ApprovalProcessUtils.unlockFromApproval(acc.Id);
    }
}