@isTest
private class Account_Delete_Staging_2_Tester {
    static testMethod void account_delete_staging_2_tester() {
        TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();
        
        if(triggerCus == null || triggerCus.Id == null ){
            triggerCus = TestDataFactory.createTriggerCustomSetting();
        }
        
        
        //create Account
        Account my_account = new Account(
          Name = 'My Soon to be Deleted Account',
          BillingPostalCode = '55555', 
          BillingCountry = 'Angola',
          //Primary_Product_Interest__c = 'Other',
          Account_Type__c = 'Hospital'
        );
        insert my_account;
        delete my_account;
    } 
    
}