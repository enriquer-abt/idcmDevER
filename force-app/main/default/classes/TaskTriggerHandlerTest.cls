/*
* Class Name        : TaskTriggerHandlerTest
* Description       : Test Class for TaskTriggerHandler.
* Created By        : Shivangi 
* Created Date      : July 01, 2019
* History Version   : Created
* Updated By   		: Mayur
* Updated Date   	: Feb 03,2020
*/

@isTest(seeAllData=false)
public class TaskTriggerHandlerTest {
    
    @testSetup
    public static void setUpMethod(){
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Value__c='';
        insert c2;
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Post_Call').getRecordTypeId();
        Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Pre_Call').getRecordTypeId();
        String account_prefix = Schema.SObjectType.Account.getKeyPrefix();
        String opp_prefix = Schema.SObjectType.Opportunity.getKeyPrefix();
        
        //creating account record
        Account acc = TestDataFactory.createAccount();
        
        //creating opportunity record
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Opportunity opp = TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId);
    }
    
    //creating task and event records for account
    public static testMethod void testMethod1(){
        Test.startTest();
        String account_prefix = Schema.SObjectType.Account.getKeyPrefix();
        Map<Id,Task> accMap = new Map<Id,Task>();
        
        Account acc = [Select Id,Name from Account where Name = 'Test Account' limit 1];
        
        //creating an event record
        Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Standard_Event').getRecordTypeId();
        Event e = new Event();
        e.WhatId=acc.id;
        e.StartDateTime=System.today();
        e.EndDateTime=System.today()+5;
        e.RecordTypeId = eventRTId;
        insert e;
        
        //creating a task record
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
        Task tsk = new Task();
        tsk.WhatId = acc.Id;
        tsk.Subject = 'Test Subject';
        tsk.Status = 'In Progress';
        tsk.RecordTypeId = taskRTId;
        insert tsk;
        
        Test.stopTest();
    }
    
    //creating task and event records for opportunity
    public static testMethod void testMethod2(){
        Test.startTest();
        String opp_prefix = Schema.SObjectType.Opportunity.getKeyPrefix();
        Map<Id,Task> oppMap = new Map<Id,Task>();
        
        Opportunity opp = [Select Id,Name from Opportunity where Name = 'Test Account' limit 1];
        
        //creating an event record 
        Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Standard_Event').getRecordTypeId();
        Event e = new Event();
        e.WhatId=opp.id;
        e.StartDateTime=System.today();
        e.EndDateTime=System.today()+5;
        e.RecordTypeId = eventRTId;
        insert e;
        
        //creating a task record
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
        Task tsk = new Task();
        tsk.WhatId = opp.Id;
        tsk.Subject = 'Test Subject';
        tsk.Status = 'In Progress';
        tsk.RecordTypeId = taskRTId;
        insert tsk;
        
        Test.stopTest();
    }
    
    public static testMethod void testMethod11(){
        Test.startTest();
        try{
            String account_prefix = Schema.SObjectType.Account.getKeyPrefix();
            Map<Id,Task> accMap = new Map<Id,Task>();
            
            Account acc = [Select Id,Name from Account where Name = 'Test Account' limit 1];
            
            //creating an event record
            Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Standard_Event').getRecordTypeId();
            
            //creating a task record
            Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
            Task tsk = new Task();
            tsk.WhatId = acc.Id;
            tsk.Subject = 'Test Subject';
            tsk.Status = 'In Progress';
            tsk.RecordTypeId = taskRTId;
            insert tsk;
        }catch(Exception err){
            System.debug('++++++++++ErrorMsg:'+err.getMessage());
        }
        
        Test.stopTest();
    }
    
    //creating task and event records for opportunity
    public static testMethod void testMethod12(){
        Test.startTest();
        try{
            String opp_prefix = Schema.SObjectType.Opportunity.getKeyPrefix();
            Map<Id,Task> oppMap = new Map<Id,Task>();
            
            Opportunity opp = [Select Id,Name from Opportunity where Name = 'Test Account' limit 1];
            
            //creating a task record
            Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
            Task tsk = new Task();
            tsk.WhatId = opp.Id;
            tsk.Subject = 'Test Subject';
            tsk.Status = 'In Progress';
            tsk.RecordTypeId = taskRTId;
            insert tsk;
        }catch(Exception err){
            System.debug('++++++++++ErrorMsg:'+err.getMessage());
        }
        
        Test.stopTest();
    }
    
    public static testMethod void testMethod3(){
        Test.startTest();
        try{
            List<Account> accList = new List<Account>();
            User user1 = SC_DataFactory.createTestUser();
            insert user1;
            
            Account acc = SC_DataFactory.createTestAccount(user1.Id);
            acc.Name = 'Test Account1';
            accList.add(acc);
            
            Account acc1 = SC_DataFactory.createTestAccount(user1.Id);
            acc1.Name = 'Test Account12';
            accList.add(acc1);
            
            Account acc2 = SC_DataFactory.createTestAccount(user1.Id);
            acc2.Name = 'Test Account13';
            accList.add(acc2);
            
            Account acc3 = SC_DataFactory.createTestAccount(user1.Id);
            acc3.Name = 'Test Account14';
            accList.add(acc3);
            
            Account acc4 = SC_DataFactory.createTestAccount(user1.Id);
            acc4.Name = 'Test Account14';
            accList.add(acc4);
            
            Account acc5 = SC_DataFactory.createTestAccount(user1.Id);
            acc5.Name = 'Test Account15';
            accList.add(acc5);
            
            Account acc6 = SC_DataFactory.createTestAccount(user1.Id);
            acc6.Name = 'Test Account16';
            accList.add(acc6);
            
            Account acc7 = SC_DataFactory.createTestAccount(user1.Id);
            acc7.Name = 'Test Account17';
            accList.add(acc7);
            
            Account acc8 = SC_DataFactory.createTestAccount(user1.Id);
            acc8.Name = 'Test Account18';
            accList.add(acc8);
            
            insert accList;
            
            Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Pre_Call').getRecordTypeId();
            Event e = new Event();
            e.WhatId=acc.id;
            e.StartDateTime=System.today();
            e.EndDateTime=System.today()+5;
            e.RecordTypeId = eventRTId;
            insert e;
            
            Event e1 = new Event();
            e1.WhatId=acc1.id;
            e1.StartDateTime=System.today();
            e1.EndDateTime=System.today()+5;
            e1.RecordTypeId = eventRTId;
            insert e1;
                    
            List<Task> taskList = new List<Task>();
            
            Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Post_Call').getRecordTypeId();
            Task tsk = new Task();
            tsk.WhatId = acc.Id;
            tsk.Subject = 'Test Subject';
            tsk.Status = 'In Progress';
            tsk.RecordTypeId = taskRTId;
            taskList.add(tsk);
            
            Task tsk1 = new Task();
            tsk1.WhatId = acc1.Id;
            tsk1.Subject = 'Test Subject';
            tsk1.Status = 'In Progress';
            tsk1.RecordTypeId = taskRTId;
            taskList.add(tsk1);
            
            Task tsk2 = new Task();
            tsk2.WhatId = acc2.Id;
            tsk2.Subject = 'Test Subject';
            tsk2.Status = 'In Progress';
            tsk2.RecordTypeId = taskRTId;
            taskList.add(tsk2);
            
            Task tsk3 = new Task();
            tsk3.WhatId = acc3.Id;
            tsk3.Subject = 'Test Subject';
            tsk3.Status = 'In Progress';
            tsk3.RecordTypeId = taskRTId;
            taskList.add(tsk3);
            
            insert taskList;
        }Catch(Exception err){
            System.debug('+++++++++++++++ErrorMsg:'+err.getMessage());
        }
        Test.stopTest();    
    }
    
    public static testMethod void testMethod4(){
        
    try {
        // Create test data
        User user1 = SC_DataFactory.createTestUser();
        insert user1;
        
        // Bulkify SOQL query
        Account acc = [SELECT Id, Name FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        Id eventRTId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('Pre_Call').getRecordTypeId();
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Post_Call').getRecordTypeId();
        Test.startTest();
        // Create Opportunities in bulk
        List<Opportunity> oppList = new List<Opportunity>();
        for (Integer i = 0; i < 8; i++) {
            oppList.add(TestDataFactory.createOpportunity(acc.Id, afrIdOppRecordTypeId));
        }
        insert oppList;
        Test.stopTest();  
        // Create Events and Tasks in bulk
        List<Event> eventList = new List<Event>();
        List<Task> taskList = new List<Task>();

        for (Opportunity opp : oppList) {
            eventList.add(new Event(
                WhatId = opp.Id,
                StartDateTime = System.today(),
                EndDateTime = System.today() + 5,
                RecordTypeId = eventRTId
            ));

            taskList.add(new Task(
                WhatId = opp.Id,
                Subject = 'Test Subject',
                Status = 'In Progress',
                RecordTypeId = taskRTId
            ));
        }

        insert eventList;
        insert taskList;
    } catch (Exception err) {
        System.debug('++++++++++++++++ErrorMsg:' + err.getMessage());
    }
    
    }
    
    //creating task and event records for account
    public static testMethod void validateDeleteTask(){
        Test.startTest();
        Map<Id,Task> accMap = new Map<Id,Task>();
        
        Account acc = [Select Id,Name from Account where Name = 'Test Account' limit 1];
        
        
        //creating a task record
        Id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
        Task tsk = new Task();
        tsk.WhatId = acc.Id;
        tsk.Subject = 'Test Subject';
        tsk.Status = 'In Progress';
        tsk.RecordTypeId = taskRTId;
        insert tsk;
        
        delete tsk;
        
        Test.stopTest();
    }
}