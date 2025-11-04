/*
* Class Name        : RecordEditController_Test
* Description       : Test calss for RecordEditController
* Created By        : Deloitte Team 
* Created Date      : Sep 13th, 2019
* History Version   : Created
*/
@isTest
public class RecordEditController_Test {

    static testMethod void testMethod1(){
        Test.StartTest();
        TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
     		Account acc = TestDataFactory.createAccount();
        	acc.Geography__c= 'EUR';
        	Contact con = TestDataFactory.createContact(acc.id);
        
         case cs = new case();
        cs.accountid = acc.Id;
        cs.ContactId = con.id;
        cs.RecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Masterdata request – change in customer account (details)').getRecordTypeId();
        insert cs;
		
		//Object_Layout_Helper__mdt OLH = new Object_Layout_Helper__mdt();        
       // RecordEditController rcd = new RecordEditController();
        string str = RecordEditController.getLayoutFields(cs.id);
        List<FeildValueWrapper> lstFVW = new List<FeildValueWrapper>();
        FeildValueWrapper fvw = new  FeildValueWrapper();
        fvw.fieldLabel = 'City';
        fvw.fieldOrder = 'City__c';
        fvw.newValue= 'test';
        fvw.Order = '1';
        lstFVW.add(fvw);
        string wrapperString =  RecordEditController.updateRecord(System.JSON.serialize(lstFVW), cs.id) ;
        
        Test.stopTest();
    }
}