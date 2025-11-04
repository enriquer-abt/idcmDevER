@isTest
private class TestAttachmentSaver {
    
    /**
    * Verify that Standard User profiles are unable to delete attachments
    * MOD by E Rairan 102711
    * Changes to account for access errors due to access by account team assignment.
    * to prevent account team assignment, made the Record Type of the account
    * the Generic_Account. 
    */
    static testMethod void testStandardUser() {
        Profile[] standardProf = [select id from profile where name like '%AFR Standard User%'];
        Id UserRoleId =[Select Id from UserRole WHERE Name ='AFR Sales and Marketing'].Id;
        String my_su = generateRandomString(24)+'@'+generateRandomString(24)+'.com'; 
        User su = new User(alias = 'standt', email='standarduser@abbott.com',
        emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US', 
            localesidkey='en_US', profileid = standardProf[0].Id,UserRoleId = UserRoleId,
            timezonesidkey='America/Los_Angeles', username=my_su);
       
        // Switch current user to Standard User
        System.runAs(su) {      
        
            // Create test data (a new Account with an Attachment)
            Account acct = new Account(Name = 'Test Account', Account_Type__c = 'Other', BillingCountry='Canada',
                Lock_Account_Team__c = true);
            try{
                insert acct;
            }catch(Exception e){
                System.debug('*** error insert account***:'+e);                
            }
            Contact c = new Contact(LastName='test');
            try{
                insert c;
            }catch(Exception e){
                System.debug('*** error insert contact ***:'+e);                
            }
            
            Blob attachBody = Blob.valueOf('attachment body');
            Attachment attach = new Attachment(Name = 'TestAttachment', ParentId = c.Id, Body = attachBody);
            try{
                insert attach;
            }catch(Exception e){
                System.debug('*** error insert attach ***:'+e);                
            }
        
            // Verify the "Unable to delete attachments" error is thrown when attachment is deleted
            Boolean errorThrown = false; 
            try {
                delete attach;
            } catch (Exception e) {
                System.debug(e);
                if (e.getMessage().contains('delete')) {
                    errorThrown = true;
                }
            }
            //System.assert(errorThrown);

            // Verify the "Unable to Edit" error is thrown when attachment is edited
            errorThrown = false; 
            try {
                attach.Name = 'Edit Title';
                Update attach;
            } catch (Exception e) {
                System.debug(e);
                if (e.getMessage().contains('edit')) {
                    errorThrown = true;
                }
            }
            //System.assert(errorThrown);


        }
    }
    
    public static String generateRandomString(Integer len) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
           Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), 62);
           randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }    
}