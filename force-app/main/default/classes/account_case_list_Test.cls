/*
* Class Name: account_case_list_Test
* Description: account_case_list_Test  is a tester class for the account_case_listclass 
* Created By: Deloitte
 *Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/
@isTest(seeAllData = false)
public class account_case_list_Test {
    
    @testSetup
    public static void setUpMethod(){
         User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
       TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
       User u = SC_DataFactory.createTestUser();
        insert u;
        
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        insert c2;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        Hierarchy_Setting__c hs = new Hierarchy_Setting__c();
        hs.CS_Account_Case_Columns1__c = 'CaseNumber,Case_Owner_Group__c,Type,Status_Sales__c,Primary_Product_Family__c,CreatedDate,ClosedDate,Subject';
        insert hs;
        
        //creating account data for updating
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        acc.BillingCountry = 'Sudan';
        acc.Geography__c = 'AFR';
        insert acc;
        
        //Id caseRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('USA ID Wellness Check').getRecordTypeId();
        
        List<Case> caseList = new List<Case>();
        
        Case cs1 = new Case();
        cs1.AccountId = acc.Id;
        cs1.Status = 'Intake';
        cs1.CurrencyIsoCode = 'USD';
        cs1.Origin = 'Email';
        cs1.Type = 'Complaint';
        cs1.Subject = 'Test Subject';
        caseList.add(cs1);
        
        Case cs2 = new Case();
        cs2.AccountId = acc.Id;
        cs2.Status = 'Intake';
        cs2.CurrencyIsoCode = 'USD';
        cs2.Origin = 'Phone';
        cs2.Type = 'Inquiry';
        cs2.Subject = 'Test Subject';
        caseList.add(cs2);
        insert caseList;
    }
   }
    public static testMethod void testMethod1(){
        
        test.startTest();
            
            Account acc = [Select Id from Account where Name = 'Test Account' limit 1];
            ApexPages.currentPage().getParameters().put('aid', String.valueOf(acc.Id));
            account_case_list accController = new account_case_list();
            accController.toggleSort();
            Integer count = accController.getpcount();
        test.stopTest();
    }
}