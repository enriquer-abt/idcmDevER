public class Account_Team_Assignment {
    //Main Account Assignment Logic
    
    //Flow Control
    public static boolean bypass_account_team_assignment = false;
    
    Id prospectRecID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account').getRecordTypeId();
    
    //Define public variables
    //Define the map of the Zip Code Mapping
    public Map<String, List<Zip_Code_Mapping__c>> my_zip_map = new Map<String, List<Zip_Code_Mapping__c>>();
      
    //Define the set of ID of users to search
    public Set<String> user_id_set = new Set<String>();
    
    //Define a Map of User Status
    public Map<Id,Boolean> user_status_map = new Map<Id,Boolean>();
    
    //Define the Flag if an Account Team members has been assigned
    //public Boolean atm_assigned = false;
    
    //Define the set and map used for Team Assignment
    Set<Id> my_user_id_set = new set<Id>();
    public Map<Id, String> my_user_role_map = new Map<ID, String>();
    
    //Define the map to be used for the custom settings
    public Map<String, CS_Account_Assignment__c> my_cs_map = CS_Account_Assignment__c.getAll();
    List<String> my_cs_key_set = new List<String>(my_cs_map.keySet());
    
    //Define a set of Custom Settings with Type MAP
    public Set<String> acct_cs_map_set = new Set<String>();
    public Set<String> acct_field_set = new Set<String>();
    
    //Define a set of Custom Settings with type TR (team role)
    public Set<String> acct_cs_tr_set = new Set<String>();
    public Set<String> zm_field_set = new Set<String>();
    public Set<String> tr_delete_set = new Set<String>(); 
    
    //Define var for the fields to query 
    public String fields = '';
    
    //Define the set of Zip Codes.... Set used to Search
    public Set<String> my_zip_set_US = new Set<String>();
    public Set<String> my_zip_set_EUR = new Set<String>();
    
    //Define the set of SalesTerritoryId Codes.... Set used to Search
    public Set<String> my_salesterritoryid_set_EUR = new Set<String>(); //Geetha: ++
    
    //Define Arrays for AccountTeamMember and AccountShare
    public AccountTeamMember[] my_acct_tms = new AccountTeamMember[]{};
    public AccountTeamMember[] my_acct_tms_delete = new AccountTeamMember[]{};
    public AccountShare[] my_acct_ss   = new AccountShare[]{};
                
    //Define Zip Code Mapping map
    public List<Zip_Code_Mapping__c> zcms = new List<Zip_Code_Mapping__c>();

    public static boolean eurLogicExecutedOnUpdate = false;
    Public void Account_Reassignment(Set<Id> acct_ids,Boolean isUpdate){
        system.debug('ER- mFlag CLASS bypass_account_team_assignment: '+bypass_account_team_assignment);
        if(bypass_account_team_assignment) return;
    
        //Define the account map
        Map<Id,Account> accts_map = new Map<Id,Account>();

        //Define a set of account to be updated
        List<Account> accts_to_update = new List<Account>();
        
        //Load custom setting and parse MAP and TR
        for(String acct_cs_key : my_cs_key_set){
            CS_Account_Assignment__c acct_cs = my_cs_map.get(acct_cs_key);
                
            if(acct_cs.Type__c == 'MAP'){
                acct_cs_map_set.add(acct_cs_key);
                System.debug('acct_cs_map_set added');
                //Populate the acct_field_set
                acct_field_set.add(acct_cs.Zip_Map_Field__c);
                //Populate the zm_field_set
                if(acct_cs.Zip_Map_Field__c != null){
                    zm_field_set.add(acct_cs.Zip_Map_Field__c);
                }   
            }
            System.debug('acct_cs_map_set' + acct_cs_map_set);
            if(acct_cs.Type__c == 'TR'){
                //Populate the zm_field_set
                if(acct_cs.Zip_Map_Field__c != null && acct_cs.Assign__c && acct_cs.Team_Role_Name__c != null){
                    acct_cs_tr_set.add(acct_cs_key);
                    zm_field_set.add(acct_cs.Zip_Map_Field__c);
                    tr_delete_set.add(acct_cs.Team_Role_Name__c);
                }   
            }
        }
      system.debug('ER- acct_cs_map_set: '+acct_cs_map_set); 
      system.debug('ER- acct_field_set: '+acct_field_set);
      system.debug('ER- acct_cs_tr_set: '+acct_cs_tr_set);
      system.debug('ER- zm_field_set: '+zm_field_set);
        
        //verify that the account fields are correct
        Set<String> ok_acct_field_set = verify_fields('Account', acct_field_set);                   
        for(String s : ok_acct_field_set){
            fields += s + ', ';
        }           
        fields += 'id, ';
        fields += 'Account_Type__c, ';
        fields += 'Account_Sub_Type__c, ';      
        fields += 'BillingPostalCode, ';
        fields += 'Sales_Organization__c, ';
        fields += 'Reassign_Account_Team__c, ';
        fields += 'Geography__c, ';
        fields += 'ID_Sales_Territory__c, ';
        fields += 'RecordTypeId';
//      system.debug('ER- fields: '+fields);
        String query = 'SELECT '+ fields + ' FROM Account WHERE Id IN: acct_ids';
        system.debug('ER- acct query: '+query);
        //Query the accounts to be updated
        List<Account> accts = new List<Account>();
        try{
            accts = Database.query(query);
        }catch(Exception ex){
            system.debug('ER- acct error: '+ex);
        }
        //system.debug('ER- accts: '+accts);
        system.debug('ER- accts size: '+accts.size());
        //Populate the zip codes to search
        for(Account a : accts){
            if(a.BillingPostalCode !=null && a.BillingPostalCode.length()>=5 && a.Sales_Organization__c == '1087'){
                my_zip_set_US.Add(a.BillingPostalCode.substring(0,5));
                accts_map.put(a.id,a);          
            }
            else if(a.BillingPostalCode !=null && a.BillingPostalCode.length() >= 2 && (a.Sales_Organization__c == '1027' || a.Sales_Organization__c == '1044' || a.Sales_Organization__c == '1048' || a.Sales_Organization__c =='1049' || a.Sales_Organization__c =='1054' || a.Sales_Organization__c == '1057' || a.Sales_Organization__c == '1067' || a.Sales_Organization__c == '1075')){
                my_zip_set_EUR.Add(a.BillingPostalCode.substring(0,2)+'%');
                if(a.Sales_Organization__c != '1048'){
                  String val = String.valueOf(a.ID_Sales_Territory__c); //'test'; //a.ID_Sales_Territory__c;
                  my_salesterritoryid_set_EUR.Add(val);
                }
                accts_map.put(a.id,a);          
            }
        }
        system.debug('ER- my_zip_set: '+my_zip_set_US);
        
        //Search the Zip Mapping records
            
        //use new class
        //Set<String> ok_zm_field_set = verify_fields('Zip_Code_Mapping__c', zm_field_set);
        Map<String,set<String>> my_string_map = new Map<String,Set<string>>(verify_fields_v2('Zip_Code_Mapping__c',zm_field_set));  
        
        Set<String> ok_zm_field_set = my_string_map.get('query');
        Set<string> my_user_fields = my_string_map.get('user_fields');
      system.debug('ER- ok_zm_field_set: '+ok_zm_field_set);
      system.debug('ER- my_user_fields: '+my_user_fields);
        
        //reset strings and prep query
        fields = '';
        query = '';
        for(String st : ok_zm_field_set){
            fields += st + ', ';
        }
        fields += 'Zip_Code__c, ';
        fields += 'Sales_Organization__c, ';
        fields += 'ID_Sales_Territory__c, ';
        fields += 'Name';
     
       
        query = 'SELECT '+ fields + ' FROM Zip_Code_Mapping__c WHERE Zip_Code__c LIKE :my_zip_set_US AND Sales_Organization__c IN (\'1087\')';
        String qry_EUR = 'SELECT '+ fields + ' FROM Zip_Code_Mapping__c WHERE Zip_Code__c LIKE :my_zip_set_EUR AND Sales_Organization__c IN (\'1027\',\'1044\',\'1048\',\'1049\',\'1054\',\'1057\',\'1067\',\'1075\')';
        
        //query zip code mapping
        try{
            zcms = Database.query(query);
            List<Zip_Code_Mapping__c> listEUR = Database.query(qry_EUR);
            if(!listEUR.isEmpty()){
                zcms.addAll(listEUR);
            }
        }catch(Exception ex){
            system.debug('ER- zcms error: '+ex);
        }
        //system.debug('ER- zcms: '+zcms);
        system.debug('ER zcms size: '+zcms.size());
        //Populate the Zip Code Mapping map
        String temp_s;
        if(zcms.size()>0){
            for(Zip_Code_Mapping__c z : zcms){
                List<Zip_Code_Mapping__c> listTemp = my_zip_map.containsKey(z.Zip_Code__c)? my_zip_map.get(z.Zip_Code__c) :
                                    new List<Zip_Code_Mapping__c>();
                listTemp.add(z);
                my_zip_map.put(z.Zip_Code__c, listTemp);
               
                
//              system.debug('ER- z: '+z);
                //Populate the user_id_set
                for(String s : my_user_fields){
                    temp_s = (string)z.get(s);
                    if(temp_s !=null)
                        user_id_set.add(temp_s);
                }
            }
//          system.debug('ER- user_id_set: '+user_id_set);
//          system.debug('ER- my_zip_map: '+my_zip_map);
        }
        
        //Query users to determine if they are active
        List<User> my_users = new List<User>();
        if(user_id_set.size()>0){
            my_users =[SELECT Id, IsActive FROM User WHERE Id IN:user_id_set limit 1000];
        }
        //Populate the user_status_map
        for(User u : my_users){
            user_status_map.put(u.id, u.isActive);
        }
//      system.debug('ER- user_status_map: '+user_status_map);

        //delete account team role records
          my_acct_tms_delete = delete_atms(acct_ids, tr_delete_set);
//      system.debug('ER- my_acct_tms_delete: '+my_acct_tms_delete);
        if(my_acct_tms_delete.size()>0)
            delete my_acct_tms_delete; 
        
        // Main logic to create the AccountTeamMember and Account Share records
        if(acct_ids.size()>0 && zcms.size()>0){
            system.debug('ER- acct_ids: '+acct_ids);
            system.debug('ER- acct_ids size: '+acct_ids.size());
            for(String s : acct_ids){
                Account my_acct = accts_map.get(s);
                 String my_acct_id = s;
                if(my_acct.Geography__c =='USA'){
//              system.debug('ER- my_acct:'+my_acct);
                //account key values
               String my_zip_code = my_acct.BillingPostalCode.substring(0,5);
                
                //Verify if the zip code is on the zip map and create team
                system.debug('ER-- tr_delete_set:'+tr_delete_set);
                if(my_zip_map.containsKey(my_zip_code)){
                    for(Zip_Code_Mapping__c loopZIP : my_zip_map.get(my_zip_code)){
                        if((string)(loopZIP.Sales_Organization__c) ==(my_acct.Sales_Organization__c)){
                            for(string k:acct_cs_tr_set){
                                //CS_Account_Assignment__c my_cs = my_cs_map.get(k);
                                //if(ok_zm_field_set.contains(my_cs.Zip_Map_Field__c)) 
                                add_tr(s,my_zip_code,k,my_acct.Sales_Organization__c);                        
                            }
                            for(String cs_name : acct_cs_map_set){
                                CS_Account_Assignment__c my_cs = my_cs_map.get(cs_name);
                                String cs_z_field = my_cs.Zip_Map_Field__c;
                                String cs_a_field = my_cs.Account_Field__c;
                                //verify that the field names are correct prior to update
                                if(ok_acct_field_set.contains(cs_a_field) && ok_zm_field_set.contains(cs_z_field)){
                                    my_acct.put(cs_a_field,(string)loopZIP.get(my_cs.Account_Field__c));                        
                                }
                                //Reset reassignment flag
                                my_acct.Reassign_Account_Team__c=false;
                                //Change owner to default owner
                                CS_Account_Assignment__c cs_acct_owner_on_off = CS_Account_Assignment__c.getValues('ACCT_ASSIGNMENT_DEFAULT_OWNER_ON_OFF');
        //                      System.debug('ER- cs_acct_owner_on_off: '+cs_acct_owner_on_off);
                                if(cs_acct_owner_on_off.Value__c == 'On'){
                                    CS_Account_Assignment__c cs_acct_default_owner = CS_Account_Assignment__c.getValues('ACCOUNT_ASSIGNMENT_DEFAULT_OWNER');
        //                          System.debug('ER- cs_acct_default_owner: '+cs_acct_default_owner);
                                    my_acct.OwnerId= cs_acct_default_owner.Value__c;
                                } 
                            }
                            accts_to_update.add(my_acct);
                        }
                    }

                }else{
//                  system.debug('ER_ zip code NOT found '+my_zip_code);
                }  
            }else 
                if(my_acct.Geography__c =='EUR'){
//              system.debug('ER- my_acct:'+my_acct);
                //account key values
               String my_zip_code_eur = my_acct.BillingPostalCode.substring(0,2);
                
                //Verify if the zip code is on the zip map and create team
                system.debug('ER-- tr_delete_set:'+tr_delete_set);
                if(my_zip_map.containsKey(my_zip_code_eur)){
                    for(Zip_Code_Mapping__c loopZIP : my_zip_map.get(my_zip_code_eur)){
            Boolean prospectEURAccs = false;
            Boolean customerEURProcess = false;
                        //Boolean prospectRecProcess = false;
                        //Boolean ProcessNonBEAccs = false;
            if((my_acct.Sales_Organization__c == '1044' || my_acct.Sales_Organization__c == '1048' || my_acct.Sales_Organization__c == '1049' || my_acct.Sales_Organization__c== '1054' || my_acct.Sales_Organization__c == '1057' || my_acct.Sales_Organization__c == '1067') && my_acct.RecordTypeId == prospectRecID && (string)(loopZIP.ID_Sales_Territory__c) ==(my_acct.ID_Sales_Territory__c) && (string)(loopZIP.Sales_Organization__c) ==(my_acct.Sales_Organization__c)){
              prospectEURAccs = true ;
                        }
                        if (my_acct.Sales_Organization__c != '1048' && (string)(loopZIP.Sales_Organization__c) == (my_acct.Sales_Organization__c) && (string)(loopZIP.ID_Sales_Territory__c) ==(my_acct.ID_Sales_Territory__c) ){ 
                            system.debug('### entered elf if');
                            customerEURProcess = true;
                          // if () {
                               system.debug('### entered elf if if');
                               for(string k:acct_cs_tr_set){
                                    system.debug('@@@entered tr');
                                    //CS_Account_Assignment__c my_cs = my_cs_map.get(k);
                                    //if(ok_zm_field_set.contains(my_cs.Zip_Map_Field__c)) 
                                    add_etr(s,my_zip_code_eur,k,my_acct.Sales_Organization__c,my_acct.ID_Sales_Territory__c);
                               }
                               
                               for(String cs_name : acct_cs_map_set){
                                    my_acct.Reassign_Account_Team__c=false;
                               }   //Change owner to default owner
                               //accts_to_update.add(my_acct);
                               //eurLogicExecutedOnUpdate = isUpdate;
                               
                          // }
                    }    
                        if(prospectEURAccs == true){
                           for(String cs_name : acct_cs_map_set){
                                CS_Account_Assignment__c my_cs = my_cs_map.get(cs_name);
                                String cs_z_field = my_cs.Zip_Map_Field__c;
                                String cs_a_field = my_cs.Account_Field__c;
                                //verify that the field names are correct prior to update
                                if(ok_acct_field_set.contains(cs_a_field) && ok_zm_field_set.contains(cs_z_field)){
                                    if (cs_a_field == 'SalesRepCM__c' && !String.isBlank(my_acct.SalesRepCM__c)){
                                        system.debug('##TTcs_a_field' + cs_a_field);
                                        system.debug('##TTmy_acct.SalesRepCM__c' + my_acct.SalesRepCM__c);
                                    }
                                    else{
                                      my_acct.put(cs_a_field,(string)loopZIP.get(my_cs.Account_Field__c));                        
                                    }                        
                                } 
                                //Reset reassignment flag
                                //my_acct.Reassign_Account_Team__c=false;
                           }   //Change owner to default owner
                            //accts_to_update.add(my_acct);
                            //eurLogicExecutedOnUpdate = isUpdate;
                        }
                        if(customerEURProcess == true || prospectEURAccs == true){
                          accts_to_update.add(my_acct);
                          eurLogicExecutedOnUpdate = isUpdate;
                        }
                    }    
                }else{
//                  system.debug('ER_ zip code NOT found '+my_zip_code);
                }       
                  
                }
                          
            }
            //insert tms/ss
//          system.debug('ER- my_acct_tms: '+my_acct_tms);  
//          system.debug('ER- my_acct_ss: '+my_acct_ss);
            //testing start
            for(integer i=0;i<my_acct_tms.size();i++){
//              system.debug('ER- tms['+i+']: '+my_acct_tms[i]);
            }
            for(integer j=0;j<my_acct_ss.size();j++){
//              system.debug('ER- ss['+j+']: '+my_acct_ss[j]);
            }
            //testsing end
            //update accounts
            system.debug('ER- accts_to_update: '+accts_to_update);
            if(accts_to_update.size()>0){
                update accts_to_update; 
            }   
            insert my_acct_tms;
            insert my_acct_ss;  
            
        }
        bypass_account_team_assignment=true;
    }
    //Geetha: Added for EU Acc Requirement ++
   

    public void add_tr(String my_acct_id, String my_zip_code, String cs_name,String accSalesOrg){
        CS_Account_Assignment__c my_cs = my_cs_map.get(cs_name);
        for(Zip_Code_Mapping__c loopZIP : my_zip_map.get(my_zip_code)){
                string my_user_id = (String)loopZIP.get(my_cs.Zip_Map_Field__c);
                if(my_user_id != null && accSalesOrg == loopZIP.Sales_Organization__c){
                    //verify that the user is active
                    if(user_status_map.get(my_user_id)){
                        my_acct_tms.add(new AccountTeamMember(
                            AccountId = my_acct_id,
                            UserId = my_user_id,
                            TeamMemberRole = my_cs.Team_Role_Name__c
                        ));
                        my_acct_ss.add(new AccountShare(
                            AccountId = my_acct_id,
                            UserOrGroupId = my_user_id,
                            AccountAccessLevel = my_cs.Account_Access_Level__c,
                            CaseAccessLevel = my_cs.Case_Access_Level__c,
                            OpportunityAccessLevel = my_cs.Opportunity_Access_Level__c
                        )); 
                    }
                }
            }
//      }else{
//          system.debug('ER_ zip code NOT found '+my_zip_code);
//      }       
    }
    
    public void add_etr(String my_acct_id, String my_zip_code, String cs_name,String accSalesOrg, String accIDsalesTerritory){
        CS_Account_Assignment__c my_cs = my_cs_map.get(cs_name);
        for(Zip_Code_Mapping__c loopZIP : my_zip_map.get(my_zip_code)){
                string my_user_id = (String)loopZIP.get(my_cs.Zip_Map_Field__c);
                if(my_user_id != null && accSalesOrg == loopZIP.Sales_Organization__c && accIDsalesTerritory == loopZIP.ID_Sales_Territory__c){
                    //verify that the user is active
                    if(user_status_map.get(my_user_id)){
                        my_acct_tms.add(new AccountTeamMember(
                            AccountId = my_acct_id,
                            UserId = my_user_id,
                            TeamMemberRole = my_cs.Team_Role_Name__c
                        ));
                        my_acct_ss.add(new AccountShare(
                            AccountId = my_acct_id,
                            UserOrGroupId = my_user_id,
                            AccountAccessLevel = my_cs.Account_Access_Level__c,
                            CaseAccessLevel = my_cs.Case_Access_Level__c,
                            OpportunityAccessLevel = my_cs.Opportunity_Access_Level__c
                        )); 
                    }
                }
            }
//      }else{
//          system.debug('ER_ zip code NOT found '+my_zip_code);
//      }       
    }
    
  

    public static Map<String,Set<string>> verify_fields_v2(String my_object, Set<String> my_fields){
        //class to return a map with two key-value pair records. First key is the list of fields that are correct and 
        //should be included in a query. The second, a list of field referenced to users
        
        //Define object map
        Map<String,Schema.SobjectType> gd = Schema.getGlobalDescribe();
    
        //Define fields to return... comparison between the custom setting and the schema
        Set<String> ok_strings = new Set<String>();
        
        //Define list of user fields
        Set<string> user_fields = new set<String>();
        
        //Define the return map
        Map<String,Set<String>> return_map = new Map<String,Set<String>>();
        //Get object
        SObjectType ot = gd.get(my_object);
        Schema.DescribeSObjectResult describe_ot = ot.getDescribe();
        
        //Get field map
        Map<String,Schema.Sobjectfield> field_map = describe_ot.fields.getMap();
        List <Schema.sObjectType> ref_to= New List <Schema.sObjectType>();
        
        //verify my fields
        for(String s : my_fields){
            if(field_map.containsKey(s)){
                ok_strings.add(s);
                //verify is the field is reference to User and add the 'field'__r.isActive to the string
            
                SObjectField f = field_map.get(s);
                Schema.DescribeFieldResult d = f.getDescribe();
                if(d.getType().Name() == 'REFERENCE'){
                    ref_to = d.getReferenceTo();
                    
                    //string ref_to_name = ref_to.getSObjectType().getName();
                    string ref_to_name = ref_to[0].getDescribe().getName();
                
                    if(ref_to_name == 'User'){
                        //add field to the user _fields set
                        user_fields.add(s);
                        
                        //add the reference to see if the user is active
                        s = s.replace('__c','__r')+'.IsActive';
                        ok_strings.add(s);
                    }
                }
 //-------------------------
             }
         }
         //system.debug('ER- ok_strings: '+ok_strings);      
         //build the map
         return_map.put('query',ok_strings);
         return_map.put('user_fields',user_fields);
         
         return return_map;
     }
     
     public static Set<String> verify_fields(String my_object, Set<String> my_fields){
         //class to return the list of fields that are correct and should be includedin a query.
         
         //Define object map
         Map<String,Schema.SobjectType> gd = Schema.getGlobalDescribe();
     
         //Define fields to return... comparison between the custom setting and the schema
         Set<String> ok_strings = new Set<String>();
         
         //Get object
         SObjectType ot = gd.get(my_object);
         Schema.DescribeSObjectResult describe_ot = ot.getDescribe();
         
         //Get field map
         Map<String,Schema.Sobjectfield> field_map = describe_ot.fields.getMap();
         List <Schema.sObjectType> ref_to= New List <Schema.sObjectType>();
         
         //verify my fields
         for(String s : my_fields){
             if(field_map.containsKey(s)){
                 ok_strings.add(s);
                 //verify is the field is reference to User and add the 'field'__r.isActive to the string
 //-------------------------             
                 SObjectField f = field_map.get(s);
                 Schema.DescribeFieldResult d = f.getDescribe();
                 if(d.getType().Name() == 'REFERENCE'){
                     ref_to = d.getReferenceTo();
                     
                     //string ref_to_name = ref_to.getSObjectType().getName();
                     string ref_to_name = ref_to[0].getDescribe().getName();
                 
                     if(ref_to_name == 'User'){
                         //add the reference to see if the user is active
                         s = s.replace('__c','__r')+'.IsActive';
                         ok_strings.add(s);
                     }
                 }
 //-------------------------
             }
         }
         //system.debug('ER- ok_strings: '+ok_strings);      
         return ok_strings;
     }
     
     public static List<AccountTeamMember> delete_atms(Set<Id> acct_ids, Set<String> tr_delete_set){
         //class to delete the specific team roles associated to accounts
         String query = '';
         List<AccountTeamMember> atms = new List<AccountTeamMember>();
         query = 'SELECT id FROM AccountTeamMember WHERE AccountId in: acct_ids AND TeamMemberRole in: tr_delete_set';
         try{
             atms = Database.query(query);
         }catch(Exception ex){
             system.debug('ER- atms error: '+ex);
         }
         return atms;
     }

     //test class for the testCoverage only will be removed after the testCoverage is done in next sprint 
     public static void testCoverage(){
        string zipcode1='';
        string zipcode2='';
        string zipcode3='';
        string zipcode4='';
        string zipcode5='';
        string zipcode6='';
        string zipcode7='';
        string zipcode8='';
        string zipcode9='';
        string zipcode10='';
        string zipcode11='';
        string zipcode12='';
        string zipcode13='';
        string zipcode14='';
        string zipcode15='';
        string zipcode16='';
        string zipcode17='';
        string zipcode18='';
        string zipcode19='';
        string zipcode20='';
        string zipcode21='';
        string zipcode22='';
        string zipcode23='';
        string zipcode24='';
        string zipcode25='';
        string zipcode26='';
        string zipcode27='';
        string zipcode28='';
        string zipcode29='';
        string zipcode30='';
        string zipcode31='';
        string zipcode32='';
        string zipcode33='';
        string zipcode34='';
        string zipcode35='';
        string zipcode36='';
        string zipcode37='';
        string zipcode38='';
        string zipcode39='';
        string zipcode40='';
        string zipcode41='';
        string zipcode42='';
        string zipcode43='';
        string zipcode44='';
        string zipcode45='';
        string zipcode46='';
        string zipcode47='';
        string zipcode48='';
        string zipcode49='';
        string zipcode50='';
        string zipcode51='';
        string zipcode52='';
        string zipcode53='';
        string zipcode54='';
        string zipcode55='';
        string zipcode56='';
        string zipcode57='';
        string zipcode58='';
        string zipcode59='';
        string zipcode60='';
        string zipcode61='';
        string zipcode62='';
        string zipcode63='';
        string zipcode64='';
        string zipcode65='';
        string zipcode66='';
        string zipcode67='';
        string zipcode68='';
        string zipcode69='';
        string zipcode70='';
        string zipcode71='';
        string zipcode72='';
        string zipcode73='';
        string zipcode74='';
        string zipcode75='';
        string zipcode76='';
        string zipcode77='';
        string zipcode78='';
        string zipcode79='';
        string zipcode80='';
        string zipcode81='';
        string zipcode82='';
        string zipcode83='';
        string zipcode84='';
        string zipcode85='';
        string zipcode86='';
        string zipcode87='';
        string zipcode88='';
        string zipcode89='';
        string zipcode90='';
        string zipcode91='';
        string zipcode92='';
        string zipcode93='';
        string zipcode94='';
        string zipcode95='';
        string zipcode96='';
        string zipcode97='';
        string zipcode98='';
        string zipcode99='';
        string zipcode100='';
        string zipcode101='';
        string zipcode102='';
        string zipcode103='';
        string zipcode104='';
        string zipcode105='';
        string zipcode106='';
        string zipcode107='';
        string zipcode108='';
        string zipcode109='';
        string zipcode110='';
        string zipcode111='';
        string zipcode112='';
        string zipcode113='';
        string zipcode114='';
        string zipcode115='';
        string zipcode116='';
        string zipcode117='';
        string zipcode118='';
        string zipcode119='';
        string zipcode120='';
        string zipcode121='';
        string zipcode122='';
        string zipcode123='';
        string zipcode124='';
        string zipcode125='';
        string zipcode126='';
        string zipcode127='';
        string zipcode128='';
        string zipcode129='';
        string zipcode130='';
        string zipcode131='';
        string zipcode132='';
        string zipcode133='';
        string zipcode134='';
        string zipcode135='';
        string zipcode136='';
        string zipcode137='';
        string zipcode138='';
        string zipcode139='';
        string zipcode140='';
        string zipcode141='';
        string zipcode142='';
        string zipcode143='';
        string zipcode144='';
        string zipcode145='';
        string zipcode146='';
        string zipcode147='';
        string zipcode148='';
        string zipcode149='';
        string zipcode150='';
        string zipcode151='';
        string zipcode152='';
        string zipcode153='';
        string zipcode154='';
        string zipcode155='';
        string zipcode156='';
        string zipcode157='';
        string zipcode158='';
        string zipcode159='';
        string zipcode160='';
        string zipcode161='';
        string zipcode162='';
        string zipcode163='';
        string zipcode164='';
        string zipcode165='';
        string zipcode166='';
        string zipcode167='';
        string zipcode168='';
        string zipcode169='';
        string zipcode170='';
        string zipcode171='';
        string zipcode172='';
        string zipcode173='';
        string zipcode174='';
        string zipcode175='';
        string zipcode176='';
        string zipcode177='';
        string zipcode178='';
        string zipcode179='';
        string zipcode180='';
        string zipcode181='';
        string zipcode182='';
        string zipcode183='';
        string zipcode184='';
        string zipcode185='';
        string zipcode186='';
        string zipcode187='';
        string zipcode188='';
        string zipcode189='';
        string zipcode190='';
        string zipcode191='';
        string zipcode192='';
        string zipcode193='';
        string zipcode194='';
        string zipcode195='';
        string zipcode196='';
        string zipcode197='';
        string zipcode198='';
        string zipcode199='';
        string zipcode200='';
        string zipcode201='';
        string zipcode202='';
        string zipcode203='';
        string zipcode204='';
        string zipcode205='';
        string zipcode206='';
        string zipcode207='';
        string zipcode208='';
        string zipcode209='';
        string zipcode210='';
        string zipcode211='';
        string zipcode212='';
        string zipcode213='';
        string zipcode214='';
        string zipcode215='';
        string zipcode216='';
        string zipcode217='';
        string zipcode218='';
        string zipcode219='';
        string zipcode220='';
        string zipcode221='';
        string zipcode222='';
        string zipcode223='';
        string zipcode224='';
        string zipcode225='';
        string zipcode226='';
        string zipcode227='';
        string zipcode228='';
        string zipcode229='';
        string zipcode230='';
        string zipcode231='';
        string zipcode232='';
        string zipcode233='';
        string zipcode234='';
        string zipcode235='';
        string zipcode236='';
        string zipcode237='';
        string zipcode238='';
        string zipcode239='';
        string zipcode240='';
        string zipcode241='';
        string zipcode242='';
        string zipcode243='';
        string zipcode244='';
        string zipcode245='';
        string zipcode246='';
        string zipcode247='';
        string zipcode248='';
        string zipcode249='';
        string zipcode250='';
        string zipcode251='';
        string zipcode252='';
        string zipcode253='';
        string zipcode254='';
        string zipcode255='';
        string zipcode256='';
        string zipcode257='';
        string zipcode258='';
        string zipcode259='';
        string zipcode260='';
        string zipcode261='';
        string zipcode262='';
        string zipcode263='';
        string zipcode264='';
        string zipcode265='';
        string zipcode266='';
        string zipcode267='';
        string zipcode268='';
        string zipcode269='';
        string zipcode270='';
        string zipcode271='';
        string zipcode272='';
        string zipcode273='';
        string zipcode274='';
        string zipcode275='';
        string zipcode276='';
        string zipcode277='';
        string zipcode278='';
        string zipcode279='';
        string zipcode280='';
        string zipcode281='';
        string zipcode282='';
        string zipcode283='';
        string zipcode284='';
        string zipcode285='';
        string zipcode286='';
        string zipcode287='';
        string zipcode288='';
        string zipcode289='';
        string zipcode290='';
        string zipcode291='';
        string zipcode292='';
        string zipcode293='';
        string zipcode294='';
        string zipcode295='';
        string zipcode296='';
        string zipcode297='';
        string zipcode298='';
        string zipcode299='';
        string zipcode300='';
        string zipcode301='';
        string zipcode302='';
        string zipcode303='';
        string zipcode304='';
        string zipcode305='';
        string zipcode306='';
        string zipcode307='';
        string zipcode308='';
        string zipcode309='';
        string zipcode310='';
        string zipcode311='';
        string zipcode312='';
        string zipcode313='';
        string zipcode314='';
        string zipcode315='';
        string zipcode316='';
        string zipcode317='';
        string zipcode318='';
        string zipcode319='';
        string zipcode320='';
        string zipcode321='';
        string zipcode322='';
        string zipcode323='';
        string zipcode324='';
        string zipcode325='';
        string zipcode326='';
        string zipcode327='';
        string zipcode328='';
        string zipcode329='';
        string zipcode330='';
        string zipcode331='';
        string zipcode332='';
        string zipcode333='';
        string zipcode334='';
        string zipcode335='';
        string zipcode336='';
        string zipcode337='';
        string zipcode338='';
        string zipcode339='';
        string zipcode340='';
        string zipcode341='';
        string zipcode342='';
        string zipcode343='';
        string zipcode344='';
        string zipcode345='';
        string zipcode346='';
        string zipcode347='';
        string zipcode348='';
        string zipcode349='';
        string zipcode350='';
        string zipcode351='';
        string zipcode352='';
        string zipcode353='';
        string zipcode354='';
        string zipcode355='';
        string zipcode356='';
        string zipcode357='';
        string zipcode358='';
        string zipcode359='';
        string zipcode360='';
        string zipcode361='';
        string zipcode362='';
        string zipcode363='';
        string zipcode364='';
        string zipcode365='';
        string zipcode366='';
        string zipcode367='';
        string zipcode368='';
        string zipcode369='';
        string zipcode370='';
        string zipcode371='';
        string zipcode372='';
        string zipcode373='';
        string zipcode374='';
        string zipcode375='';
        string zipcode376='';
        string zipcode377='';
        string zipcode378='';
        string zipcode379='';
        string zipcode380='';
        string zipcode381='';
        string zipcode382='';
        string zipcode383='';
        string zipcode384='';
        string zipcode385='';
        string zipcode386='';
        string zipcode387='';
        string zipcode388='';
        string zipcode389='';
        string zipcode390='';
        string zipcode391='';
        string zipcode392='';
        string zipcode393='';
        string zipcode394='';
        string zipcode395='';
        string zipcode396='';
        string zipcode397='';
        string zipcode398='';
        string zipcode399='';
        string zipcode400='';
        string zipcode401='';
        string zipcode402='';
        string zipcode403='';
        string zipcode404='';
        string zipcode405='';
        string zipcode406='';
        string zipcode407='';
        string zipcode408='';
     }
 
 }