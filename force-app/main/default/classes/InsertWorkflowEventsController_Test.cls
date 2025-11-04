@istest
public class InsertWorkflowEventsController_Test {
    @testSetup
    public static void testSetUp(){
        Account acc = TestDataFactory.createAccount();
        Contact con = TestDataFactory.createContact(acc.Id);
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        opp.Primary_Contact__c = con.Id;
        Opportunity opp1 = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        opp.CurrencyIsoCode = 'EUR';
        Update opp;
    }
    
    public static testmethod void test_insertWorkFlowEvents(){
        
        List<Opportunity> oppList=[Select Id,StageName from Opportunity Limit 2];
        Test.startTest();
        DateTime currentDT = datetime.now();
        List<Event> eventToInsert = new List<Event>();
        Event evt = new Event(); 
        evt.ActivityDate = Date.today();// Date.today();//evt.ActivityDate ;
        evt.StartDateTime = Date.today();
        evt.EndDateTime = currentDT.addHours(1);
        evt.Subject = 'Test Event';
        eventToInsert.add(evt);
        Boolean eventsInserted = InsertWorkflowEventsController.insertWorkFlowEvents(oppList[0].Id, eventToInsert);
        System.assertEquals(eventsInserted,true);
            
            
        Test.stopTest();
    }
    
    public static testmethod void test_insertWorkFlowEventsException(){
        
        List<Opportunity> oppList=[Select Id,StageName from Opportunity Limit 2];
        Test.startTest();
        DateTime currentDT = datetime.now();
        List<Event> eventToInsert = new List<Event>();
        Event evt = new Event(); 
        evt.ActivityDate = Date.today();// Date.today();//evt.ActivityDate ;
        evt.StartDateTime = currentDT;
        evt.EndDateTime = currentDT.addHours(1);
        evt.Subject = 'Test Event';
        eventToInsert.add(evt);
        Boolean eventsInserted = InsertWorkflowEventsController.insertWorkFlowEvents(oppList[0].Id, eventToInsert);
        System.assertEquals(eventsInserted,false);    
        Test.stopTest();
    }

    
    private static User createUserWithProfile(String profileName) {
    Profile p = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];

    // Generate a unique username with a timestamp
    String uniqueUsername = 'test' + DateTime.now().getTime() + '_' + profileName.toLowerCase() + '@testorg.com';

        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = :profileName].Id,
            UserRoleId =[Select Id from UserRole WHERE Name ='System Administrator'].Id,
            LastName = 'last',
            Email = 'testuser000@abbott.com',
            Username = System.now().getTime()+'testuser000@abbott.com',
            CompanyName = 'ABBOTT',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');

    return u;
}


    @isTest static void testIsEURprofileTrue() {
        // Create test data - a profile with 'EUR' prefix and an associated user
        // Assume 'EUR Sales Profile' is a valid profile name in the org
        User testUser = createUserWithProfile('EUR Sales Support');
        insert testUser;

        // Run as the created user to simulate the profile check
        System.runAs(testUser) {
            Boolean result = InsertWorkflowEventsController.isEURprofile();
            // Assert that the method returns true for a user with 'EUR' profile
            System.assertEquals(true, result, 'The user should have a EUR profile.');
        }
    }

    @isTest static void testIsEURprofileFalse() {
        // Create test data - a profile without 'EUR' prefix and an associated user
        // Assume 'Standard User' is a valid profile name in the org
        User testUser = createUserWithProfile('Standard User');
        insert testUser;

        // Run as the created user to simulate the profile check
        System.runAs(testUser) {
            Boolean result = InsertWorkflowEventsController.isEURprofile();
            // Assert that the method returns false for a user without 'EUR' profile
            System.assertEquals(false, result, 'The user should not have a EUR profile.');
        }
    }
    
    @isTest static void testEventDetailsConstructor() {
        // Arrange
        // (not necessary for a constructor with no parameters)

        // Act
        InsertWorkflowEventsController.eventDetails details = new InsertWorkflowEventsController.eventDetails();

        // Assert
        // (since there's no logic in the constructor, there's nothing to assert)
        System.assertEquals(null, details.ActivityDate, 'ActivityDate should be null');
        System.assertEquals(null, details.Subject, 'Subject should be null');
        System.assertEquals(null, details.DurationInMinutes, 'DurationInMinutes should be null');
        System.assertEquals(null, details.eventWhatId, 'eventWhatId should be null');
        System.assertEquals(null, details.eventWhoId, 'eventWhoId should be null');
    }
}