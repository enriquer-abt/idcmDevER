/**
* Name : SFDC_FAQCtrl_Test 
* Description: This is test class for SFDC_FAQCtrl
* 
* @AUTHOR      :  Amarender Pasham
* @DATE 		 :		18th July 2019 
*/
@isTest
public class SFDC_FAQCtrl_Test {
    /*
     * Method Name : testFetchFAQLinks
     * Main Class Method Name : fetchFAQLinks
     * Description : To complete code coverage for the main class method
     * */
	 static testMethod void testFetchFAQLinks(){
        Test.startTest();
        SFDC_FAQCtrl sfdcCtrl	=	new SFDC_FAQCtrl();
        SFDC_FAQCtrl.fetchFAQLinks();
        Test.stopTest();
    }
    
}