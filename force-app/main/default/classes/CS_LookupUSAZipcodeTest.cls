/*
* Class Name:CS_LookupUSAZipcodeTest
* Description: CS_LookupUSAZipcode is a test class for CS_LookupUSAZipcode.
* Created By: Geetha Katta
* Created Date: 11/15/2020
* Modified By : 
* Modified Date 
* User Story Number/s : ARID-4543
*/
@IsTest
public class CS_LookupUSAZipcodeTest {
    public static testMethod void testLookupUSAZipCode(){
     TriggerCustomSetting__c tcs = TestDataFactory.createTriggerCustomSetting();
       User u = TestDataFactory.createTestUser1();
       User u1 = TestDataFactory.createTestUser2(u.Id);
       Zip_Code_Mapping__c zipUSA = TestDataFactory.createZipCodeUSA(u.id);
        
         //Test Pageref setup
       PageReference pageRef = Page.SearchUSAZipCode;
         Test.setCurrentPage(pageRef);
         //Test controller
         test.starttest();
     
     CS_LookupUSAZipcode lookupUSAZipcodecontroller =new CS_LookupUSAZipcode();
        string searchZipCode = '55311';
       string strTitle =zipUSA.ID_HOS_AE__c;
        string strEmail =ZipUSA.ID_HOS_AE__r.Email;
        String strPhone =zipUSA.ID_HOS_AE__r.Phone;
        String strSAPNum =zipUSA.ID_HOS_AE__r.SAP_Number__c;
        String strManagerEmail=zipUSA.ID_HOS_AE__r.Manager.Email;
         String strManagerPhone=zipUSA.ID_HOS_AE__r.Manager.Phone;
        lookupUSAZipcodecontroller.searchZipCode = '55311';
        lookupUSAZipcodecontroller.getZipcode();
       lookupUSAZipcodecontroller.currentZipcode();
       PageReference objPageRef =lookupUSAZipcodecontroller.reset();
       CS_LookupUSAZipcode.ZIPCodeWrapper testZipWrapper =new CS_LookupUSAZipcode.ZIPCodeWrapper(strTitle, strEmail, strPhone,strSAPNum, strManagerEmail,strManagerPhone);
      test.stoptest();
          }

}