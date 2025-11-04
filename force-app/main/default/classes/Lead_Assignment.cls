public class Lead_Assignment {
    //Main class used to assign ownership of leads.
    // Modification 20160908 to use Sales_Person_Lookup custom settings instead of CS_Account_Assignment
//---------------------Variables Definition Start-----------------------------//
    //Define the map of the Zip Code Mapping
    public Map<String, Zip_Code_Mapping__c> my_zip_map = new Map<String, Zip_Code_Mapping__c>();
        
    //Define the set of ID of users to search
    public Set<String> user_id_set = new Set<String>();

    //Define a Map of User Status
    public Map<String,Boolean> user_status_map = new Map<String,Boolean>();

    //Define the map to be used for the custom settings
    public Map<String, CS_Account_Assignment__c> my_cs_map = CS_Account_Assignment__c.getAll();
    public List<String> my_acct_cs_key_set = new List<String>(my_cs_map.keySet());
    
        
    //Define a set of Custom Settings with type TR (team role)
    public static Set<String> zm_field_set = new Set<String>();
     
    //Define var for the fields to query 
    public String fields = '';
    
    //Define the set of Zip Codes.... Set used to Search
    public Set<String> my_zip_set = new Set<String>();

    //Define Zip Code Mapping map
    public List<Zip_Code_Mapping__c> zcms = new List<Zip_Code_Mapping__c>();
    
    //Define Lead records
    public List<Lead> my_leads = new List<Lead>();
    
    //Define user field on Zip Code Mapping table (API Names)
    public set<String> my_user_fields = new Set<String>();
    
    //Assignment map (key:Account_Type__c+'-'+Primary_Product_Interest__c; value:Zipcode_Mapping_Field__c)
    public static Boolean assignment_map_cache_loaded = false;
    public static Map<string,string> assignment_map = new Map<string,string>();
    
//----------------------Variables Definition End -----------------------------//
 
//----------------------Common Utility Methods Start -------------------------// 
    //Get the Lead Records
    public List<Lead> fetch_leads(Set<id> lead_ids){
        List<Lead> leads = new List<Lead>();
        system.debug('**- lead_ids: '+lead_ids);
        leads = [SELECT Id, PostalCode, Product_Interest_Clean__c, Account_Type__c FROM Lead WHERE Id IN: lead_ids];
        system.debug('**- leads: '+leads);
        return leads;
    }

    public set<string> fetch_zip_set(List<Lead> my_leads){
        set<string> zip_set = new set<string>();
        if(my_leads.size()>0){
            for(Lead l : my_leads){
//                zip_set.add(l.PostalCode);          
//                if(l.PostalCode!=null && l.PostalCode.length()>0) zip_set.add(normalize_zip_code(l.PostalCode));          
                if(l.PostalCode!=null) zip_set.add(normalize_zip_code(l.PostalCode));          
            }
        }
        return zip_set;
    }
    
    
    //Get Zip Code Mapping records
    public Map<String, Zip_Code_Mapping__c> fetch_zcs_map(Set<String> zip_codes){
        Map<String,Zip_Code_Mapping__c> zcs_map = new Map<string,Zip_Code_Mapping__c>();

        Map<String,set<String>> my_string_map = new Map<String,Set<string>>(Account_Team_Assignment.verify_fields_v2('Zip_Code_Mapping__c',zm_field_set));  
        
        Set<String> ok_zm_field_set = my_string_map.get('query');
        my_user_fields = my_string_map.get('user_fields');
        system.debug('**- ok_zm_field_set: '+ok_zm_field_set);
        system.debug('**- my_user_fields: '+my_user_fields);
        
        //reset strings and prep query
        fields = '';
        String query = '';
        for(String st : ok_zm_field_set){
            fields += st + ', ';
        }
        fields += 'Zip_Code__c, ';
        fields += 'Name';
        query = 'SELECT '+ fields + ' FROM Zip_Code_Mapping__c WHERE Zip_Code__c IN: my_zip_set';
        system.debug('**- zip code query: '+query);
        
        //query zip code mapping
        try{
            zcms = Database.query(query);
        }catch(Exception ex){
            system.debug('**- zcm error: '+ex);
        }
        //system.debug('**- zcm: '+zcms);
        //Build Zip Map
        if(zcms.size()>0){
            for(Zip_Code_Mapping__c z:zcms){
                zcs_map.put(z.Zip_Code__c,z);
            }
        }
        return zcs_map;     
    }
    
    public Set<String> fetch_user_ids(Map<String, Zip_Code_Mapping__c> temp_zip_code_map){
        Set<String> user_ids = new Set<String>();
        Zip_Code_Mapping__c temp_zcm;
        string temp_string;
        for(String s:temp_zip_code_map.keyset()){
            temp_zcm = temp_zip_code_map.get(s);            
            for(string f:my_user_fields){
                temp_string = (string)temp_zcm.get(f);
                user_ids.add(temp_string);
            }
        }
        
        return user_ids;
    } 

    //Get the User status
    public Map<String,Boolean> fetch_users(Set<string> user_ids){
        List<User> my_users = new List<User>();
        Map<String,Boolean> user_map = new Map<string,Boolean>();
        my_users = [SELECT Id, IsActive FROM User WHERE Id IN: user_ids];
        if(my_users.size()>0){
            for(User u:my_users)
                user_map.put(u.id,u.IsActive);
        }
        return user_map;
    }
    
    public static void cache_assignment_map(){ //loads the assignment map AND the zm_field_set
        if(assignment_map_cache_loaded) return;
        //custom settings
        List<CS_Sales_Person_Lookup__c> settings = new List<CS_Sales_Person_Lookup__c>();
        //set of account types listed in the custom settings
        Set<String> accountTypes = new Set<String>();
        //set of Product Interests listed in the custom setting
        Set<String> ppis = new Set<String>();    

        //populate the set of accountTypes and set of ppis
        settings = CS_Sales_Person_Lookup__c.getAll().values();
        for(CS_Sales_Person_Lookup__c setting:settings){
           /* if(setting.Account_Type__c != null){
                //split string by commas
                for(String accountType:setting.Account_Type__c.split(',')){
                    if(accountType != null && accountType != ''){
                        accountTypes.add(accountType);
                    }
                }
            }*/
            if(setting.Primary_Product_Interest__c!=null){
                for(String ppi:Setting.Primary_Product_Interest__c.split(',')){
                    if(ppi!=null & ppi!=''){
                        ppis.add(ppi);
                    }
                }
            }
            if(setting.Zipcode_Mapping_Field__c!=null){
                zm_field_set.add(setting.Zipcode_Mapping_Field__c);     
            }
        }
        system.debug('**- accountTypes: '+accountTypes);
        system.debug('**- ppis: '+ppis);
        system.debug('**- zm_field_set: '+zm_field_set);
        
        //populate map
        string k; //key~ accountType-ppi
        //for(string accountType:accountTypes){
            //system.debug('**- accountType: '+accountType);
            for(string ppi:ppis){
                //system.debug('**- ppi: '+ppi);
                k=ppi;
                //system.debug('**- k: '+k);
                for(CS_Sales_Person_Lookup__c s:settings){
                    if(s.Primary_Product_Interest__c!=null){
                        if(s.Primary_Product_Interest__c.contains(ppi) && !assignment_map.containsKey(k)){
                            assignment_map.put(k,s.Zipcode_Mapping_Field__c);
                            //system.debug('**- zmf: '+s.Zipcode_Mapping_Field__c);
                        }
                    }   
                }                
            }
        
        system.debug('**- assignment_map size: '+assignment_map.size());
        assignment_map_cache_loaded=true;
    }

    public string normalize_zip_code(string zc){
        if(zc.length()>5 && zc.indexOf('-')>3) zc =zc.left(zc.indexOf('-')); 
        if(zc.length()<=5 && zc.indexOf('-')==-1) zc = ('00000'+zc).substring(zc.length());
        system.debug('** zc: '+zc);        
        return zc;
    }    
//----------------------Common Utility Methods End ---------------------------// 
//----------------------Common Method Start ----------------------------------//
    public void commun_method(Set<id> lead_ids){
        //get leads
        my_leads = fetch_leads(lead_ids);
        system.debug('**- my_leads: '+my_leads);
        //get the zip code set
        my_zip_set=fetch_zip_set(my_leads);
        system.debug('**- my_zip_set: '+my_zip_set);
        //load assignment map
        cache_assignment_map();
        //get the zip code mapping
        my_zip_map=fetch_zcs_map(my_zip_set);
        system.debug('**- my_zip_map: '+my_zip_map);
        //get user ids
        user_id_set=fetch_user_ids(my_zip_map);
        system.debug('**- user_id_set: '+user_id_set);
        //get user status
        user_status_map=fetch_users(user_id_set);
        system.debug('**- user_status_map: '+user_status_map);
    }
//----------------------Common Method end ----------------------------------//

//----------------------USA Main Method Start --------------------------------// 
    //usa_main Method
    
    public void usa_main_lead_assignment(Set<id> lead_ids){
        //method for the assignment of leads to USA
        commun_method(lead_ids);
        //loop through the leads assign ownership
        List<Lead> leads_to_update = new List<Lead>();
        for(Lead l:my_leads){
            String owner_field_name;
            String owner_id;
            Boolean lead_update = false;
            if(l.PostalCode!=null){
                String n_zc= normalize_zip_code(l.PostalCode); //normalized zip code
                
                if(my_zip_map.containskey(n_zc)){
                    if(assignment_map.containsKey(l.Product_Interest_Clean__c)){
                        owner_field_name=assignment_map.get(l.Product_Interest_Clean__c);
                        system.debug('**- owner_field_name: '+owner_field_name);
                        if(owner_field_name!=null){
                            //system.debug('**- owner_field_name is not NULL');
                            owner_id =(String)my_zip_map.get(n_zc).get(owner_field_name);
                        }
                        If(owner_id!=null){
                            if(user_status_map.get(Owner_id) && !lead_update){
                                l.OwnerId =(String)my_zip_map.get(n_zc).get(owner_field_name); 
                                //system.debug('**- k: '+ l.Account_Type__c+'-'+l.Product_Interest_Clean__c);
                                //system.debug('**- v: '+ owner_field_name);
                                l.Reassign_Ownership__c=false;
                                lead_update = true;
                            } 
                        }                   
                    }
                    else if(!lead_update){
                       l.OwnerId = system.label.Lead_Default_Owner;
                       l.Reassign_Ownership__c=false;
                       lead_update = true; 
                    }
                      
                }else if(!lead_update){
                       l.OwnerId = system.label.Lead_Default_Owner;
                       l.Reassign_Ownership__c=false;
                       lead_update = true; 
                    }

            }else if(!lead_update){
                       l.OwnerId = system.label.Lead_Default_Owner;
                       l.Reassign_Ownership__c=false;
                       lead_update = true; 
                    } 
                    if(lead_update)
                        leads_to_update.add(l);
        
        } 
        
        
        if(leads_to_update.size()>0){
            try{
                update leads_to_update;
            }catch(Exception ex){
                system.debug('**- lead error: '+ex);
            }
        }
        
    }
//------------------------USA Main Method end---------------------------------//    
    
//----------------------AHM Method Start -------------------------------------// 
    //AHM Method
/*
    public void ahm_lead_assignment(Set<id> lead_ids){
        //method for the assignment of leads for Tapestry (AHM)
        commun_method(lead_ids);
        //loop through the leads assign ownership
        List<Lead> leads_to_update = new List<Lead>();
        for(Lead l:my_leads){
            String owner_field_name;
            String owner_id;
            Boolean lead_update = false;
            
            if(my_zip_map.containskey(l.PostalCode)){
                //AHM
                owner_field_name = my_cs_map.get('TR_AHM_ABP').Zip_Map_Field__c;
                owner_id =(String)my_zip_map.get(l.PostalCode).get(owner_field_name);
                If(owner_id!=null){
                    if(user_status_map.get(Owner_id) && !lead_update){
                        l.OwnerId =(String)my_zip_map.get(l.PostalCode).get(owner_field_name); 
                        system.debug('**- Lead Owner Id(AHM): '+l.OwnerId);
                        l.Reassign_Ownership__c=false;
                        lead_update = true;
                    } 
                }    
                if(lead_update)
                    leads_to_update.add(l);
            }
        }
        if(leads_to_update.size()>0){
            try{
                update leads_to_update;
            }catch(Exception ex){
                system.debug('**- lead error: '+ex);
            }
        }
        
    }
//--------------------AHM Method END------------------------------------------//
*/    
        
}