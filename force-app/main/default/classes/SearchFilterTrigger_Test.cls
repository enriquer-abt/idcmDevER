@isTest
public class SearchFilterTrigger_Test {
// This is a utility method to create a test SBQQ__SearchFilter__c record.
    private static SBQQ__SearchFilter__c createTestSearchFilter() {
        // Initialize your SBQQ__SearchFilter__c object and set the necessary fields.
        SBQQ__SearchFilter__c searchFilter = new SBQQ__SearchFilter__c();
        
        // Set the required field SBQQ__DisplayOrder__c
        searchFilter.SBQQ__DisplayOrder__c = 1; // Adjust this value as needed for your test

        // Set any other fields as necessary for your specific object
        // Example: searchFilter.SomeOtherField__c = 'Some Value';

        return searchFilter;
    }

    // Test the 'before insert' context
    @isTest
    private static void testBeforeInsert() {
        SBQQ__SearchFilter__c searchFilter = createTestSearchFilter();

        // Perform the test in a 'test start'-'test stop' block
        Test.startTest();
        insert searchFilter;
        Test.stopTest();

        // You can add your assertions here
        // Example: System.assertEquals(expectedValue, actualValue, 'Message if test fails');
    }

    // Test the 'after insert' context
    @isTest
    private static void testAfterInsert() {
        SBQQ__SearchFilter__c searchFilter = createTestSearchFilter();

        // Since the trigger calls UpdateGearsetExternalIdHandler.updateGearSetExternalId(),
        // you might need to set up test data or mock objects for this method to function correctly.

        Test.startTest();
        insert searchFilter;
        Test.stopTest();

        // Assertions go here. You might want to verify that the updateGearSetExternalId method
        // was called correctly, and that it had the desired effects on your data.
        // Example: System.assertEquals(expectedValue, actualValue, 'Message if test fails');
    }
}