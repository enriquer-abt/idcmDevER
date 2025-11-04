@isTest
public class Account_Team_Reassignment_2HandlerTest {
    @testSetup static void setup() {
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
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
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
        c2.Type__c = 'MAP';
        c2.Value__c='';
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
        c6.Name='ACCT_ASSIGNMENT_GEOGRAPHY';
        c6.Zip_Map_Field__c = 'n/a';
        c6.Type__c = 'Value';
        c6.Value__c= 'USA';
        insert c6;
       
        CS_Account_Assignment__c c10=new CS_Account_Assignment__c();
        c10.Name='ACCT_ASSIGNMENT_SalesOrg';
        c10.Zip_Map_Field__c = 'n/a';
        c10.Type__c = 'Value';
        c10.Value__c= '1087:1055:1044';
        insert c10;        
        
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
           zip_code_mapping.State__c='CO';
       zip_code_mapping.City__c='Westminster';
            zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
       
        
        //creating account data for updating
        Account acc= new Account();
        //acc.RecordTypeId='012180000000cVxAAI';
        acc.Name='Testing';
        acc.Account_Type__c='GPO';
        acc.BillingPostalCode='12345';
        acc.ShippingPostalCode='12345';
        acc.BillingCountry = 'US';
        acc.Geography__c = 'AFR';
        insert acc;
        
        Wellness_Check__c wellness = new Wellness_Check__c();
        wellness.Account__c = acc.Id;
        
        
        
    } 
    private static testmethod void afterInsertTest(){
        
        List<Account> listOfAccounts=new List<Account>();
                for(Integer i=1; i<6; i++) {
            Account a = new Account();
            //a.RecordTypeId='012180000000cVxAAI';
            a.Name='Test56'+i;
            a.Account_Type__c='GPO';
            a.Phone='123456789'+i;
            if(i==3) a.Lock_Account_Team__c=true;
            if(i<3) {
                a.BillingPostalCode='1234'+i;
                a.ShippingPostalCode='1234'+i;
            } else {
                a.BillingPostalCode='99999';
                a.ShippingPostalCode='99999';       
            }
            a.BillingCountry='Angola';
            
            listOfAccounts.add(a);
        }
        Test.startTest();
        insert listOfAccounts;
        Test.stopTest();
    }
    private static testmethod void afterUpdateTest(){
         Account existingacc=[select Id from Account where Name='Testing'];
        existingacc.BillingPostalCode='99999';
        existingacc.ShippingPostalCode='99999';
        existingacc.ID_Key_Account_Tier__c = 'Level 2 - 90 Day Checkups';
        Test.startTest();
        update existingacc;
        Test.stopTest();
    }
    
    private static testmethod void triggerHandlerTest(){
        TriggerHandler obj = new TriggerHandler();
        obj.setMaxLoopCount(5);
        obj.clearMaxLoopCount();
        TriggerHandler.bypass('obj');
        
        TriggerHandler.clearBypass('Test');
        Boolean bypassed = TriggerHandler.isBypassed('Test');
        TriggerHandler.clearAllBypasses();
        
        obj.beforeDelete();
        obj.afterInsert();
        obj.afterUpdate();
        obj.afterDelete();
        obj.afterUndelete();
        
        TriggerHandler.LoopCount innerClass = new TriggerHandler.LoopCount();
        Boolean incre = innerClass.increment();
        Boolean ex = innerClass.exceeded();
        Integer max = innerClass.getMax();
        Integer count = innerClass.getCount();
    }
}