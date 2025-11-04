@isTest(seeAllData = false)
private class Account_Team_Reassignment_Tester {
// Ver 7
// ER 9/12/11: updated to account for lead Assignment, revised 
// custom settings and better code coverage
//Acct Type = Distributor
//Acct Type = Home Health
//Acct Sub_Type = MD - Urologist
//Acct Type = Inter Company

   static testMethod void account_assignment_tester() {
        // Method to test the account assignment    
        
        //Id customRecordId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        //Id prospectRecordId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account').getRecordTypeId();
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        //Create a map of the Record Type Names and IDs and a second 
        //with Id and Name = e.i... RT Mapping
        Map<String,Id> rt_map_name = new Map<String,Id>();
        Map<Id,String> rt_map_id = new Map<Id,String>();
        RecordType[] rts = [SELECT Id, Name, DeveloperName, SObjectType FROM RecordType];
        For(RecordType rt : rts){
            rt_map_name.put(rt.DeveloperName,rt.id);
            rt_map_id.put(rt.id,rt.DeveloperName);
        }
        system.debug('ER- rt_map_name: '+rt_map_name);
        system.debug('ER- rt_map_id: '+rt_map_id);
        
        
        //Creating Custom Setting Records
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Type__c = 'TR';
        c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
        c3.Assign__c = true;
        c3.Team_Role_Name__c = 'ID - Technical Consultant';
        c3.Value__c='On';
        insert c3;
        
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Type__c = 'TR';
        c.Zip_Map_Field__c = 'ID_SBE__c';
        c.Assign__c = true;
        c.Team_Role_Name__c = 'ID - Molecular SBE';
        c.Value__c='On';
        insert c;
        
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Type__c = 'MAP';
        c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
        c1.Value__c= rt_map_name.get('Customer_Account')+':'+rt_map_name.get('Prospect_Account');
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
        c2.Type__c = 'MAP';
        c2.Value__c= rt_map_name.get('Customer_Account')+':'+rt_map_name.get('Prospect_Account');
        insert c2;
        
        CS_Account_Assignment__c c4=new CS_Account_Assignment__c();
        c4.Name='ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
        c4.Zip_Map_Field__c = 'n/a';
        c4.Type__c = 'Value';
        c4.Value__c='On';
        insert c4;
        
        CS_Account_Assignment__c c5=new CS_Account_Assignment__c();
        c5.Name='ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
        c5.Zip_Map_Field__c = 'n/a';
        c5.Type__c = 'Value';
        c5.Value__c= UserInfo.getuserId();
        insert c5;
        
        CS_Account_Assignment__c c6=new CS_Account_Assignment__c();
        c6.Name='ACCOUNT_ASSIGNMENT_API_USER_ID';
        c6.Zip_Map_Field__c = 'n/a';
        c6.Type__c = 'Value';
        c6.Value__c= UserInfo.getuserId();
        insert c6;
        
        
        //Define the Default Value
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-55555';
        zip_code_mapping.Zip_Code__c='55555';
        zip_code_mapping.State__c='CO';
        zip_code_mapping.City__c='Westminster';
        zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
       
       Zip_Code_Mapping__c zip_code_mapping5 = new Zip_Code_Mapping__c();
        zip_code_mapping5.Name='ZIP-53063';
        zip_code_mapping5.Zip_Code__c='53063';
        zip_code_mapping5.State__c='CO';
        zip_code_mapping5.City__c='Westminster';
        zip_code_mapping5.Time_Zone__c='Mountain';
        insert zip_code_mapping5;
       
       Zip_Code_Mapping__c zip_code_mapping6 = new Zip_Code_Mapping__c();
        zip_code_mapping6.Name='ZIP-33037';
        zip_code_mapping6.Zip_Code__c='33037';
        zip_code_mapping6.State__c='CO';
        zip_code_mapping6.City__c='Westminster';
        zip_code_mapping6.Time_Zone__c='Mountain';
        insert zip_code_mapping6;
       
       Zip_Code_Mapping__c zip_code_mapping4 = new Zip_Code_Mapping__c();
        zip_code_mapping4.Name='ZIP-09990';
        zip_code_mapping4.Zip_Code__c='09990';
        zip_code_mapping4.State__c='CO';
        zip_code_mapping4.City__c='Westminster';
        zip_code_mapping4.Time_Zone__c='Mountain';
        insert zip_code_mapping4;
       
       Zip_Code_Mapping__c zip_code_mapping1 = new Zip_Code_Mapping__c();
        zip_code_mapping1.Name='ZIP-33068';
        zip_code_mapping1.Zip_Code__c='33068';
        zip_code_mapping1.State__c='CO';
        zip_code_mapping1.City__c='Westminster';
        zip_code_mapping1.Time_Zone__c='Mountain';
        insert zip_code_mapping1;
       
       Zip_Code_Mapping__c zip_code_mapping2 = new Zip_Code_Mapping__c();
        zip_code_mapping2.Name='ZIP-54255';
        zip_code_mapping2.Zip_Code__c='54255';
        zip_code_mapping2.State__c='CO';
        zip_code_mapping2.City__c='Westminster';
        zip_code_mapping2.Time_Zone__c='Mountain';
        insert zip_code_mapping2;
       
       Zip_Code_Mapping__c zip_code_mapping3 = new Zip_Code_Mapping__c();
        zip_code_mapping3.Name='ZIP-23067';
        zip_code_mapping3.Zip_Code__c='23067';
        zip_code_mapping3.State__c='CO';
        zip_code_mapping3.City__c='Westminster';
        zip_code_mapping3.Time_Zone__c='Mountain';
        insert zip_code_mapping3;
        
        // Set Testing Parameter
        //CS_Account_Assignment__c my_cp = new CS_Account_Assignment__c(Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING', Value__c = 'On');
        //insert my_cp;
        
        
            
        //Update
        Account my_acct_1 = new Account (
            Name = 'New SAP Account Test',   
            BillingPostalCode = '55555', 
            BillingCountry = 'Canada',
            BillingCity = 'Test',
            BillingStreet = 'Test',
            BillingState = 'Test',
            Account_Type__c = 'New SAP Account',
            //RecordTypeId = '012700000001VNjAAM',
            RecordTypeId = rt_map_name.get('Customer_Account'),
            Reassign_Account_Team__c = True
            ); 
/*        
        Account my_acct_2 = new Account ( 
            Name = 'New SAP Account Test 2', 
            BillingPostalCode = '55222', 
            Account_Type__c = 'Distributor',
            //RecordTypeId = '012Q00000008ZBn',
            RecordTypeId = rt_map_name.get('AHM_Account'),
            Reassign_Account_Team__c = True
            ); 
*/        
        //Insert
        Account my_acct_3 = new Account ( 
            Name = 'New SAP Account Test 3', 
            BillingPostalCode = '53063', 
            BillingCountry = 'Canada',
            BillingCity = 'Test2',
            BillingStreet = 'Test2',
            BillingState = 'Test2',
            Account_Type__c = 'New SAP Account',
            //RecordTypeId = '012700000001VNjAAM'
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 
/*
        Account my_acct_4 = new Account (
            Name = 'New SAP Account Test 4', 
            BillingPostalCode = '09990', 
            Account_Type__c = 'Inter Company',
            //RecordTypeId = '012Q00000008ZBn'
            RecordTypeId = rt_map_name.get('AHM_Account')
            ); 
*/
        //GPO Account Type
        Account my_acct_5 = new Account (
            Name = 'GPO Account Test', 
            BillingPostalCode = '00501',
            BillingCountry = 'Canada',
            BillingCity = 'Test3',
            BillingStreet = 'Test3',
            BillingState = 'Test3', 
            Account_Type__c = 'GPO',
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 
            
        //IDN Account Type
        Account my_acct_6 = new Account (
            Name = 'IDN Account Test', 
            BillingPostalCode = '09990', 
            BillingCountry = 'Canada',
            BillingCity = 'Test4',
            BillingStreet = 'Test4',
            BillingState = 'Test4',
            Account_Type__c = 'IDN',            
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 

        Account my_acct_7 = new Account (
            Name = 'Comp7', 
            BillingPostalCode = '33037', 
            BillingCountry = 'Canada',
            BillingCity = 'Test5',
            BillingStreet = 'Test5',
            BillingState = 'Test5',
            //Primary_Product_Interest__c = 'Other',
            Account_Type__c = 'Physician\'s Office',
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 
        
        //Less than 5 character zip
        Account my_acct_8 = new Account (
            Name = 'Account Test', 
            BillingPostalCode = '33068',
            Account_Type__c = 'Home Health',
            BillingCountry = 'Canada',
            BillingCity = 'Test6',
            BillingStreet = 'Test6',
            BillingState = 'Test6',
            Lock_Account_Team__c = false,
            RecordTypeId = rt_map_name.get('Prospect_Account')
            ); 
        
        //Insert single record
        insert my_acct_8;   

        //Zip not found
        Account my_acct_9 = new Account ( 
            Name = 'Account Test 2', 
            BillingPostalCode = '33061', //<- 4 characters
            Account_Type__c = 'Distributor',
            BillingCountry = 'Canada',
            BillingCity = 'Test7',
            BillingStreet = 'Test7',
            BillingState = 'Test7',
            RecordTypeId = rt_map_name.get('Customer_Account'),
            OwnerID = [SELECT Name, Value__c FROM CS_Account_Assignment__c WHERE Name = 'ACCOUNT_ASSIGNMENT_API_USER_ID'].Value__c
            ); 

        // MOD 9/12/11 START    
        //Distributor Account
/*        Account my_acct_10 = new Account (
            Name = 'Account Test', 
            BillingPostalCode = '33067',
            Account_Type__c = 'Distributor',
            RecordTypeId = rt_map_name.get('Distributor_Account')
            ); 
*/    //Acct Type = Home Health
        Account my_acct_11 = new Account (
            Name = 'Account Test', 
            BillingPostalCode = '33023',
            BillingCountry = 'Canada',
            Account_Type__c = 'Home Health',
            Account_Sub_Type__c='MD - Urologist',
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 

    //Acct Type = Inter Company
        Account my_acct_12 = new Account (
            Name = 'Account Test', 
            BillingPostalCode = '32067',
            BillingCountry = 'Canada',
            BillingCity = 'Test8',
            BillingStreet = 'Test8',
            BillingState = 'Test8',
            Account_Type__c = 'Inter Company',
            RecordTypeId = rt_map_name.get('Customer_Account')
            ); 
            
        // MOD 9/12/11 END    

        //Insert single record
        insert my_acct_9;   

        //Insert Records
//        Account[] my_accounts = new Account[]{my_acct_1, my_acct_2, my_acct_3, my_acct_4, my_acct_5, my_acct_6, my_acct_7, my_acct_10, my_acct_11, my_acct_12};
        Account[] my_accounts = new Account[]{my_acct_1,my_acct_3, my_acct_5, my_acct_6, my_acct_7, my_acct_11, my_acct_12};

        insert my_accounts;
        
        
        //Test Account Team Reassignment
        my_acct_1.Reassign_Account_Team__c = true;
        my_acct_1.BillingPostalCode = '54255';
/*
        my_acct_2.Reassign_Account_Team__c = true;
        my_acct_2.BillingPostalCode = '54134';
*/

        my_acct_3.Reassign_Account_Team__c = true;
        my_acct_3.BillingPostalCode = '99999';
/*
        my_acct_4.Reassign_Account_Team__c = true;
        my_acct_4.BillingPostalCode = '33131';
*/        
        my_acct_5.Reassign_Account_Team__c = true;
        my_acct_5.BillingPostalCode = '23067';

        my_acct_6.Reassign_Account_Team__c = true;
        my_acct_7.Reassign_Account_Team__c = true;
        
        my_acct_8.Reassign_Account_Team__c = true;
        my_acct_8.BillingPostalCode = '99999';
        
        my_acct_9.Reassign_Account_Team__c = true;
        my_acct_9.BillingPostalCode = '99999';

        update my_acct_8;
        update my_acct_9;
        update my_accounts;
        
    }
}