global class Mass_Realign_Account_Team implements Database.Batchable<sObject>,Database.Stateful{
    //Batch Process Class to realign account teams
    String query = '';
    global Boolean sendemail = true;
    global Boolean isUpdate = true;
    static Integer MAX_ROWS_PER_SELECT = 1000; // Lists can store a max of 1000 objects 
    
    //method to allow for execution from the User Interface
    webservice static void mass_realign_at(){
        Mass_Realign_Account_Team mrat = new Mass_Realign_Account_Team();
        //Account query
        //Define a set of Account RT Ids to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_rts = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_RECORD_TYPES');
        System.debug('@@cs_acct_rts'+cs_acct_rts);
        String rt = cs_acct_rts.Value__c;
        String sq = '(';
        String[] rts = rt.split(':',0);
        system.debug('ER- rts: '+rts);   
        
        //Define a set of Geography Values to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_geography = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_GEOGRAPHY');
        String[]  geographyList = cs_acct_geography.Value__c.split(':',0);
        system.debug('>>> geographyList.... '+geographyList);
        
        for(integer i=0;i<geographyList.size();i++){
            if(i ==  geographyList.size()-1){
                sq += 'Geography__c = \'' + geographyList[i] + '\')' ;    
            }
            else{
                sq += 'Geography__c = \'' + geographyList[i] + '\' OR ' ;    
            }
        }
        system.debug('ER- sub_query :'+sq);     
        mrat.query = 'SELECT id, RecordTypeId, Account_Type__c, BillingPostalCode, BillingCountry, Geography__c FROM ';
        mrat.query += 'Account WHERE BillingPostalCode != \'\' AND ';
        mrat.query += sq + ' AND '; 
        mrat.query += 'Account_Type__c!=\'GPO\' AND Account_Type__c!=\'IDN\' AND ';
        mrat.query += 'Account_Type__c != null AND BillingCountry !=null AND ';
        mrat.query += 'Lock_Account_Team__c = false AND ';
        mrat.query += '(BillingCountry=\'USA\' OR BillingCountry=\'US\' OR BillingCountry=\'United States\') ';
        //mrat.query += 'ORDER by LastModifiedDate asc'; 
        system.debug('ER- mrat.query: '+mrat.query);
        
        //mrat.query = 'SELECT id, RecordTypeId, Account_Type__c, BillingPostalCode, BillingCountry FROM Account WHERE BillingPostalCode != \'\' AND (RecordTypeId =\'012Q00000008ZBnIAM\' OR RecordTypeId = \'012700000001VNjAAM\') AND Account_Type__c!=\'GPO\' AND Account_Type__c!=\'IDN\' AND Account_Type__c != null AND BillingCountry !=null AND (BillingCountry=\'USA\' OR BillingCountry=\'US\' OR BillingCountry=\'United States\') ORDER by LastModifiedDate asc'; 
        ID processid = Database.executeBatch(mrat,100);
    }
    
    //batch interface
    //start
    global database.querylocator start(Database.BatchableContext BC){
        System.debug('Start');
        return Database.getQueryLocator(query);
    }
    
    //execute
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        System.debug('ER- Execute');
        System.debug('ER- scope: '+scope);
        System.debug('ER- scope size: '+scope.size());
        
        Set<Id> my_acct_ids = new Set<Id>();
        If(scope!=null){
            List<Account> my_accts = new List<Account>();
            my_accts = (List<Account>)scope;
            for(Account a:my_accts){
                my_acct_ids.add(a.id);
            }
            system.debug('ER- my_acct_ids: '+my_acct_ids);
            system.debug('ER- my_acct_ids size: '+my_acct_ids.size());
            Account_Team_Assignment ata = new Account_Team_Assignment();
            ata.Account_Reassignment(my_acct_ids,isUpdate);
            
        }
    }
    
    //finish
    global void finish(Database.BatchableContext BC){
        system.debug('Sendemail= '+sendemail);  
        if(sendemail == true){
        //send email
        // Get the ID of the AsyncApexJob representing this batch job
        // from Database.BatchableContext.
        // Query the AsyncApexJob object to retrieve the current job's information.
        AsyncApexJob a = [Select Id, Status, NumberOfErrors, JobItemsProcessed,
        TotalJobItems, CreatedBy.Email from AsyncApexJob where Id =:BC.getJobId()];
        // Send an email to the Apex job's submitter notifying of job completion.
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {a.CreatedBy.Email};
        mail.setToAddresses(toAddresses);
        mail.setSubject('Account Team Realignment ' + a.Status);
        mail.setPlainTextBody
        ('The batch Apex job processed ' + a.TotalJobItems +
        ' batches with '+ a.NumberOfErrors + ' failures.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
      }
        
    }
    // ARID-4770 - Commenting the test method inside original class as the actual test method for the class already exists.
    /*public static testmethod void test_mrat(){
        @isTest
        Test.startTest();
        Mass_Realign_Account_Team mrat = new Mass_Realign_Account_Team();
        //Account query
        //Define a set of Account RT Ids to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_rts = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_RECORD_TYPES');
        String rt = cs_acct_rts.Value__c;
        String sq = '(';
        String[] rts = rt.split(':',0);
        system.debug('ER- rts: '+rts);   

        CS_Account_Assignment__c cs_acct_geography = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_GEOGRAPHY');
        String[]  geographyList = cs_acct_geography.Value__c.split(':',0);
        
        for(integer i=0;i<geographyList.size();i++){
            if(i ==  geographyList.size()-1){
                sq += 'Geography__c = \'' + geographyList[i] + '\')' ;    
            }
            else{
                sq += 'Geography__c = \'' + geographyList[i] + '\' OR ' ;    
            }
        }
        system.debug('ER- sub_query :'+sq);     
        mrat.query = 'SELECT id, RecordTypeId, Account_Type__c, BillingPostalCode, BillingCountry FROM ';
        mrat.query += 'Account WHERE BillingPostalCode != \'\' AND ';
        mrat.query += sq + ' AND '; 
        mrat.query += 'Account_Type__c!=\'GPO\' AND Account_Type__c!=\'IDN\' AND ';
        mrat.query += 'Account_Type__c != null AND BillingCountry !=null AND ';
        mrat.query += '(BillingCountry=\'USA\' OR BillingCountry=\'US\' OR BillingCountry=\'United States\') ';
        mrat.query += 'LIMIT 200'; 
        system.debug('ER- mrat.query: '+mrat.query);
        
        
        //mrat.query = 'SELECT id, RecordTypeId, Account_Type__c, BillingPostalCode, BillingCountry FROM Account WHERE BillingPostalCode != \'\' AND (RecordTypeId =\'012Q00000008ZBnIAM\' OR RecordTypeId = \'012700000001VNjAAM\') AND Account_Type__c!=\'GPO\' AND Account_Type__c!=\'IDN\' AND Account_Type__c != null AND BillingCountry !=null AND (BillingCountry=\'USA\' OR BillingCountry=\'US\' OR BillingCountry=\'United States\') LIMIT 200'; 
        ID processid = Database.executeBatch(mrat);
                
        Test.stopTest();
    }*/
    
}