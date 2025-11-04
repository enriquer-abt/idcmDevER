@isTest
public class ContentDocumentLinkHandlerTest{
    @testSetup
    public static void testSetup(){
        Id customerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.BillingPostalCode = '43245';
        acc.Geography__c = 'JPN';
        acc.BillingCity = 'Test City';
        acc.BillingStreet = 'Test State';
        acc.BillingState = 'Test State';
        acc.BillingCountry = 'JPN';
        acc.BillingPostalCode = '200001';
        acc.RecordTypeId = customerAccountId;
        insert acc;
    
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        opp.Name = 'Walgreens ID Now';
        update opp;
        
        Id cvsIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity cvsOpp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
        cvsOpp.Name = 'CVS ID Now';
        update cvsOpp;
    }
    
    static testMethod void validateUpdateRelatedOpportunity(){
         ContentVersion contentVersion_1 = new ContentVersion(
          Title = 'blue sheet',
          VersionData = Blob.valueOf('Test Content'),
          PathOnClient = 'Blue.jpg',
          IsMajorVersion = true
        );
        insert contentVersion_1;
        
        ContentVersion notBlue = new ContentVersion(
          Title = 'red sheet',
          VersionData = Blob.valueOf('Test'),
          PathOnClient = 'red.jpg',
          IsMajorVersion = false
        );
        insert notBlue;
         
        ContentVersion contentVersion_2 = [SELECT Id, Title, ContentDocumentId 
                            FROM ContentVersion WHERE Id = :contentVersion_1.Id LIMIT 1]; 
        
        ContentVersion cvNotBlue = [SELECT Id, Title, ContentDocumentId 
                            FROM ContentVersion WHERE Id = :notBlue.Id LIMIT 1]; 
         
         ContentDocumentLink cdl =new ContentDocumentLink();
         cdl.LinkedEntityId = [SELECT Id, Name FROM Opportunity WHERE Name = 'Walgreens ID Now' LIMIT 1][0].Id;
         cdl.Visibility = 'AllUsers'; 
         cdl.ContentDocumentId = contentVersion_2.contentdocumentid;
         insert cdl;
        
         ContentDocumentLink cd2 =new ContentDocumentLink();
         cd2.LinkedEntityId = [SELECT Id, Name FROM Opportunity WHERE Name = 'CVS ID Now' LIMIT 1][0].Id;
         cd2.Visibility = 'AllUsers'; 
         cd2.ContentDocumentId = cvNotBlue.contentdocumentid;
         insert cd2;
         
         Opportunity blueOpp = [SELECT Id, Name, Blue_Sheet_Attached__c FROM Opportunity WHERE Name = 'Walgreens ID Now' LIMIT 1][0];
         System.assertEquals(blueOpp.Blue_Sheet_Attached__c, true);
        
         Opportunity redOpp = [SELECT Id, Name, Blue_Sheet_Attached__c FROM Opportunity WHERE Name = 'CVS ID Now' LIMIT 1][0];
         System.assertEquals(redOpp.Blue_Sheet_Attached__c, false);
        
    }
}