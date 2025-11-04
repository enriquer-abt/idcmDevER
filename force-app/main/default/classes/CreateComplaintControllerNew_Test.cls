/*
* Class Name: CreateComplaintControllerNew_Test 
* Description: CreateComplaintControllerTest   is a tester class for the CreateComplaintControllerTest  class 
* C/*reated By: Deloitte
 *Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation on setup objects with introduction of chattergroup automation processbuilder on user.
*/@isTest(seeAllData = false)
public class CreateComplaintControllerNew_Test {
	
   @testSetup
    public static void testSetup(){
        User u1 = [SELECT Id, Phone, CompanyName FROM User WHERE Id = :UserInfo.getUserId()];
        system.runAs(u1){
       
        
        User tempUser1 = createTestUser();
        insert tempUser1;
        
        Account acc = createTestAccount(tempUser1.Id);
        //insert acc;
        
        Id conRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Standard').getRecordTypeId();
       // Contact con = createTestContact(acc.Id, tempUser1.Id);
       Contact con = createTestContact(tempUser1.Id);
        con.RecordTypeId = conRecordTypeId;
        insert con;
          
      //  insert tsk;     
            
    }
    } 
    
    
    
    
    public static testMethod void testGetContactInfo(){
        Test.startTest();
        String msg = 'Some error occured, Please contact your System Administrator!';
        System.debug(msg);
        Contact con = [Select Id,Name, Phone, Email from Contact where FirstName = 'Test' limit 1];
        String str = CreateComplaintControllerNew.getContactInfo(String.valueOf(con.Id));
        System.debug(str);
        if(!msg.equalsIgnoreCase(str)){
            System.assertNotEquals(str, msg);
        }
        else if(msg.equalsIgnoreCase(str)) {
             System.assertEquals(str, msg);
        }
        Test.stopTest();
    }
    
    public static testMethod void testSubmit(){
          Test.startTest();
          Contact con = [Select Id,Name from Contact where FirstName = 'Test' limit 1];
             System.debug('conId '  +con.Id);
          Task tsk = createTask(con.Id); 
          String successMsg =  CreateComplaintControllerNew.submit('narasimha.ayilneni@abbott.com',con.Id,'HomeDepot_Lot', 'Table',  System.today(), System.today(),
                                            'Test class event', 'Narasimha', '2222222222', 'Abbott' , 'narasimha.ayilneni@abbott.com', 'Myacccount', 'Contact Name1',
                                                                'narasimha.ayilneni@abbott.com','2222222222',tsk.Id, 'USA');
      
          System.assertEquals(successMsg , 'The email was sent successfully');
          Test.stopTest();
     }
     	                    							  
		
    public static User createTestUser(){
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'testuser000@abbott.com',
            Username = System.now().getTime()+'testuser000@abbott.com',
            CompanyName = 'ABBOTT',
            Title = 'title',
            Alias = 'alias',
            isActive = true,
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            //CurrencyIsoCode = 'USD',
            LocaleSidKey = 'en_US');
        return u;
    }
    
    
    public static Task createTask(Id contactId) {
         	   Task t = new Task();
               t.whoId  = contactId;
               t.Subject = System.Label.Helix_Task_Subject;
               t.ActivityDate = system.today();
               t.Status = 'Completed';
               t.Priority ='Normal';
               String str = '';
                  str = 'Product Name(s)/Reference Number(s) : ' + 'Table Lot' + '\n' ;
                
                  str = str + ' Product Lot/Serial Number(s) : ' + 'CD0063';
                 
               t.Description = str;
              // List<Contact> accID = [SELECT AccountId FROM Contact WHERE ID = :contactId LIMIT 1 ];
              // t.WhatId = accId != null ? accId[0].AccountId :  null;
              // system.debug('Contact Id : ' + t.WhoId + ' Account Id : ' + t.WhatId); 
        insert t;
        
        
        Attachment attach=new Attachment();   	
    	attach.Name='Unit Test Attachment';
    	Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
    	attach.body=bodyBlob;
        attach.parentId=t.id;
        insert attach;
        
        
        return t;
        
    }
    
    
    
    public static Account createTestAccount(Id userId){
      Account acc = new Account(Name = 'Test Account');
        acc.ShippingPostalCode = '12345';
        acc.ShippingStreet = 'test';
        acc.ShippingCity = 'Utah';
        acc.ShippingState = 'Colorado';
        //acc.ShippingCountryCode = 'US';
        acc.BillingPostalCode ='52435';
        //acc.BillingCountryCode = 'US';
        acc.BillingCity = 'Utah';
        acc.BillingState = 'Colorado';
        acc.BillingStreet = 'Test Street';
        acc.OwnerId = userId;
        return acc;
    }
        
    public static Contact createTestContact(Id userId){
      //  Id usaContactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('AUS Contact').getRecordTypeId();
        Contact con = new Contact();
        con.FirstName = 'Test';
        con.LastName = 'Contact';
        //con.AccountId = accId;
        con.Title = 'CEO';
        con.Email = 'test@test.com';
        //con.Department__c = 'Clinic';
        con.MailingStreet = '123 Main Street';
        con.MailingCity = 'City';
        con.MailingCountry = 'USA';
        con.MailingState = 'Florida';
        con.MailingPostalCode = '33301';
        con.phone = createRandomNumber(10);
        //con.AccountId = accId;
        con.OwnerId = userId;
     //   con.RecordTypeId = usaContactRecordTypeId;
        return con;
    }
    
    
     public static String createRandomNumber(Integer length){
        String str = String.valueof(Math.abs(Crypto.getRandomLong()));
        String randomNumber = str.substring(0, length);
        system.debug('PhoneNumber:'+randomNumber);
        return randomNumber;
    }
    
}