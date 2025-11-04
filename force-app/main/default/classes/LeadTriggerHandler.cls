/*
* Class Name: LeadTriggerHandler
* Description: LeadTriggerHandler class is a helper class for Lead Trigger 
* Created By: Deloitte
* Created Date: 7/19/2019
* Modified By : 
* Modified Date : 
* User Story Number/s : 67
*/
public class LeadTriggerHandler extends TriggerHandler{
    
    public override void afterInsert(){
        system.debug('>>> after Insert... ');
        Lead_Assignment_2();
    }
    
    public override void afterUpdate(){
        Lead_Convert_Distributor_Association_2();
        Lead_RT_Mapping();
        Lead_Assignment_2();
    }
    
    public override void beforeInsert(){
        populateSalesOrganization();
    }
    
    public override void beforeUpdate(){
        populateSalesOrganization();
    }
    
    /*
    * @MethodComments
    * @MethodName: Lead_Convert_Distributor_Association_2
    * @MethodDescription: This method is called to Associate Distributor Rep and Dist. on Lead Convert
    * @MethodParam: No
    * @returnType: Void
    * @ARID-67
    */
    
    public void Lead_Convert_Distributor_Association_2(){
        
        //Define a set of Lead IDs to be used in AfterUpdate
        set<Id> my_lead_set = new set<Id>();
        map<Id, Lead> my_lead_map = new Map<Id, Lead>();
        
        //Define the set of Contact Ids to Query
        Set<Id> my_contact_set = new Set<Id>();
        
        //Define the set of account Ids of converted Leads to Query // mod 092208
        Set<Id> my_lead_account_id_set = new Set<Id>(); // mod 092208
        
        //Define the set of lead IDs that have duplicate account contact role
        Set<Id> my_existing_acr_lead_set = new Set<Id>();
        
        //Define the Partner List
        Partner[] my_partners = new Partner[]{};
        Partner my_partner = new Partner();
        Partner[] my_opp_partners = new Partner[]{};
        Partner my_opp_partner = new Partner();
        
        //Define the Account Contact Role List
        AccountContactRole[] my_acct_crs = new AccountContactRole[]{};
        AccountContactRole my_acct_cr = new AccountContactRole();
        
        //Define the Opportunity Contract Role List
        OpportunityContactRole[] my_opcrs = new OpportunityContactRole[]{};
        OpportunityContactRole my_opcr = new OpportunityContactRole();
    
        //Determine if the trigger is on/off and custom settings
        Custom_Setting__c cs_lead_convert_da_on_off = Custom_Setting__c.getValues('LEAD_CONVERT_DA_ON_OFF');
        Custom_Setting__c cs_lead_convert_da_on_off_testing = Custom_Setting__c.getValues('LEAD_CONVERT_DA_ON_OFF_TESTING');
        Custom_Setting__c cs_lead_convert_da_acct_cr = Custom_Setting__c.getValues('LEAD_CONVERT_DA_ACCT_CR');
        Custom_Setting__c cs_lead_convert_da_acct_pr = Custom_Setting__c.getValues('LEAD_CONVERT_DA_ACCT_PR');
        Custom_Setting__c cs_lead_convert_da_opp_cr = Custom_Setting__c.getValues('LEAD_CONVERT_DA_OPPT_CR');
        //String t_cs_lead_convert_da_opp_cr;
        //t_cs_lead_convert_da_opp_cr = cs_lead_convert_da_opp_cr.Parameter_Value__c;
        
        
        //Loop through Trigger to determine if Leads updated were converted
        system.debug('@@@@@@@@@@@@'+Trigger.new);
        for(Lead my_lead : (List<Lead>)Trigger.new){
            if(my_lead.Distributor_Rep__c != null && (my_lead.ConvertedAccountId != null || my_lead.ConvertedContactId != null ||my_lead.ConvertedOpportunityId != null)){
                my_lead_set.Add(my_lead.Id);
                my_lead_map.Put(my_lead.Id, my_lead);
                my_contact_set.Add(my_lead.Distributor_Rep__c);
                if(my_lead.ConvertedAccountId != null) my_lead_account_id_set.Add(my_lead.ConvertedAccountId); // mod 092208                
            }       
        }
        
        if(!my_lead_set.isEmpty()){
            // Search existing Opp Contact Role and Account Contact Role to verify relationship does not exist and avoid execution error // // mod 092208
            for(AccountContactRole my_acr : [SELECT Id, AccountId, ContactId, Role from AccountContactRole WHERE AccountId in: my_lead_account_id_set]){
                for(Id my_lead_id : my_lead_set){
                    if(my_lead_map.get(my_lead_id).ConvertedAccountId == my_acr.AccountId){ 
                        my_existing_acr_lead_set.Add(my_lead_id);
                    }
                }   
            }
            // end mod 092208   
        }   
        // Determine is Distributor Association Functionality is on or off 
        if(
    		(cs_lead_convert_da_on_off != null && cs_lead_convert_da_on_off.Parameter_Value__c == 'On') ||
		    (cs_lead_convert_da_on_off_testing != null && cs_lead_convert_da_on_off_testing.Parameter_Value__c == 'On')
			){
            //Query the Contacts to get Account Id 
            Map<Id, Contact> my_contacts_map = new Map<Id, Contact>([SELECT Id, AccountId FROM Contact WHERE Id in:my_contact_set]);
            
            for(Id my_lead_id : my_lead_set){
                Lead my_lead = my_lead_map.get(my_lead_id);
                // Add partner to the opportunity if an opportunity was created on conversion
                
                if(my_lead.ConvertedOpportunityId != null && my_contacts_map.get(my_lead.Distributor_Rep__c).AccountId != null){ // Dist Acct and Opp exist 
                    //Load info on Opportunity Contact Role
                    my_opcr.ContactId = my_lead.Distributor_Rep__c;
                    my_opcr.OpportunityId = my_lead.ConvertedOpportunityId;
                    my_opcr.Role = cs_lead_convert_da_opp_cr.Parameter_Value__c;
                    my_opcrs.Add(my_opcr);
    
                    //Load info on Account Partner AND Opportunity Partner
                    my_partner.OpportunityId = my_lead.ConvertedOpportunityId;
                    my_partner.AccountToId = my_contacts_map.get(my_lead.Distributor_Rep__c).AccountId;  
                    my_partner.Role = cs_lead_convert_da_acct_pr.Parameter_Value__c;
                    my_partners.Add(my_partner);
    
                }else if(my_lead.ConvertedOpportunityId != null && my_contacts_map.get(my_lead.Distributor_Rep__c).AccountId == null){ // Opp exist but NOT Dist Acct
                    //Load info on Opportunity Contact Role
                    my_opcr.ContactId = my_lead.Distributor_Rep__c;
                    my_opcr.OpportunityId = my_lead.ConvertedOpportunityId;
                    my_opcr.Role = cs_lead_convert_da_opp_cr.Parameter_Value__c;
                    my_opcrs.Add(my_opcr);
                    
                }else if(my_lead.ConvertedOpportunityId == null && my_contacts_map.get(my_lead.Distributor_Rep__c).AccountId != null){ // Acct exist but NOT Oppt
                    //Load info on Account Partner AND Opportunity Partner
                    my_partner.AccountFromId = my_lead.ConvertedAccountId;
                    my_partner.AccountToId = my_contacts_map.get(my_lead.Distributor_Rep__c).AccountId; 
                    my_partner.Role = cs_lead_convert_da_acct_pr.Parameter_Value__c;
                    my_partners.Add(my_partner);
                }
                if(!my_existing_acr_lead_set.contains(my_lead_id)){ //mod 092208
                    //Load info on Account Contact Role
                    my_acct_cr.AccountId = my_lead.ConvertedAccountId;
                    my_acct_cr.ContactId = my_lead.Distributor_Rep__c;
                    my_acct_cr.Role = cs_lead_convert_da_acct_cr.Parameter_Value__c;
                    my_acct_crs.Add(my_acct_cr);
                } //mod 092208          
            }   
            //Insert Partners
            insert my_partners;
            //Insert Acct Contact Roles
            if(!my_acct_crs.IsEmpty())insert my_acct_crs;
            //Insert Oppt Contact Roles;
            insert my_opcrs;
            
        }
    }
    
    /*
    * @MethodComments
    * @MethodName: Lead_RT_Mapping
    * @MethodDescription: This method is called to map the record type of leads to Accunt, Contact and Oppty based
    *                     on the CS_RT_Mapping custom setting when lead is converted. Also, the functionality is not
    *                     set for bulk process but rather update of a single lead at a time. Method also includes Patient 
    *                     record functionality: Creating Patient instead of Contact when lead is a AHM Patient Lead
    * @MethodParam: None
    * @returnType: Void
    * @ARID-67
    */
    
    public void Lead_RT_Mapping(){
        
        // Verify Functionality On or Off
        List<Lead> lstLead = trigger.new;
        Custom_Setting__c cs = Custom_Setting__c.getValues('RT_MAPPING_ON_OFF');
        Boolean test_flag = false; //flag used for unit coverage test
        Custom_Setting__c cs_RT_Mapping_on_off_testing = Custom_Setting__c.getValues('RT_MAPPING_ON_OFF_TESTING');
        if(cs_RT_Mapping_on_off_testing != null && cs_RT_Mapping_on_off_testing.Parameter_Value__c == 'On'){
            test_flag = true;
        }
    
        
        if(cs != null && (cs.Parameter_Value__c == 'On' || test_flag) 
    		&& trigger.new != null 
		    && trigger.new.size() == 1 
		    && trigger.new[0] != null 
		    && Boolean.valueOf(trigger.new[0].get('IsConverted'))){
            //Create a map for the CS-RT Mapping table
            Map<String, CS_RT_MApping__c> my_cs_map = CS_RT_MApping__c.getAll();
            List<String> my_cs_key_set = new List<String>(my_cs_map.keySet());
            system.debug('ER- my_cs_key_set: '+ my_cs_key_set);
            
            //Create a map of the Record Type Names and IDs and a second 
            //with Id and Name = e.i... RT Mapping
            Map<String,Id> rt_map_name = new Map<String,Id>();
            Map<Id,String> rt_map_id = new Map<Id,String>();
            RecordType[] rts = [SELECT Id, Name, DeveloperName, SObjectType FROM RecordType];
            For(RecordType rt : rts){
                rt_map_name.put(rt.DeveloperName,rt.id);
                rt_map_id.put(rt.id,rt.DeveloperName);
            }
            system.debug('ER- rt_map_name: '+rt_map_name);
            system.debug('ER- rt_map_id: '+rt_map_id);
            //Get Converted Records
            //Get Account
            Account db_acct = [SELECT Id,RecordTypeId,RecordType.Name,CreatedDate,
                RecordType.DeveloperName FROM Account WHERE Id =:lstLead[0].ConvertedAccountId];
            //Get Contact
            Contact db_cont = [Select c.Preferred_Method_of_Contact__c, c.Phone, c.CreatedDate,
                c.OtherPhone, c.MobilePhone, c.MailingStreet, c.MailingState, c.MailingPostalCode, 
                c.MailingCountry, c.MailingCity, c.LastName, c.FirstName, c.Fax, c.Email, 
                c.Best_Time_to_Contact__c, c.Account.Name, c.AccountId
                From Contact c WHERE Id =:lstLead[0].ConvertedContactId];
            //Get Opportunity
            Opportunity db_oppt = new Opportunity();
            if(lstLead[0].ConvertedOpportunityId !=null){
                db_oppt = [SELECT id, RecordTypeId,
                    RecordType.Name, RecordType.DeveloperName, CreatedDate 
                    FROM Opportunity WHERE id=:lstLead[0].ConvertedOpportunityId];
                
            }        
            //Update Account, Contact and Opportunity
            //  Get lead RT Name
            String lead_rt_name=rt_map_id.get(lstLead[0].RecordTypeId);
            system.debug('ER- lead_rt_name:'+lead_rt_name);
            CS_RT_Mapping__c cs_rt = new CS_RT_Mapping__c();
            if(my_cs_map.containsKey(lead_rt_name)){
                //get CS_RT_Mapping Record corresponging to the Lead RT name
                cs_rt = my_cs_map.get(lead_rt_name);
                system.debug('ER- cs_rt:'+cs_rt);
    
                //Update Account
                if(db_acct.CreatedDate.isSameDay(datetime.now())){
                    String acct_rt_name = cs_rt.Account_RT__c;
                    system.debug('ER- acct_rt_name:'+acct_rt_name);
                    db_acct.RecordTypeId = rt_map_name.get(acct_rt_name);       
                    system.debug('ER- db_acct.RecordTypeId:'+db_acct.RecordTypeId);
                }   
                //Update Contact
                if(db_cont.CreatedDate.isSameDay(datetime.now())){
                        //update contat with the correct RT
                        String cont_rt_name = cs_rt.Contact_RT__c;
                        system.debug('ER- cont_rt_name:'+cont_rt_name);
                        db_cont.RecordTypeId = rt_map_name.get(cont_rt_name);       
                        system.debug('ER- db_cont.RecordTypeId:'+db_cont.RecordTypeId);
                        try{
                            update db_cont;
                        }catch(Exception ex){
                            system.debug('ER- cont update error: '+ex);
                        }
                    
                }
                //Update Opportunity
                String oppt_rt_name = cs_rt.Opportunity_RT__c;
                system.debug('ER- oppt_rt_name:'+oppt_rt_name);
                db_oppt.RecordTypeId = rt_map_name.get(oppt_rt_name);       
                system.debug('ER- db_oppt.RecordTypeId:'+db_oppt.RecordTypeId);
                
                //Push changes to db
                try{
                    update db_acct;
                }catch(Exception ex){
                    system.debug('ER- acct update error: '+ex);
                }
                try{
                    update db_oppt;
                }catch(Exception ex){
                    system.debug('ER- oppt update error: '+ex);
                }
                
                
            }
            
            
        }
        
    }
    
    /*
    * @MethodComments
    * @MethodName: Lead_Assignment_2
    * @MethodDescription: This method is used to assign lead according to the values entered by passing the
    *                     IDs of the leads to process to the Lead_Assignment class . Also After Insert 
    *                     functionality requires the Reassign Ownership to be default to true.
    * @MethodParam: None
    * @returnType: Void
    * @ARID-67
    */
    
    public void Lead_Assignment_2(){
        
        //Define the set of Lead Ids to process
        Set<Id> my_lead_id_set = new Set<Id>();
        Lead[] my_leads_to_update = new Lead[]{};
        
        //Define if the trigger is on/off
        Custom_Setting__c cs_lead_assignment_on_off = Custom_Setting__c.getValues('LEAD_ASSIGNMENT_ON_OFF');
        Boolean test_flag = false; //flag used for unit coverage test
        Custom_Setting__c cs_lead_assignment_on_off_testing = Custom_Setting__c.getValues('LEAD_ASSIGNMENT_ON_OFF_TESTING');
        if(cs_lead_assignment_on_off_testing != null && cs_lead_assignment_on_off_testing.Parameter_Value__c == 'On') {
            test_flag = true;
        }
        
        //If trigger is on, proceed
        if((cs_lead_assignment_on_off != null && cs_lead_assignment_on_off.Parameter_Value__c == 'On') || test_flag){
            System.debug('ER- Trigger is ON');
    
            //Create a map for the CS-RT Mapping table
            Map<String, CS_RT_MApping__c> my_cs_map = CS_RT_MApping__c.getAll();
            List<String> my_cs_key_set = new List<String>(my_cs_map.keySet());
            system.debug('ER- my_cs_key_set: '+ my_cs_key_set);
            //Method Map (key->RT Dev Name, v-> method to assign)
            Map<String,String> method_map = new Map<String,String>();
            for(Integer i=0;i<my_cs_key_set.size();i++){
                method_map.put(my_cs_map.get(my_cs_key_set[i]).name,my_cs_map.get(my_cs_key_set[i]).Assignment_Class__c);
            }
            system.debug('ER- method_map: '+method_map);
    
            //Create a map of the Record Type Names and IDs and a second 
            //with Id and Name = e.i... RT Mapping
            Map<String,Id> rt_map_name = new Map<String,Id>();
            Map<Id,String> rt_map_id = new Map<Id,String>();
            for(String s:my_cs_key_set){
                rt_map_name.put(my_cs_map.get(s).name,my_cs_map.get(s).Lead_RT_Id__c);
                rt_map_id.put(my_cs_map.get(s).Lead_RT_Id__c,my_cs_map.get(s).name);
            }
    
            system.debug('ER- rt_map_name: '+rt_map_name);
            system.debug('ER- rt_map_id: '+rt_map_id);
            
            //Loop through Trigger to properly assign the lead to a method
            //per the CS_RT_Mapping__c table (Assignment_Class__c)
            //Lead id sets for each method
            // DEV NOTE: ADD SETS IF MORE METHODS ARE NEEDED
            Set<id> my_usa_main_id_set = new Set<id>();
            Set<id> my_ahm_id_set = new Set<id>();
            
            // define dev name
            String lead_rt_dev_name;
            String method_name; 
            for(Lead my_lead : (List<Lead>)System.Trigger.new){ 
                lead_rt_dev_name = rt_map_id.get(my_lead.RecordTypeId);
                method_name = method_map.get(lead_rt_dev_name);
                system.debug('ER- lead_rt_dev_name: '+lead_rt_dev_name);
                //USA
                if(trigger.isinsert && my_Lead.Geography__c== 'USA' && !my_lead.IsConverted && !my_lead.SYS_Bypass_Lead_Assignment__c){
                        my_usa_main_id_set.Add(my_lead.Id);
                        system.debug('ER- my_lead.id: '+my_lead.id);
                        system.debug('ER- FIRED ON Insert');                
                }
                if(Trigger.isUpdate && my_Lead.Geography__c== 'USA' && my_lead.Reassign_Ownership__c && !my_lead.IsConverted && !my_lead.SYS_Bypass_Lead_Assignment__c){
                        my_usa_main_id_set.Add(my_lead.Id);
                        system.debug('ER- FIRED ON UPDATE');
                }
            }
            
            //Pass Lead ID set to classes
            Lead_Assignment la = new Lead_Assignment();
            // DEV NOTE: ADD MORE METHODS HERE IF NEEDED
            
            //US MAIN METHOD
            if(my_usa_main_id_set.size()>0){
                //Lead_Assignment la_usa = new Lead_Assignment();
                System.debug('ER- Size of my_usa_main_id_set : '+my_usa_main_id_set.size());
                system.debug('ER- my_usa_main_id_set: '+my_usa_main_id_set);
                la.usa_main_lead_assignment(my_usa_main_id_set);
            }else{
                system.debug('ER- NOTHING TO UPDATE');
            }
    
           //AHM METHOD
            if(my_ahm_id_set.size()>0){
                
                System.debug('ER- Size of my_ahm_id_set : '+my_ahm_id_set.size());
                //la.ahm_lead_assignment(my_ahm_id_set);
            }else{
                system.debug('ER- NOTHING TO UPDATE');
            }
    
            
        }else{
            system.debug('ER- Trigger is OFF');     
        }
    }
    
    public void populateSalesOrganization(){
        
        List<Lead> newList = trigger.new;
        List<Populate_Sales_Organization__mdt> countryMappingList = [SELECT DeveloperName, Sales__c 
                                                                         FROM Populate_Sales_Organization__mdt];
        Id recordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('EUR_Lead').getRecordTypeId();
        System.debug('+++++++++++recordTypeId:'+recordTypeId);
        Map<string,string> countryCodePerCountryNameMap = new Map<string,string>();
        for(Populate_Sales_Organization__mdt countryMapping : countryMappingList){
           countryCodePerCountryNameMap.put(countryMapping.DeveloperName,countryMapping.Sales__c);
        }
        for(Lead lead :(List<Lead>)Trigger.new){
            if(countryCodePerCountryNameMap.containsKey(lead.Country)){
                if(lead.RecordTypeId == recordTypeId)
                lead.Sales_Organization__c = countryCodePerCountryNameMap.get(lead.Country);
                system.debug('@@@@@@@@@Sales_Organization__c:'+lead.Sales_Organization__c);
            }
        }
        
    }

}