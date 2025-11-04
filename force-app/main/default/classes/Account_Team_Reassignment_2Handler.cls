/*
* Class Name        : AccountTriggerHandler
* Description       : Trigger Handler for Account Object.
* Created By        : Swathi
* Created Date      : April 10, 2019
* History Version   : Created
*/
public class Account_Team_Reassignment_2Handler{
    
    /*******************************************************************************************************
    * @description : After update Method
    * @param       : null
    * @return      : void
    * 
    */
    /*
    public override void afterUpdate(){
        System.debug('afterupdate');
      // Trigger to create the account team associated to an account
    // based on the Zip Mapping table.
    // The trigger determines what accounts need to be processed by the Account
    // Team Assignment logic and passes the account IDs to a class.
        
    
    //Define the set of Acct Ids to process
    Set<Id> my_acct_id_set = new Set<Id>();
    Account[] my_accounts_to_update = new Account[]{};
    
    //Define if the trigger is on/off
    CS_Account_Assignment__c cs_acct_on_off = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF');
    //System.debug('ER- cs_acct_on_off: '+cs_acct_on_off); 
    Boolean test_flag = false; //flag used for unit coverage test
    CS_Account_Assignment__c cs_acct_on_off_testing = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF_TESTING');
    if(cs_acct_on_off_testing.Value__c=='On'){
        test_flag = true;
    }
    //Define a set of Account RT Ids to process throught the Account Team Assignment
    CS_Account_Assignment__c cs_acct_rts = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_RECORD_TYPES');
    String rt = cs_acct_rts.Value__c;
    String[] rts = rt.split(':',0);
    system.debug('ER- rts: '+rts);
    
    //Define a set of Geography Values to process throught the Account Team Assignment
    CS_Account_Assignment__c cs_acct_geography = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_GEOGRAPHY');
    String[]  geographyList = cs_acct_geography.Value__c.split(':',0);
    system.debug('>>> geographyList.... '+geographyList);

    //Define the set of account types to be excluded from the Account team Assingment
    CS_Account_Assignment__c cs_acct_type_exc = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_ACCT_TYPE_EXC');
    String type_exc = cs_acct_type_exc.Value__c;
    //String[] type_excs = type_exc.split(':',0);
    if(String.isblank(type_exc)) type_exc='e:r'; //inert random values
    Set<string> type_excs = new Set<string>(type_exc.split(':',0));
    system.debug('ER- type_excs: '+type_excs);
        
        //If trigger is on, proceed
        
        if(cs_acct_on_off.Value__c == 'On' || test_flag){
            system.debug('ER- Trigger is ON');
            //Loop through Trigger to determine zip codes
            for(Account my_acct :(List<Account>)Trigger.new ){ 
                Boolean ok_rt = false;
                //Loop through the geography to determine if account should be processed
                for(string s: geographyList){
                    if(my_acct.Geography__c == s)
                        ok_rt = true;
                }
                if(Trigger.isUpdate && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 5 &&
                   ok_rt && !my_acct.Lock_Account_Team__c && 
                   (my_acct.Reassign_Account_Team__c==true || my_acct.BillingPostalCode!=((Account)trigger.oldmap.get(my_acct.id)).BillingPostalCode)){
                       //add account id to the set
                      System.debug('ifupdate condition');
                      
                       my_acct_id_set.Add(my_acct.Id);
                       //system.debug('ER- FIRED ON UPDATE');
                   }
            }
            //Pass Account ID set to class
            if(my_acct_id_set.size()>0){
                System.debug('morethan zero');
                //system.debug('ER- Size of Account ID Set: '+my_acct_id_set.size());
                Account_Team_Assignment ata = new Account_Team_Assignment();
                ata.Account_Reassignment(my_acct_id_set);
                //          Account_Team_Assignment.Account_Reassignment(my_acct_id_set);
            }
            
        }
        
        else{
            system.debug('ER- Trigger is OFF');     
        }
    }
    */
    
    public void usaAccountTeamAssignment(List<Account> newList, Map<Id,Account> oldMap, boolean isUpdate){
        
        //Define the set of Acct Ids to process
        Set<Id> my_acct_id_set = new Set<Id>();
        Account[] my_accounts_to_update = new Account[]{};
            
            //Define if the trigger is on/off
            CS_Account_Assignment__c cs_acct_on_off = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF');
        //System.debug('ER- cs_acct_on_off: '+cs_acct_on_off); 
        Boolean test_flag = false; //flag used for unit coverage test
        CS_Account_Assignment__c cs_acct_on_off_testing = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF_TESTING');
        if(cs_acct_on_off_testing.Value__c=='On'){
            test_flag = true;
        }
        //Define a set of Account RT Ids to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_rts = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_RECORD_TYPES');
        String rt = cs_acct_rts.Value__c;
        String[] rts = rt.split(':',0);
        system.debug('ER- rts: '+rts);
        
        //Define a set of Geography Values to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_geography = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_GEOGRAPHY');
        String[]  geographyList = cs_acct_geography.Value__c.split(':',0);
        system.debug('>>> geographyList insert.... '+geographyList);
          
        //Define a set of SalesOrg Values to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_Salesorg = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_SalesOrg');
        String[]  salesorglist =cs_acct_Salesorg.Value__c.split(':',0);
        system.debug('>>> geographyList insert.... '+geographyList);
       
        
        //Define the set of account types to be excluded from the Account team Assingment
        CS_Account_Assignment__c cs_acct_type_exc = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_ACCT_TYPE_EXC');
        String type_exc = cs_acct_type_exc.Value__c;
        //String[] type_excs = type_exc.split(':',0);
        if(String.isblank(type_exc)) type_exc='e:r'; //inert random values
        Set<string> type_excs = new Set<string>(type_exc.split(':',0));
        system.debug('ER- type_excs: '+type_excs);
        
        
        //If trigger is on, proceed
        if(cs_acct_on_off.Value__c == 'On' || test_flag){
            system.debug('ER- Trigger is ON');
            //Loop through Trigger to determine zip codes
            for(Account my_acct : newList){ 
                Boolean ok_rt = false;
                //Loop through the rts to determine if account rt should be processed
                for(string s: salesorglist){
                    if(my_acct.Sales_Organization__c == s)
                        ok_rt = true;
                }
                

                 
                
                if(!isUpdate && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 5&&
                   ok_rt &&   
                   !my_acct.Lock_Account_Team__c && my_acct.Sales_Organization__c == '1087'){
                       //add account id to the set
                       my_acct_id_set.Add(my_acct.Id);
                       //system.debug('ER- FIRED ON INSERT');
                   }
                if(!isUpdate && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 2&&
                   ok_rt &&   
                   !my_acct.Lock_Account_Team__c && (my_acct.Sales_Organization__c == '1027'|| my_acct.Sales_Organization__c == '1044' ||my_acct.Sales_Organization__c == '1048' || my_acct.Sales_Organization__c == '1049' ||my_acct.Sales_Organization__c == '1054' || my_acct.Sales_Organization__c == '1057' || my_acct.Sales_Organization__c == '1067' || my_acct.Sales_Organization__c == '1075')){
                       //add account id to the set
                       my_acct_id_set.Add(my_acct.Id); 
                       //system.debug('ER- FIRED ON INSERT');
                   }
                
                system.debug('>>> isUpdate.... '+isUpdate);
                system.debug('>>> !type_excs.contains(my_acct.Account_Type__c).... '+!type_excs.contains(my_acct.Account_Type__c));
                system.debug('>>> my_acct.BillingPostalCode.... '+my_acct.BillingPostalCode);
               // system.debug('>>> my_acct.BillingPostalCode.length().... '+my_acct.BillingPostalCode.length());
                system.debug('>>> ok_rt.... '+ok_rt);
                system.debug('>>> !my_acct.Lock_Account_Team__c.... '+!my_acct.Lock_Account_Team__c);
                system.debug('>>> my_acct.Reassign_Account_Team__c.... '+my_acct.Reassign_Account_Team__c);
                //system.debug('>>> oldMap.get(my_acct.id).BillingPostalCode.... '+oldMap.get(my_acct.id).BillingPostalCode);
                system.debug('salesorg'+my_acct.Sales_Organization__c);
                if(isUpdate && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 5 &&
                   ok_rt && !my_acct.Lock_Account_Team__c &&  my_acct.Sales_Organization__c == '1087' &&
                   (my_acct.Reassign_Account_Team__c==true || my_acct.BillingPostalCode != oldMap.get(my_acct.id).BillingPostalCode)){
                       //add account id to the set
                      System.debug('ifupdate condition');
                      
                       my_acct_id_set.Add(my_acct.Id);
                       //system.debug('ER- FIRED ON UPDATE');
                       
                       
                   }
                else  if(isUpdate && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 2 &&
                   ok_rt && ( my_acct.Reassign_Account_Team__c==true || my_acct.BillingPostalCode != oldMap.get(my_acct.id).BillingPostalCode || my_acct.Sales_Organization__c != oldMap.get(my_acct.id).Sales_Organization__c) && !my_acct.Lock_Account_Team__c && (my_acct.Sales_Organization__c == '1027'||my_acct.Sales_Organization__c == '1044' || my_acct.Sales_Organization__c == '1048' || my_acct.Sales_Organization__c == '1049' ||my_acct.Sales_Organization__c == '1054' || my_acct.Sales_Organization__c == '1057' || my_acct.Sales_Organization__c == '1067' || my_acct.Sales_Organization__c == '1075') ){
                       //add account id to the set
                      System.debug('ifupdate condition');
                       
                      
                       my_acct_id_set.Add(my_acct.Id);
                       //system.debug('ER- FIRED ON UPDATE');
                   }
                
            }
            //Pass Account ID set to class
            system.debug('### my_acct_id_set.size: '+my_acct_id_set.size());
            if(my_acct_id_set.size()>0 && ((isUpdate && !Account_Team_Assignment.eurLogicExecutedOnUpdate) || !isUpdate)){
                //system.debug('ER- Size of Account ID Set: '+my_acct_id_set.size());
                Account_Team_Assignment ata = new Account_Team_Assignment();
                ata.Account_Reassignment(my_acct_id_set,isUpdate);
                //          Account_Team_Assignment.Account_Reassignment(my_acct_id_set);
            }else{
                //system.debug('EAccount_Team_Reassignment_2HandlerR- NOTHING TO UPDATE');
            }
        }else{
            system.debug('ER- Trigger is OFF');     
        }
    }
    
    /*******************************************************************************************************
    * @description : After Insert Method
    * @param       : null
    * @return      : void
    * 
    */
    /*
    public override void afterInsert(){
        // Trigger to create the account team associated to an account
        // based on the Zip Mapping table.
        // The trigger determines what accounts need to be processed by the Account
        // Team Assignment logic and passes the account IDs to a class.
        
        
        //Define the set of Acct Ids to process
        Set<Id> my_acct_id_set = new Set<Id>();
        Account[] my_accounts_to_update = new Account[]{};
            
            //Define if the trigger is on/off
            CS_Account_Assignment__c cs_acct_on_off = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF');
        //System.debug('ER- cs_acct_on_off: '+cs_acct_on_off); 
        Boolean test_flag = false; //flag used for unit coverage test
        CS_Account_Assignment__c cs_acct_on_off_testing = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_ON_OFF_TESTING');
        if(cs_acct_on_off_testing.Value__c=='On'){
            test_flag = true;
        }
        //Define a set of Account RT Ids to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_rts = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_RECORD_TYPES');
        String rt = cs_acct_rts.Value__c;
        String[] rts = rt.split(':',0);
        system.debug('ER- rts: '+rts);
        
        //Define a set of Geography Values to process throught the Account Team Assignment
        CS_Account_Assignment__c cs_acct_geography = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_GEOGRAPHY');
        String[]  geographyList = cs_acct_geography.Value__c.split(':',0);
        system.debug('>>> geographyList insert.... '+geographyList);
        
        //Define the set of account types to be excluded from the Account team Assingment
        CS_Account_Assignment__c cs_acct_type_exc = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_ACCT_TYPE_EXC');
        String type_exc = cs_acct_type_exc.Value__c;
        //String[] type_excs = type_exc.split(':',0);
        if(String.isblank(type_exc)) type_exc='e:r'; //inert random values
        Set<string> type_excs = new Set<string>(type_exc.split(':',0));
        system.debug('ER- type_excs: '+type_excs);
        
        //If trigger is on, proceed
        if(cs_acct_on_off.Value__c == 'On' || test_flag){
            system.debug('ER- Trigger is ON');
            //Loop through Trigger to determine zip codes
            for(Account my_acct : (List<Account>)Trigger.new){ 
                Boolean ok_rt = false;
                //Loop through the rts to determine if account rt should be processed
                for(string s: geographyList){
                    if(my_acct.Geography__c == s)
                        ok_rt = true;
                }
                
                if(Trigger.isInsert && !type_excs.contains(my_acct.Account_Type__c) && 
                   my_acct.BillingPostalCode !=null && my_acct.BillingPostalCode.length() >= 5&&
                   ok_rt &&   
                   !my_acct.Lock_Account_Team__c){
                       //add account id to the set
                       my_acct_id_set.Add(my_acct.Id);
                       //system.debug('ER- FIRED ON INSERT');
                   }
                
                
            }
            //Pass Account ID set to class
            if(my_acct_id_set.size()>0){
                //system.debug('ER- Size of Account ID Set: '+my_acct_id_set.size());
                Account_Team_Assignment ata = new Account_Team_Assignment();
                ata.Account_Reassignment(my_acct_id_set);
                //          Account_Team_Assignment.Account_Reassignment(my_acct_id_set);
            }else{
                //system.debug('ER- NOTHING TO UPDATE');
            }
        }else{
            system.debug('ER- Trigger is OFF');     
        }     
        
    }
    */
    
    /*******************************************************************************************************
    * @description : Wellness_Check_Update Method
    * @param       : null
    * @return      : void
    * 
    */
    public void Wellness_Check_Update(List<Account> accList, Map<ID, Account> oldAccountMap){
        
        List<Account> accToupdate = new List<Account>();
        EmailTemplate et=[Select id from EmailTemplate where name=:'Wellness Check Due Date'];
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();        
        for(Account acc : accList){
            if(acc.Geography__c == 'USA'){
            Account oldAcc = oldAccountMap.get(acc.Id);
            if(acc.ID_Key_Account_Tier__c != oldAcc.ID_Key_Account_Tier__c && acc.Wellness_Check_Count__c>0 && (acc.ID_Key_Account_Tier__c != NULL || acc.ID_Key_Account_Tier__c != '')){
                system.debug('inside if');
                system.debug('acc.ID_Key_Account_Tier__c'+acc.ID_Key_Account_Tier__c);
                if(acc.ID_Key_Account_Tier__c == 'Level 2 - 90 Day Checkups'){
                    system.debug('inside if acc.ID_Key_Account_Tier__c'+acc.ID_Key_Account_Tier__c);
                    acc.Next_Wellness_Check_Due__c = system.today().addDays(90);
                }
                    
                else
                    acc.Next_Wellness_Check_Due__c = system.today().addDays(45);
                accToupdate.add(acc);
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setReplyTo('sshandilya@deloitte.com');
                mail.setSaveAsActivity(false);
                mail.setTemplateId(et.Id);
                mail.setTargetObjectId(acc.OwnerId);
                mails.add(mail);
            }
            }
        }
        Messaging.sendEmail(mails);
    }
    
    //Geetha: Added for EU Acc Requirement ++
   
   //Geetha: Added for EU Acc Requirement --
}