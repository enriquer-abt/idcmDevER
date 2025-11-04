public class QuoteToContractHandler {

        /*******************************************************************************************************
    * @description : Method to default pricebook on order for custom Account
    * @param       : null
    * @return      : void
    * 
    */
    
    public static void quoteToContractOrderUpdate(List<Quote_to_Contract__c> lstOrders, Map<Id,Quote_to_Contract__c> oldOrders){
        
      for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)lstOrders){
            String accId = qtc.Account__c;
            Account relacc = [select id, Geography__c, EUR_Price_List__c,Sales_Organization__c from Account where Id =: accId];
            String accgeography = relacc.Geography__c ;
            
           
            Quote_to_Contract__c oldQtc = oldOrders.get(qtc.ID);
          if( (qtc.Opportunity__c != oldQtc.Opportunity__c || (qtc.Account__c != oldQtc.Account__c)) &&  accgeography == 'EUR' )  {
                defaultPriceBookForEUOrders(lstOrders);
            } 
            if ((qtc.Distributor_Name__c != oldQtc.Distributor_Name__c) && (accgeography == 'USA' || accgeography == 'AUS')){
                populatePricebookIdOnQ2C(lstOrders); 
            }
            
        }
    }
    
    
    
    public static void quoteToContractOrder(List<Quote_to_Contract__c> lstOrders){
        
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)lstOrders){
            String accId = qtc.Account__c;
            Account relacc = [select id, Geography__c from Account where Id =: accId];
            String accgeography = relacc.Geography__c ;
            if(accgeography == 'EUR'){
                defaultPriceBookForEUOrders(lstOrders);
            }
            if(accgeography == 'USA' || accgeography == 'AUS'){
                populatePricebookIdOnQ2C(lstOrders);
            }
        }
    }
    
    public static void defaultPriceBookForEUOrders(List<Quote_to_Contract__c> lstOrders){
        Set<ID> accIDs = new Set<ID>();
        set<ID> oppIDs = new Set<ID>();
        Set<String> priceBookNames = new Set<String>();
        Set<id> oppPriceBookids = new Set<id>();
        Map<String,ID> mapPbIdWithPbName = new Map<String,ID>();
        Map<Id,String> mapAccountIdWithPriceBookName = new Map<Id,String>();
        Map<Id,String> mapoppIdWithPriceBookName = new Map<Id,String>();
        Map<Id, Id> mapQTCIDsWithAccIDs = new Map<ID,ID>();
        Map<id,String> lstSalesOrgs = new Map<id,String>();
        Map<String,id> mapAccidAndSalesorgPricebooks = new Map<String,Id>();
        Map<Id,string> mapaccIDsWithListPriceBookIDs = new Map<id,string>();
         
         Map<Id,RecordType> recordTypeIdRecordTypeMap = new Map<Id,RecordType>([select id,DeveloperName from RecordType where SobjectType ='Quote_to_contract__c']);
         Map<String,String> pricebookNamePricebookIdMapEUR = new Map<String,String>();
        for(Pricebook2 pb : [select id, name from Pricebook2]){
            pricebookNamePricebookIdMapEUR.put(pb.name,pb.Id);
        }
       
        //get the account Ids into a set
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)Trigger.new){
                        if(recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'EUR_Approved_Pricing_Request' || 
                        recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'EUR_Pricing_Request_Quote'||
                        recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'EUR_Pricing_Request_Contracted'||       
                        recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'EUR_Pricing_Request_Non_Contracted'){
             accIDs.add(qtc.Account__c);
             oppIDs.add(qtc.Opportunity__c);
                }
        }
        
        //get the pricebook id from opp 
        For(Opportunity opp : [select id,Pricebook2Id from Opportunity where Id IN: oppIDs]){
            oppPriceBookids.add(opp.Pricebook2Id);
            if(opp.Pricebook2Id != null)
                        mapoppIdWithPriceBookName.put(opp.id,opp.Pricebook2Id);
        }
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)Trigger.new){
            
            if(mapoppIdWithPriceBookName.containsKey(qtc.Opportunity__c)){
                qtc.Pricebook_ID__c = mapoppIdWithPriceBookName.get(qtc.Opportunity__c);
            }else if(qtc.Distributor_Name__c=='DIRECT SALE'){
              mapQTCIDsWithAccIDs.put(qtc.id,qtc.Account__c);
            }else if (qtc.Distributor_Name__c!='DIRECT SALE' && pricebookNamePricebookIdMapEUR.containskey(qtc.Distributor_Name__c) ){
             qtc.Pricebook_ID__c = pricebookNamePricebookIdMapEUR.get(qtc.Distributor_Name__c);  
            } 
        }
        
           Map<string,string> options = new Map<String,String>();
       Schema.DescribeFieldResult fieldResult = Account.Sales_Organization__c.getDescribe();
       List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
       for( Schema.PicklistEntry f : ple)
       {
               options.put(f.getValue(),f.getLabel() );
             system.debug('label '+f.getLabel() + ' value ' + f.getValue());
       }     
        
         for(Account acc : [SELECT Id,EUR_Price_List__c,Sales_Organization__c FROM Account WHERE ID IN: accIDs ]){
            System.debug('-- acc.EUR_Price_List__c ' + acc.EUR_Price_List__c);
             mapaccIDsWithListPriceBookIDs.put(acc.id,options.get(acc.Sales_Organization__c));
             
             if(acc.EUR_Price_List__c != null){
             mapAccountIdWithPriceBookName.put(acc.Id,acc.EUR_Price_List__c);
                 System.debug('-- account eur price list field verification');
             }
             else{
                 lstSalesOrgs.put(acc.id,options.get(acc.Sales_Organization__c));
                 System.debug('-- account salesorg field verification');
             
             }
             System.debug('-- acc.Sales_Organization__c ' + acc.Sales_Organization__c);
        }
        
        
        
       For(Pricebook2 pb : [select id, name from Pricebook2 where Name IN:lstSalesOrgs.values() 
                                                                    or Name IN: mapAccountIdWithPriceBookName.values()
                                                                    or Name In:mapaccIDsWithListPriceBookIDs.values()]){
            mapAccidAndSalesorgPricebooks.put(pb.name,pb.id);
            system.debug('-- price book name ' + pb.name );
        }
        
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)Trigger.new){
         //  List_Pricebook_ID__c is no longer used.So removing the references from HelperClass- ARID-4400
       /* if(mapaccIDsWithListPriceBookIDs.get(qtc.Account__c) != null)
            qtc.List_Pricebook_ID__c = mapAccidAndSalesorgPricebooks.get(mapaccIDsWithListPriceBookIDs.get(qtc.Account__c));*/
            
            //get the pricebook name from account where Geography is EUR
            system.debug(' qtc id ' + qtc.Id);
            if(mapQTCIDsWithAccIDs.containsKey(qtc.Id)){
                System.debug('-- mapQTCIDsWithAccIDs.containsKey(qtc.Id)');
                if(mapAccountIdWithPriceBookName.containsKey(qtc.Account__c))
                    qtc.Pricebook_ID__c =  mapAccidAndSalesorgPricebooks.get(mapAccountIdWithPriceBookName.get(qtc.Account__c));  
                else{
                        System.debug('-- lstSalesOrgs.get(qtc.Account__c)' + lstSalesOrgs.get(qtc.Account__c));
                    system.debug(' value '+ mapAccidAndSalesorgPricebooks.get(lstSalesOrgs.get(qtc.Account__c)) );
                    if(lstSalesOrgs.get(qtc.Account__c) != null && mapAccidAndSalesorgPricebooks.get(lstSalesOrgs.get(qtc.Account__c)) != null)  
                            qtc.Pricebook_ID__c = mapAccidAndSalesorgPricebooks.get(lstSalesOrgs.get(qtc.Account__c));
                }
                
            }
       
      
        }
    }
    
    //
    public static void populatePricebookIdOnQ2C(List<Quote_to_Contract__c> lstOrders){
        
        Map<String,String> pricebookNamePricebookIdMap = new Map<String,String>();
        for(Pricebook2 pb : [select id, name from Pricebook2]){
            pricebookNamePricebookIdMap.put(pb.name,pb.Id);
        }
        Set<ID> accIDs = new Set<ID>();
        set<ID> oppIDs = new Set<ID>();
         Set<id> oppPriceBookids = new Set<id>();
        Map<Id,String> mapoppIdWithPriceBookName = new Map<Id,String>();
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)lstOrders){
             accIDs.add(qtc.Account__c);
             oppIDs.add(qtc.Opportunity__c);
        }
        Map<Id,RecordType> recordTypeIdRecordTypeMap = new Map<Id,RecordType>([select id,DeveloperName from RecordType where SobjectType ='Quote_to_contract__c']);
        Map<Id,Account> accountIdAccountMap = new Map<Id,Account>([select id,Name,Geography__c, EUR_Price_List__c from Account where Id in:accIDs]);
       // List<Quote_to_Contract__c> usQ2CRecords = new List<Quote_to_Contract__c>();
        For(Opportunity opp : [select id,Pricebook2Id from Opportunity where Id IN: oppIDs]){
            oppPriceBookids.add(opp.Pricebook2Id);
            if(opp.Pricebook2Id != null)
                        mapoppIdWithPriceBookName.put(opp.id,opp.Pricebook2Id);
        }
        
        for(Quote_to_Contract__c qtc : (List<Quote_to_Contract__c>)lstOrders){
            //USA Process
            System.debug('recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).Name:'+recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName);
            if(recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'Pricing_Request_Contracted' || 
                recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'Pricing_Request_Non_Contracted' || 
               recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'Pricing_Request_Quote'){
                   
                //  List_Pricebook_ID__c is no longer used.So removing the references from HelperClass- ARID-4400
                     /*if(accountIdAccountMap.get(qtc.Account__c) != null)
                     qtc.List_Pricebook_ID__c = pricebookNamePricebookIdMap.get('Standard Price Book');*/
                     
                     if(qtc.Distributor_Name__c=='DIRECT SALE'){
                         System.debug('Inside Direct Sale USA');
                         qtc.Pricebook_ID__c = pricebookNamePricebookIdMap.get('Abbott DIRECT Price Book');
                     }else{
                         System.debug('Inside other USA');
                         qtc.Pricebook_ID__c = pricebookNamePricebookIdMap.get(qtc.Distributor_Name__c);
                     }
            }
            
                     
            //AUS Process
            if(recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'AUS_Approved_Pricing_Request' || 
                recordTypeIdRecordTypeMap.get(qtc.RecordTypeId).DeveloperName == 'AUS_Pricing_Request'){
                    If(accountIdAccountMap.get(qtc.Account__c).Geography__c == 'AUS'){
                        if(mapoppIdWithPriceBookName.containsKey(qtc.Opportunity__c)){
                         qtc.Pricebook_ID__c = mapoppIdWithPriceBookName.get(qtc.Opportunity__c);
                          }
                        else if(qtc.Distributor_Name__c=='DIRECT SALE'){
                         System.debug('Inside Direct Sale AUS');
                         qtc.Pricebook_ID__c = pricebookNamePricebookIdMap.get('Abbott AU & NZ Pricebook');
                          }else{
                         System.debug('Inside other AUS');
                         qtc.Pricebook_ID__c = pricebookNamePricebookIdMap.get(qtc.Distributor_Name__c);
                     }
                   }
                }
           
            }
        }
    }