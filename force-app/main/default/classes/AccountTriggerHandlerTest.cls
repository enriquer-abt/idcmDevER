/*
 * Class Name: AccountTriggerHandlerTest
 * Description: AccountTriggerHandlerTest is a tester class for the AccountTriggerHandler class 
 * Created By: Deloitte
 * Created Date: 11/15/2019
 * Modified By : Geetha Katta
 * Modified Date : 1/14/2021
 * User Story Number/s : ARID-4164
 * Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
 */
@isTest
private class AccountTriggerHandlerTest {
@TestSetup
    static void setup() {
        EmailTemplate et = new EmailTemplate();
        et.Name = 'Wellness Check Due Date';
        et.IsActive = true;
        et.FolderId = [SELECT Id FROM Folder WHERE Type = 'Email' LIMIT 1].Id;
          et.DeveloperName  = 'Wellness_Check_Due_Date';
        et.TemplateType = 'text'; // Or 'html', 'custom', etc.
        insert et;
    }
    static testMethod void testMethod1() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {
            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }


            CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
            c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
            c3.Type__c = 'TR';
            c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
            c3.Assign__c = true;
            c3.Team_Role_Name__c = 'ID - Technical Consultant';
            c3.Value__c = 'On';
            insert c3;

            CS_Account_Assignment__c c = new CS_Account_Assignment__c();
            c.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
            c.Value__c = 'On';
            insert c;

            CS_Account_Assignment__c c1 = new CS_Account_Assignment__c();
            c1.Name = 'ACCT_ASSIGNMENT_RECORD_TYPES';
            c1.Type__c = 'MAP';
            c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
            c1.Value__c = '012180000000cVx';
            insert c1;

            CS_Account_Assignment__c c2 = new CS_Account_Assignment__c();
            c2.Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
            c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
            c2.Type__c = 'MAP';
            c2.Value__c = '';
            insert c2;

            CS_Account_Assignment__c c4 = new CS_Account_Assignment__c();
            c4.Name = 'ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
            c4.Zip_Map_Field__c = 'n/a';
            c4.Type__c = 'Value';
            c4.Value__c = 'On';
            insert c4;

            CS_Account_Assignment__c c5 = new CS_Account_Assignment__c();
            c5.Name = 'ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
            c5.Zip_Map_Field__c = 'n/a';
            c5.Type__c = 'Value';
            c5.Value__c = UserInfo.getuserId();
            insert c5;



            CS_Account_Assignment__c c6 = new CS_Account_Assignment__c();
            c6.Name = 'ACCT_ASSIGNMENT_SalesOrg';
            c6.Zip_Map_Field__c = 'n/a';
            c6.Type__c = 'Value';
            c6.Value__c = '1087:1057:1044:1054:1048:1049:1067';
            insert c6;


            CS_Account_Assignment__c c7 = new CS_Account_Assignment__c();
            c7.Name = 'ACCT_ASSIGNMENT_GEOGRAPHY';
            c7.Zip_Map_Field__c = 'n/a';
            c7.Type__c = 'Value';
            c7.Value__c = 'USA';
            insert c7;


            //inserting Territory Map USA record 
            Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
            zip_code_mapping.Name = 'ZIP-99999';
            zip_code_mapping.Zip_Code__c = '99999';
            zip_code_mapping.State__c = 'CO';
            zip_code_mapping.City__c = 'Westminster';
            zip_code_mapping.Time_Zone__c = 'Mountain';
            insert zip_code_mapping;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('AFR Territory Map').getRecordTypeId();
            terrMap.Africa_Regions__c = 'Southern Africa';
            terrMap.Country_Code__c = 'Zimbabwe';
            terrMap.Geography__c = 'AFR';

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('AFR Territory Map').getRecordTypeId();
            terrMap1.Africa_Regions__c = 'Southern Africa';
            terrMap1.Country_Code__c = 'Angola';
            terrMap1.Geography__c = 'AFR';

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;


            //creating account data for updating
            Account acc = new Account();
            //acc.RecordTypeId='012180000000cVxAAI';
            acc.Name = 'Testing';
            acc.Account_Type__c = 'GPO';
            acc.BillingPostalCode = '12345';
            acc.ShippingPostalCode = '12345';
            acc.BillingCountry = 'Zimbabwe';
            acc.Geography__c = 'AFR';
            acc.Reassign_Account_Team__c = true;
            insert acc;

            Quote_to_Contract__c q2cObj = new Quote_to_Contract__c();
            q2cObj.Account__c = acc.Id;
            q2cObj.Status__c = 'Awaiting Info';
            q2cObj.There_is_NO_related_Opportunity__c = true;
            q2cObj.This_is_NOT_a_Contract_Renewal__c = TRUE;
            insert q2cObj;

            try {
                Account accObj = [Select Name, BillingCountry from Account where Id =: acc.Id];
                acc.BillingCountry = 'Angola';
                acc.Name = 'Changed Name';

                update acc;
            } catch (Exception e) {}
        }
    }
    static testMethod void testMethod2() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {
            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }


            CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
            c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
            c3.Type__c = 'TR';
            c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
            c3.Assign__c = true;
            c3.Team_Role_Name__c = 'ID - Technical Consultant';
            c3.Value__c = 'On';
            insert c3;

            CS_Account_Assignment__c c = new CS_Account_Assignment__c();
            c.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
            c.Type__c = 'TR';
            c.Zip_Map_Field__c = 'ID_SBE__c';
            c.Assign__c = true;
            c.Team_Role_Name__c = 'ID - Molecular SBE';
            c.Value__c = 'On';
            insert c;

            CS_Account_Assignment__c c1 = new CS_Account_Assignment__c();
            c1.Name = 'ACCT_ASSIGNMENT_RECORD_TYPES';
            c1.Type__c = 'MAP';
            c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
            c1.Value__c = '012180000000cVx';
            insert c1;

            CS_Account_Assignment__c c2 = new CS_Account_Assignment__c();
            c2.Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
            c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
            c2.Type__c = 'MAP';
            c2.Value__c = '';
            insert c2;

            CS_Account_Assignment__c c4 = new CS_Account_Assignment__c();
            c4.Name = 'ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
            c4.Zip_Map_Field__c = 'n/a';
            c4.Type__c = 'Value';
            c4.Value__c = 'On';
            insert c4;

            CS_Account_Assignment__c c5 = new CS_Account_Assignment__c();
            c5.Name = 'ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
            c5.Zip_Map_Field__c = 'n/a';
            c5.Type__c = 'Value';
            c5.Value__c = UserInfo.getuserId();
            insert c5;

            //inserting Territory Map USA record 
            Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
            zip_code_mapping.Name = 'ZIP-99999';
            zip_code_mapping.Zip_Code__c = '99999';
            zip_code_mapping.State__c = 'CO';
            zip_code_mapping.City__c = 'Westminster';
            zip_code_mapping.Time_Zone__c = 'Mountain';
            insert zip_code_mapping;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('AFR Territory Map').getRecordTypeId();
            terrMap.Africa_Regions__c = 'Southern Africa';
            terrMap.Country_Code__c = 'South Africa';
            terrMap.Geography__c = 'AFR';

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('AFR Territory Map').getRecordTypeId();
            terrMap1.Africa_Regions__c = 'Southern Africa';
            terrMap1.Country_Code__c = 'Angola';
            terrMap1.Geography__c = 'AFR';

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name =: Label.Integration_Profile_Name].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US');
            insert u;
            System.runAs(u) {

                //creating account data for updating
                Account acc = new Account();
                //acc.RecordTypeId='012180000000cVxAAI';
                acc.Name = 'Testing';
                acc.Account_Type__c = 'GPO';
                acc.BillingPostalCode = '12345';
                acc.ShippingPostalCode = '12345';
                acc.BillingCountry = 'South Africa';
                acc.Geography__c = 'AFR';
                acc.Reassign_Account_Team__c = true;
                insert acc;

                Quote_to_Contract__c q2cObj = new Quote_to_Contract__c();
                q2cObj.Account__c = acc.Id;
                q2cObj.Status__c = 'Awaiting Info';
                q2cObj.There_is_NO_related_Opportunity__c = true;
                q2cObj.This_is_NOT_a_Contract_Renewal__c = TRUE;
                insert q2cObj;

                try {
                    Account accObj = [Select Name, BillingCountry from Account where Id =: acc.Id];
                    acc.BillingCountry = 'Angola';
                    acc.Name = 'Changed Name';

                    update acc;
                } catch (Exception e) {}
            }
        }
    }
    static testMethod void testMethodIND() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            List < Territory_Map__c > terriList = new List < Territory_Map__c > ();

            Territory_Map__c obj = new Territory_Map__c();
            obj.State_Province__c = 'Chhattisgarh';
            obj.Geography__c = 'IND';
            obj.Country_Code__c = 'India';
            obj.City__c = 'Bilaspur';
            obj.CM_Region__c = 'CENTRAL';
            obj.State_Code__c = 'CG';
            obj.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('IND Territory Map').getRecordTypeId();

            terriList.add(obj);

            Territory_Map__c obj1 = new Territory_Map__c();
            obj1.State_Province__c = 'Chhattisgarh';
            obj1.Geography__c = 'IND';
            obj1.Country_Code__c = 'India';
            obj1.City__c = 'Bilaspur';
            obj1.ID_Region__c = 'CENTRAL';
            obj1.State_Code__c = 'CG';
            obj1.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('IND Territory Map').getRecordTypeId();

            terriList.add(obj1);

            Account acc = new Account();
            //acc.RecordTypeId='012180000000cVxAAI';
            acc.Name = 'Testing India Record';
            acc.Account_Type__c = 'Dental';
            acc.Lock_Account_Team__c = false;
            acc.Reassign_Account_Team__c = true;
            acc.BillingPostalCode = '3534545';
            acc.BillingCity = 'Bilaspur';
            acc.BillingState = 'CG';
            acc.BillingCountry = 'India';
            acc.Geography__c = 'IND';
            acc.ID_Region__c = 'South';
            insert acc;

            acc.BillingCity = 'Test';
            acc.ID_Region__c = 'South';
            update acc;
        }
    }
    static testMethod void testMethodKOR() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            List < Territory_Map__c > terriList = new List < Territory_Map__c > ();

            Territory_Map__c obj = new Territory_Map__c();
            obj.State_Province__c = 'Seoul';
            obj.Geography__c = 'APAC';
            obj.Country_Code__c = 'Korea';
            obj.City__c = '???';
            obj.ID_Region__c = 'Seoul Metro';
            obj.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('KOR Territory Map').getRecordTypeId();

            terriList.add(obj);

            Territory_Map__c obj1 = new Territory_Map__c();
            obj.State_Province__c = '??';
            obj.Geography__c = 'APAC';
            obj.Country_Code__c = 'Korea';
            obj.City__c = '???';
            obj.CM_Region__c = '??/???/???';
            obj1.RecordTypeId = Schema.SObjectType.Territory_Map__c.getRecordTypeInfosByName().get('KOR Territory Map').getRecordTypeId();

            terriList.add(obj1);

            Account acc = new Account();
            //acc.RecordTypeId='012180000000cVxAAI';
            acc.Name = 'Testing India Record';
            acc.Account_Type__c = 'Dental';
            acc.BillingPostalCode = '3534545';
            acc.BillingCity = '???';
            acc.BillingState = 'Seoul';
            acc.BillingCountry = 'Korea';
            acc.Geography__c = 'APAC';

            insert acc;

            acc.BillingCity = 'Test';
            update acc;

        }
    }
    static testMethod void testMethodJPN() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'JPN Sales - CM'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'JPN');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('JPN Territory Map').getRecordTypeId();
            terrMap.City_Code__c = '01101';
            terrMap.Geography__c = 'JPN';

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('JPN Territory Map').getRecordTypeId();
            terrMap1.City_Code__c = '01102';
            terrMap1.Geography__c = 'JPN';

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb2 = new Team_Member__c();
            teamMemb2.Member__c = UserInfo.getUserId();
            teamMemb2.Territory_Map__c = terrMap1.Id;
            teamMemb2.Active__c = true;
            teamMemb2.Account_Access__c = 'Edit';
            teamMemb2.Team_Role__c = 'Country Manager';

            insert teamMemb2;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            acc.Name = 'Testing JPN Record';
            acc.Account_Type__c = 'Clinic';
            acc.Geography__c = 'JPN';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Test';
            acc.City_Code__c = '01101';
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.City_Code__c = '01102';
            update acc;
        }
    }

    static testMethod void testMethodINDv2() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'JPN Sales - CM'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'IND');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('IND Territory Map').getRecordTypeId();
            terrMap.City_Code__c = '01101';
            terrMap.Geography__c = 'IND';

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('IND Territory Map').getRecordTypeId();
            terrMap1.City_Code__c = '01102';
            terrMap1.Geography__c = 'IND';

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb2 = new Team_Member__c();
            teamMemb2.Member__c = UserInfo.getUserId();
            teamMemb2.Territory_Map__c = terrMap1.Id;
            teamMemb2.Active__c = true;
            teamMemb2.Account_Access__c = 'Edit';
            teamMemb2.Team_Role__c = 'Country Manager';

            insert teamMemb2;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            acc.Name = 'Testing IND Record';
            acc.Account_Type__c = 'Clinic';
            acc.Geography__c = 'JPN';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Test';
            acc.City_Code__c = '01101';
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.City_Code__c = '01102';
            update acc;
        }
    }


    static testMethod void testMethodEUR() {


        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }
            CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
            c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
            c3.Type__c = 'TR';
            c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
            c3.Assign__c = true;
            c3.Team_Role_Name__c = 'ID - Technical Consultant';
            c3.Value__c = 'On';
            insert c3;

            CS_Account_Assignment__c c = new CS_Account_Assignment__c();
            c.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
            c.Value__c = 'On';
            insert c;

            CS_Account_Assignment__c c1 = new CS_Account_Assignment__c();
            c1.Name = 'ACCT_ASSIGNMENT_RECORD_TYPES';
            c1.Type__c = 'MAP';
            c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
            c1.Value__c = '012180000000cVx';
            insert c1;

            CS_Account_Assignment__c c2 = new CS_Account_Assignment__c();
            c2.Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
            c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
            c2.Type__c = 'MAP';
            c2.Value__c = '';
            insert c2;

            CS_Account_Assignment__c c4 = new CS_Account_Assignment__c();
            c4.Name = 'ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
            c4.Zip_Map_Field__c = 'n/a';
            c4.Type__c = 'Value';
            c4.Value__c = 'On';
            insert c4;

            CS_Account_Assignment__c c5 = new CS_Account_Assignment__c();
            c5.Name = 'ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
            c5.Zip_Map_Field__c = 'n/a';
            c5.Type__c = 'Value';
            c5.Value__c = UserInfo.getuserId();
            insert c5;



            CS_Account_Assignment__c c6 = new CS_Account_Assignment__c();
            c6.Name = 'ACCT_ASSIGNMENT_SalesOrg';
            c6.Zip_Map_Field__c = 'n/a';
            c6.Type__c = 'Value';
            c6.Value__c = '1087:1057:1044:1054:1048:1049:1067';
            insert c6;


            CS_Account_Assignment__c c7 = new CS_Account_Assignment__c();
            c7.Name = 'ACCT_ASSIGNMENT_GEOGRAPHY';
            c7.Zip_Map_Field__c = 'n/a';
            c7.Type__c = 'Value';
            c7.Value__c = 'USA:EUR';
            insert c7;


            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'EUR Sales - CM'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'EUR');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('EU Territory Map').getRecordTypeId();
            terrMap.Sales_Organization__c = '1075';
            terrMap.Geography__c = 'EUR';
            terrMap.UpdateTerritoryInfo__c = true;

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('EU Territory Map').getRecordTypeId();
            terrMap1.Sales_Organization__c = '1048';
            terrMap1.Geography__c = 'EUR';
            terrMap1.UpdateTerritoryInfo__c = true;

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account').getRecordTypeId();
            acc.Name = 'Testing EUR Record';
            acc.Account_Type__c = 'Clinic';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Test';
            acc.Sales_Organization__c = '1075';
            acc.Geography__c = 'EUR';
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.Sales_Organization__c = '1048';
            update acc;

            Account acc1087 = new Account();
            acc1087.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account').getRecordTypeId();
            acc1087.Name = 'Testing USA Record 1087';
            acc1087.Account_Type__c = 'Clinic';
            acc1087.BillingPostalCode = '99999';
            acc1087.BillingCity = 'Test';
            acc1087.BillingState = 'Test';
            acc1087.BillingCountry = 'Test';
            acc1087.Sales_Organization__c = '1087';
            acc1087.Geography__c = 'USA';
            insert acc1087;

            acc1087.Reassign_Account_Team__c = true;
            acc1087.Sales_Organization__c = '1087';
            update acc1087;
        }
    }


    static testMethod void testMethodLAM() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'LAM CM Standard User'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'LAMTest',
                Email = 'LAMTest000@abbott.com',
                Username = System.now().getTime() + 'LAMTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'LAM');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('LAM Territory Map').getRecordTypeId();
            terrMap.Country_Code__c = 'Colombia';
            terrMap.Geography__c = 'LAM';
            terrMap.UpdateTerritoryInfo__c = true;

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('LAM Territory Map').getRecordTypeId();
            terrMap1.Country_Code__c = 'Brazil';
            terrMap1.Geography__c = 'LAM';
            terrMap1.UpdateTerritoryInfo__c = true;

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            acc.Name = 'Testing LAM Record';
            acc.Account_Type__c = 'Clinic';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Colombia';
            acc.Geography__c = 'LAM';
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.BillingCountry = 'Brazil';
            update acc;
        }
    }

    static testMethod void testMethodCHN() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'CHN Sales - CM'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'CHNTest',
                Email = 'CHNest000@abbott.com',
                Username = System.now().getTime() + 'CHNTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'CHN');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('CHN Territory Map').getRecordTypeId();
            terrMap.Country_Code__c = 'Colombia';
            terrMap.Geography__c = 'CHN';
            terrMap.UpdateTerritoryInfo__c = true;

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('CHN Territory Map').getRecordTypeId();
            terrMap1.Country_Code__c = 'China';
            terrMap1.Geography__c = 'CHN';
            terrMap1.UpdateTerritoryInfo__c = true;

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            acc.Name = 'Testing CHN Record';
            acc.Account_Type__c = 'Clinic';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Colombia';
            acc.Geography__c = 'CHN';
            acc.Lock_Account_Team__c = false;
            acc.Reassign_Account_Team__c = true;
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.BillingCountry = 'China';
            acc.BillingState = 'TC';
            update acc;
        }
    }

    static testMethod void testMethodAPACGeo() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {

            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'APAC Sales - ID'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'APACTest',
                Email = 'APACest000@abbott.com',
                Username = System.now().getTime() + 'APACTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US',
                Geography__c = 'APAC');
            insert u;

            Territory_Map__c terrMap = new Territory_Map__c();
            terrMap.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('APAC Territory Map').getRecordTypeId();
            terrMap.Country_Code__c = 'Colombia';
            terrMap.Geography__c = 'APAC';
            terrMap.UpdateTerritoryInfo__c = true;

            insert terrMap;

            Territory_Map__c terrMap1 = new Territory_Map__c();
            terrMap1.RecordTypeId = Schema.SObjectType.Territory_Map__C.getRecordTypeInfosByName().get('APAC Territory Map').getRecordTypeId();
            terrMap1.Country_Code__c = 'Thailand';
            terrMap1.Geography__c = 'APAC';
            terrMap1.UpdateTerritoryInfo__c = true;

            insert terrMap1;

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = terrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';

            insert teamMemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = terrMap1.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'Edit';
            teamMemb1.Team_Role__c = 'Country Manager';

            insert teamMemb1;

            Account acc = new Account();
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            acc.Name = 'Testing APAC Record';
            acc.Account_Type__c = 'Clinic';
            acc.BillingPostalCode = '99999';
            acc.BillingCity = 'Test';
            acc.BillingState = 'Test';
            acc.BillingCountry = 'Thailand';
            acc.Geography__c = 'APAC';
            acc.Lock_Account_Team__c = false;
            acc.Reassign_Account_Team__c = true;
            acc.ID_Region__c = '광주/전라도/제주도';
            acc.CM_Region__c = '부산울산경남';
            acc.Account_Region__c = 'Thailand';
            insert acc;

            acc.Reassign_Account_Team__c = true;
            acc.BillingCountry = 'Thailand';
            acc.ID_Region__c = '대전/충청도';
            update acc;
        }
    }

    static testMethod void testMethodAPAC() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {
            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }


            CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
            c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
            c3.Type__c = 'TR';
            c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
            c3.Assign__c = true;
            c3.Team_Role_Name__c = 'ID - Technical Consultant';
            c3.Value__c = 'On';
            insert c3;

            CS_Account_Assignment__c c = new CS_Account_Assignment__c();
            c.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
            c.Type__c = 'TR';
            c.Zip_Map_Field__c = 'ID_SBE__c';
            c.Assign__c = true;
            c.Team_Role_Name__c = 'ID - Molecular SBE';
            c.Value__c = 'On';
            insert c;

            CS_Account_Assignment__c c1 = new CS_Account_Assignment__c();
            c1.Name = 'ACCT_ASSIGNMENT_RECORD_TYPES';
            c1.Type__c = 'MAP';
            c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
            c1.Value__c = '012180000000cVx';
            insert c1;

            CS_Account_Assignment__c c2 = new CS_Account_Assignment__c();
            c2.Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
            c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
            c2.Type__c = 'MAP';
            c2.Value__c = '';
            insert c2;

            CS_Account_Assignment__c c4 = new CS_Account_Assignment__c();
            c4.Name = 'ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
            c4.Zip_Map_Field__c = 'n/a';
            c4.Type__c = 'Value';
            c4.Value__c = 'On';
            insert c4;

            CS_Account_Assignment__c c5 = new CS_Account_Assignment__c();
            c5.Name = 'ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
            c5.Zip_Map_Field__c = 'n/a';
            c5.Type__c = 'Value';
            c5.Value__c = UserInfo.getuserId();
            insert c5;

            //inserting Territory Map APAC record 

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'APAC Sales - CM'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US');
            insert u;
            System.runAs(u) {
                Territory_Map__c apacTerrMAp = SC_Datafactory.createTestAPACTerritoryMap();
                insert apacTerrMap;

                Territory_Map__c apacTerrMap1 = SC_Datafactory.createTestAPACTerritoryMap1();
                insert apacTerrMap1;
                Territory_Map__c apacTerrMap2 = SC_Datafactory.createTestAPACTerritoryMap2();
                insert apacTerrMap2;



                Team_Member__c teamMemb = new Team_Member__c();
                teamMemb.Member__c = UserInfo.getUserId();
                teamMemb.Territory_Map__c = apacTerrMap.Id;
                teamMemb.Active__c = true;
                teamMemb.Account_Access__c = 'Edit';
                teamMemb.Team_Role__c = 'Country Manager';

                insert teamMemb;

                Team_Member__c teamMemb1 = new Team_Member__c();
                teamMemb1.Member__c = UserInfo.getUserId();
                teamMemb1.Territory_Map__c = apacTerrMap1.Id;
                teamMemb1.Active__c = true;
                teamMemb1.Account_Access__c = 'Edit';
                teamMemb1.Team_Role__c = 'Country Manager';

                insert teamMemb1;

                Team_Member__c teamMemb2 = new Team_Member__c();
                teamMemb2.Member__c = UserInfo.getUserId();
                teamMemb2.Territory_Map__c = apacTerrMap2.Id;
                teamMemb2.Active__c = true;
                teamMemb2.Account_Access__c = 'Read';
                teamMemb2.Opportunity_Access__c = 'Edit';
                teamMemb2.Team_Role__c = 'CM Sales Rep';

                insert teamMemb2;

                Account acc = SC_DataFactory.createAPACTestAccount();
                insert acc;
                // acc.ID_Region__C = '대전/충청도';
                // update acc;
                Account acc2 = SC_DataFactory.createAPACTestAccount2();
                insert acc2;
                teamMemb.Active__c = false;
                // acc2.Reassign_Account_Team__c = TRUE;
                // update acc2;

            }
        }
    }

    static testMethod void testMethodRME() {
        User u1 = [SELECT Id FROM User WHERE Id =: UserInfo.getUserId()];
        system.runAs(u1) {
            TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();

            if (triggerCus == null || triggerCus.Id == null) {
                triggerCus = TestDataFactory.createTriggerCustomSetting();
            }


            CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
            c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
            c3.Type__c = 'TR';
            c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
            c3.Assign__c = true;
            c3.Team_Role_Name__c = 'ID - Technical Consultant';
            c3.Value__c = 'On';
            insert c3;

            CS_Account_Assignment__c c = new CS_Account_Assignment__c();
            c.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
            c.Type__c = 'TR';
            c.Zip_Map_Field__c = 'ID_SBE__c';
            c.Assign__c = true;
            c.Team_Role_Name__c = 'ID - Molecular SBE';
            c.Value__c = 'On';
            insert c;

            CS_Account_Assignment__c c1 = new CS_Account_Assignment__c();
            c1.Name = 'ACCT_ASSIGNMENT_RECORD_TYPES';
            c1.Type__c = 'MAP';
            c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
            c1.Value__c = '012180000000cVx';
            insert c1;

            CS_Account_Assignment__c c2 = new CS_Account_Assignment__c();
            c2.Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
            c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
            c2.Type__c = 'MAP';
            c2.Value__c = '';
            insert c2;

            CS_Account_Assignment__c c4 = new CS_Account_Assignment__c();
            c4.Name = 'ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF';
            c4.Zip_Map_Field__c = 'n/a';
            c4.Type__c = 'Value';
            c4.Value__c = 'On';
            insert c4;

            CS_Account_Assignment__c c5 = new CS_Account_Assignment__c();
            c5.Name = 'ACCOUNT_ASSIGNMENT_DEFAULT_OWNER';
            c5.Zip_Map_Field__c = 'n/a';
            c5.Type__c = 'Value';
            c5.Value__c = UserInfo.getuserId();
            insert c5;

            //inserting Territory Map APAC record 

            User u = new User(
                ProfileId = [SELECT Id FROM Profile WHERE Name = 'RME CM Standard User'].Id,
                UserRoleId = [Select Id from UserRole WHERE Name = 'System Administrator'].Id,
                LastName = 'lastTest',
                Email = 'lastTest000@abbott.com',
                Username = System.now().getTime() + 'lastTest000@abbott.com',
                CompanyName = 'ABBOTT',
                Title = 'title',
                Alias = 'alias',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                //CurrencyIsoCode = 'USD',
                LocaleSidKey = 'en_US');
            insert u;

            Territory_Map__c rmeTerrMAp = SC_Datafactory.createTestRMETerritoryMap();
            insert rmeTerrMap;
            Territory_Map__c rmeTerrMAp1 = SC_Datafactory.createTestRMETerritoryMap2();
            insert rmeTerrMap1;
            List < Team_Member__c > teammembslist = new list < Team_Member__c > ();

            Team_Member__c teamMemb = new Team_Member__c();
            teamMemb.Member__c = UserInfo.getUserId();
            teamMemb.Territory_Map__c = rmeTerrMap.Id;
            teamMemb.Active__c = true;
            teamMemb.Account_Access__c = 'Edit';
            teamMemb.Team_Role__c = 'Country Manager';
            insert teammemb;

            Team_Member__c teamMemb1 = new Team_Member__c();
            teamMemb1.Member__c = UserInfo.getUserId();
            teamMemb1.Territory_Map__c = rmeTerrMap.Id;
            teamMemb1.Active__c = true;
            teamMemb1.Account_Access__c = 'read';
            teamMemb1.Team_Role__c = 'Country Manager';
            insert teammemb1;

            Team_Member__c teamMemb3 = new Team_Member__c();
            teamMemb3.Member__c = UserInfo.getUserId();
            teamMemb3.Territory_Map__c = rmeTerrMap1.Id;
            teamMemb3.Active__c = true;
            teamMemb3.Account_Access__c = 'read';
            teamMemb3.Team_Role__c = 'CM Sales Rep';
            insert teammemb3;


            Account acc = SC_DataFactory.createRMETestAccount();
            insert acc;
            teammemb.Active__c = false;
            update teammemb;
            acc.Reassign_Account_Team__c = true;
            acc.Account_Region__c = 'Russia & Belarus';
            update acc;






        }

    }
    /*static testMethod void validateContractMembershipsOnAccountTestMethod(){
           User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(u1){
          
          TriggerCustomSetting__c triggerCus = TriggerCustomSetting__c.getOrgDefaults();
        
        if(triggerCus == null || triggerCus.Id == null ){
            triggerCus = TestDataFactory.createTriggerCustomSetting();
        }
        //creating account record
          Account acc = new Account();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'EUR';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'Germany';
        insert acc;
       Contact cont = TestDataFactory.createContact(acc.id);
      Id conRecordTypeId = Schema.SObjectType.contract.getRecordTypeInfosByDeveloperName().get('EUR_Contract').getRecordTypeId();
        contract con = new Contract();
        con.RecordTypeId = conRecordTypeId;
        con.AccountID = acc.id;
        con.Contract_Contact__c = cont.id;
        con.Status = 'Draft';
        con.ContractTerm = 12;
        //con.Contract_Type__c = 'Purchase Agreement';
        con.Auto_renewal__c = 'No';
        insert con;
        
       Indirect_Contract__c conMem = new Indirect_Contract__c();
        conMem.Contract__c = con.id;
        conMem.Account__c  = acc.id;
        conMem.Contract_Commitment__c = 'Commited';
        conMem.Contract_Commitment__c = 'Active';
        insert conMem;
       Account conAcc = [Select Id, SYS_Count_of_Contract_Membership__c from Account where Name = 'Test Account' limit 1];
         
        system.debug('Test SYS_Count_of_Contract_Membership__c' + conAcc.SYS_Count_of_Contract_Membership__c);
        try{
            delete conAcc;
        }catch (exception e){
           Boolean expectedExceptionThrown =  e.getMessage().contains('Label.Cant_Delete_Or_Merge_Account') ? true : false;
           System.AssertEquals(expectedExceptionThrown, false);
            }
         
            
        }
      
    }*/

    static testMethod void validateAccountMerge() {

        Account usaAccount1 = new Account(Name = 'Test Account 1');
        Id AccountRecordTypeId1 = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
        usaAccount1.RecordTypeId = AccountRecordTypeId1;
        usaAccount1.Billingstreet = 'test';
        usaAccount1.Billingcity = 'test';
        usaAccount1.BillingPostalCode = '52435';
        usaAccount1.BillingState = 'test';
        usaAccount1.BillingCountry = 'USA';
        usaAccount1.Geography__c = 'USA';
        insert usaAccount1;

        Account usaAccount2 = new Account(Name = 'Test Account 2');
        Id AccountRecordTypeId2 = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
        usaAccount2.RecordTypeId = AccountRecordTypeId2;
        usaAccount2.Billingstreet = 'test';
        usaAccount2.Billingcity = 'test';
        usaAccount2.BillingPostalCode = '52435';
        usaAccount2.BillingState = 'test';
        usaAccount2.BillingCountry = 'USA';
        usaAccount2.Geography__c = 'USA';
        insert usaAccount2;
        
        Account accountNoGeo = new Account(Name = 'accountNoGeo');
        Id accountrecordIdnongeo = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
        accountNoGeo.RecordTypeId = accountrecordIdnongeo;
        accountNoGeo.Billingstreet = 'test';
        accountNoGeo.Billingcity = 'test';
        accountNoGeo.BillingPostalCode = '52435';
        accountNoGeo.BillingState = 'test';
        accountNoGeo.BillingCountry = 'USA';
        accountNoGeo.Geography__c = '';
        insert accountNoGeo;

        String account2Id = String.valueOf([SELECT Id, Name FROM Account WHERE Name = 'Test Account 2'
            LIMIT 1
        ][0].id);

        Account usaAccount3 = new Account(Name = 'Test Account 3');
        Id AccountRecordTypeId3 = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
        usaAccount3.RecordTypeId = AccountRecordTypeId3;
        usaAccount3.Billingstreet = 'test';
        usaAccount3.Billingcity = 'test';
        usaAccount3.BillingPostalCode = '52435';
        usaAccount3.BillingState = 'test';
        usaAccount3.BillingCountry = 'USA';
        usaAccount3.Geography__c = 'USA';
        insert usaAccount3;

        String account3Id = String.valueOf([SELECT Id, Name FROM Account WHERE Name = 'Test Account 3'
            LIMIT 1
        ][0].id);

        System.debug('***Master account*** ' + usaAccount1);

        List < Account > childAccounts = new List < Account > {
            usaAccount2,
            usaAccount3
        };
        System.debug('***Duplicated accounts*** ' + childAccounts);

        Test.startTest();

        Database.MergeResult[] results = Database.merge(usaAccount1, childAccounts, true);
        Test.stopTest();
        // verify Merged Account IDs field is populated with merged account ids 
        // for (Database.SaveResult sr : srList) {
        // Database.MergeResult s = results[0];
        List < Id > mergedIds = new List < Id > ();
        Id mergedAccountId;
        for (Database.MergeResult dm: results) {
            mergedIds.addAll(dm.getMergedRecordIds());
            mergedAccountId = dm.getId();
        }

        // setup comparison between the Ids inserted into Merged_Account_IDs__c field and those retrieved by Database.MergeResult
        Account mergedAccount = [SELECT Id, Merged_Account_IDs__c FROM Account WHERE Id =: mergedAccountId LIMIT 1][0];
        List < String > mergedAccountIds = new List < String > ();
        mergedAccountIds = mergedAccount.Merged_Account_IDs__c.split(',');

        for (Id i: mergedIds) {
            for (String s: mergedAccountIds) {
                //System.Assert(mergedIds.contains(s));
                break;
            }
        }
    }

    static testMethod void validateCleanString() {
        AccountTriggerHandler a = new AccountTriggerHandler(); 
        a.cleanString('test');
    }

    static testMethod void add_trTest(){
        
        CS_Account_Assignment__c c3 = new CS_Account_Assignment__c();
        c3.Name = 'ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Type__c = 'TR';
        c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
        c3.Assign__c = true;
        c3.Team_Role_Name__c = 'ID - Technical Consultant';
        c3.Value__c = 'On';
        insert c3;

        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
            zip_code_mapping.Name = 'ZIP-99999';
            zip_code_mapping.Zip_Code__c = '99999';
            zip_code_mapping.State__c = 'CO';
            zip_code_mapping.City__c = 'Westminster';
            zip_code_mapping.Time_Zone__c = 'Mountain';
            zip_code_mapping.Sales_Organization__c = '1087';
            zip_code_mapping.ID_Sales_Territory__c = 'Bihar';
            zip_code_mapping.ID_Technical_Consultant__c = UserInfo.getUserId();
            insert zip_code_mapping;


        Account_Team_Assignment ac= new Account_Team_Assignment();
        ac.my_zip_map.put('123',new List<Zip_Code_Mapping__c>{zip_code_mapping} );
        ac.user_status_map.put(UserInfo.getUserId(),true);
        ac.add_tr('0017h000018nor4AAA','123',c3.Name,'1087');
        ac.add_etr('0017h000018nor4AAA','123',c3.Name,'1087','Bihar');
        Account_Team_Assignment.testCoverage();
    }
    
    static testMethod void testWellnessCheckUpdate() {
        List<Account> newAccounts = new List<Account>();
        Map<ID, Account> oldAccountMap = new Map<ID, Account>();
        
        Account acc = new Account(
            Name = 'Testing',
            Account_Type__c = 'GPO',
            BillingPostalCode = '12345',
            ShippingPostalCode = '12345',
            BillingCountry = 'Zimbabwe',
            Geography__c = 'AFR',
            Reassign_Account_Team__c = true
        );
        insert acc;
        Account oldAcc = acc.clone();
        oldAccountMap.put(acc.Id, oldAcc);
        newAccounts.add(acc);
        Test.startTest();
        
        Account_Team_Reassignment_2Handler ac= new Account_Team_Reassignment_2Handler();
        ac.Wellness_Check_Update(newAccounts, oldAccountMap);
        Test.stopTest();

    }

}