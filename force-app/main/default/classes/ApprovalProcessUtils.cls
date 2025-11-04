public without sharing class ApprovalProcessUtils {
	@AuraEnabled
    public static String hasUnlockPermission(String pStrRecId){
        String strResp;
        
        strResp = !FeatureManagement.checkPermission('Approval_Process_Unlock')? 'Unauthorized' : 
        			!Approval.isLocked(pStrRecId)? 'Unlocked' : 'Proceed';
        return strResp;
    }
    @AuraEnabled
    public static void unlockFromApproval(String pStrRecId){
        if(FeatureManagement.checkPermission('Approval_Process_Unlock') && Approval.isLocked(pStrRecId)){
            Approval.unlock(pStrRecId);
        }
    }
}