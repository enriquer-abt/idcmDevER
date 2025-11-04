/*
* Class Name: ApprovalValidationController 
* Description: ApprovalValidationController class is a to create and display custom message for Approval Request 
* Created By: Deloitte
* Created Date: 01/20/2020
* Modified By : 
* Modified Date : 01/27/2020
* User Story Number/s : 1338
*/
public with sharing class ApprovalValidationController {
	
    @AuraEnabled
    public static String validateRequest(String recordId){
        System.debug('recordId:'+recordId);
        String query = '';
        if(recordId == null){
            ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
            wrapper.msg = Label.Invalid_Record_Id;
            wrapper.hasError = true;
            return System.JSON.serialize(wrapper);
        }
        else{
            ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
            Id recId = Id.valueOf(recordId);
            String objName = ApprovalValidationController.getObjAPIName(recordId);
            if(objName == Label.OrderAPIName){
                query = 'Select Id,OwnerId,Owner.Profile.Name,Status, (Select Id from OrderItems) from Order where Id =: recId limit 1';
            	Order orderRecord = (Order)Database.query(query);
                wrapper.objName = Label.OrderAPIName;
                wrapper.orderRecord = orderRecord;
                List<OrderItem> orderItems = orderRecord.OrderItems;
                if(orderItems.isEmpty()){
                    wrapper.msg = Label.Approval_Warning;
                    wrapper.hasError = true;
                }
                else if(orderRecord.Status == Label.Submitted_for_Approval){
                    wrapper.msg = Label.Already_Submitted;
                    wrapper.hasError = true;
                }
            }
            else{
                query = 'Select Id,Owner.Profile.Name,Approval_Status__c, (Select Id from Approval_Requests_Products__r) from Approval_Requests__c where Id =: recId limit 1';
            	Approval_Requests__c specialPricingRecord = (Approval_Requests__c)Database.query(query);
                wrapper.objName = Label.Special_Pricing;
                wrapper.spricingRecord = specialPricingRecord;
                List<Approval_Requests_Product__c> productList = specialPricingRecord.Approval_Requests_Products__r;
                if(productList.isEmpty()){
                    wrapper.msg = Label.Approval_Warning;
                    wrapper.hasError = true;
                }
                else if(specialPricingRecord.Approval_Status__c == Label.Submitted){
                    wrapper.msg = Label.Already_Submitted;
                    wrapper.hasError = true;
                }
                else if(specialPricingRecord.Approval_Status__c == Label.Special_Pricing_Approved){
                    wrapper.msg = Label.Special_Pricing_Approved_Warning;
                    wrapper.hasError = true;
                }
            }
            System.debug('+++++++++++++wrapper:'+wrapper);
            return System.JSON.serialize(wrapper);
        }
    }
    
    @AuraEnabled
    public static String submitForApproval(String inputWrapper, String comments){
        String profileName = ApprovalValidationController.getUserProfile();
        ApprovalValidationWrapper input = (ApprovalValidationWrapper) System.JSON.deserialize(inputWrapper, ApprovalValidationWrapper.class);
        if(input.objName == Label.OrderAPIName){
            Approval.ProcessSubmitRequest orderRequest = new Approval.ProcessSubmitRequest();
            if(comments != ''){
                orderRequest.setComments(comments);
            }
            orderRequest.setObjectId(input.orderRecord.id);
            orderRequest.setSubmitterId(input.orderRecord.ownerId);
            if(profileName.contains(Label.Admin)){
                orderRequest.setProcessDefinitionNameOrId(Label.Order_Approval_ID);
                orderRequest.setSkipEntryCriteria(true);
            }
            else if(input.orderRecord.Owner.Profile.Name.contains(Label.Owner_CM)){
                orderRequest.setProcessDefinitionNameOrId(Label.Order_Approval_CM);// provide approval pr ocess name
                orderRequest.setSkipEntryCriteria(false);
            }
            else{
                orderRequest.setProcessDefinitionNameOrId(Label.Order_Approval_ID);
                orderRequest.setSkipEntryCriteria(false);
            }
            try{
                Approval.ProcessResult result1 = Approval.process(orderRequest);
                if(result1.isSuccess()){
                    ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                    wrapper.msg = Label.Order_Submitted;
                    wrapper.hasError = false;
                    return System.JSON.serialize(wrapper);
                }
                else{
                    ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                    wrapper.msg = Label.Error_Occured;
                    wrapper.hasError = true;
                    return System.JSON.serialize(wrapper);
                }
            }catch(Exception e){
                ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                wrapper.msg = Label.Invalid_Request;
                wrapper.hasError = true;
                return System.JSON.serialize(wrapper);
            } 
        }
        else{
            Approval.ProcessSubmitRequest sprRequest = new Approval.ProcessSubmitRequest();
            if(comments != ''){
                sprRequest.setComments(comments);
            }
            sprRequest.setObjectId(input.spricingRecord.id);
            sprRequest.setSubmitterId(input.spricingRecord.ownerId);
            if(profileName.contains(Label.Admin)){
                sprRequest.setProcessDefinitionNameOrId(Label.Special_Pricing_ID);
                sprRequest.setSkipEntryCriteria(true);
            }
            else if(input.spricingRecord.Owner.Profile.Name.contains(Label.Owner_CM)){
                sprRequest.setProcessDefinitionNameOrId(Label.Special_Pricing_CM);// provide approval pr ocess name
                sprRequest.setSkipEntryCriteria(false);
            }
            else{
                sprRequest.setProcessDefinitionNameOrId(Label.Special_Pricing_ID);
                sprRequest.setSkipEntryCriteria(false);
            }
            try{
                Approval.ProcessResult result1 = Approval.process(sprRequest);
                if(result1.isSuccess()){
                    ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                    wrapper.msg = Label.Special_Pricing_Submitted;
                    wrapper.hasError = false;
                    return System.JSON.serialize(wrapper);
                }
                else{
                    ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                    wrapper.msg = Label.Error_Occured;
                    wrapper.hasError = true;
                    return System.JSON.serialize(wrapper);
                }
            }catch(Exception e){
                ApprovalValidationWrapper wrapper = new ApprovalValidationWrapper();
                wrapper.msg = Label.Invalid_Request;
                wrapper.hasError = true;
                return System.JSON.serialize(wrapper);
            }
        }
    }
    
    public static String getObjAPIName(String recordId){
        String objectAPIName = '';
        String keyPrefix = recordId.substring(0,3);
        for( Schema.SObjectType obj : Schema.getGlobalDescribe().Values() ){
            String prefix = obj.getDescribe().getKeyPrefix();
            if(prefix == keyPrefix){
                objectAPIName = obj.getDescribe().getName();
                break;
            }
        }
        return objectAPIName;
    }
    
    public static String getUserProfile(){
        Profile tempProfile = [SELECT Id, Name FROM Profile WHERE Id =: userinfo.getProfileId() LIMIT 1];
		return tempProfile.Name;
    }
}