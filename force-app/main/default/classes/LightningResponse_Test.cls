/**
* Name : LightningResponse_Test 
* Description: This is test class for LightningResponse
* 
* @AUTHOR      :  Amarender Pasham
* @DATE 		 :		18th July 2019 
*/
@isTest
public class LightningResponse_Test {
    
    static testMethod void testPut(){
        Test.startTest();
        LightningResponse lightningInstance	=	new LightningResponse();
        lightningInstance.bIsSuccess = true;
        lightningInstance.put('TestData',  null);
        Test.stopTest();
    }

}