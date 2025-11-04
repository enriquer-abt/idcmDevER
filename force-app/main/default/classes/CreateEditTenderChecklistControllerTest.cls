@isTest
public class CreateEditTenderChecklistControllerTest {
    public static testmethod void testFfetchRecordTypeValuesTest(){
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Account acc = TestDataFactory.createAccount();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        CreateEditTenderChecklistController.getChecklistItems(opp.Id);
    } 
}