/*
* Class Name: SC_Utility_Test
* Description: Test Class for SC_Utility
* Created By: Mayur Jaiswal
* Last Modified Date: 01/20/2019
*/
@isTest(seeAllData=false)
public class SC_Utility_Test {
    
    @isTest
    public static void testMethod1(){
        SC_Utility.createErrorMessage(ApexPages.Severity.Warning,'No records found!');
        SC_Utility.currentUserProfile();
        SC_Utility.getSObjectFields('Opportunity');
    }
}