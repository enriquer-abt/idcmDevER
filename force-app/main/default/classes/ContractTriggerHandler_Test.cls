/*
* Class Name: ContractTriggerHandler_Test 
* Description: ContractTriggerHandler_Test is a tester class for the ContractTriggerHandler class 
* Created By: Deloitte
 *Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: setup testdata as running user to avoid mixeddml operation with introduction of chattergroup automation processbuilder on user.
*/
@isTest(seeAllData=false)
public class ContractTriggerHandler_Test {

    @testSetup
    public static void testSetUp(){
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){

        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        //SC_DataFactory.createCustomSettingData();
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
              
        User u = SC_DataFactory.createTestUser();
        insert u;
                
        Account acc = SC_DataFactory.createTestAccount(u.Id);
        insert acc;
        
        Contract cont = new Contract();
        cont.AccountId = acc.Id;
        cont.StartDate = System.today().addYears(-1).addDays(1);
        cont.ContractTerm = 12;
        cont.Auto_renewal__c = 'Yes';
        cont.Name = 'Test Contract';
        cont.Renewal_Term__c = '4';
        cont.Auto_Non_Renewal_Notice_Received__c = false;
        insert cont;
        
    }
   } 
    static testMethod void testMethod1(){
        Account acc = [Select Id from Account where Name = 'Test Account' limit 1];
        Test.startTest();
            Contract cont = new Contract();
            cont.AccountId = acc.Id;
            cont.StartDate = System.today().addYears(-1).addDays(1);
            cont.ContractTerm = 12;
            cont.Auto_renewal__c = 'Yes';
            cont.Renewal_Term__c = '4';
            cont.EndDate = System.TODAY() + 100;
            cont.Auto_Non_Renewal_Notice_Received__c = false;
            insert cont;
        Test.stopTest();
    }
    
    static testMethod void testMethod2(){
        Contract con = [Select Id,AccountId from Contract where Name = 'Test Contract' limit 1];
        Test.startTest();
            Account acc = TestDataFactory.createAccount(); 
            con.AccountId = acc.Id;
            update con;
        Test.stopTest();
    }
}