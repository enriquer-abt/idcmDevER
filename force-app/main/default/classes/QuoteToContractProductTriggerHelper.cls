public class QuoteToContractProductTriggerHelper {
    //ARID-2914
    public static Boolean runQ2CBeforeTriggerOnce = false;
    public static Boolean runQ2CAfterTriggerOnce = false;
   
    public static void calculateROIOnQ2CProducts(set<Id> q2cIds, Map<Id,Quote_to_Contract_Product__c> newMap,Boolean isDeleteTrigger, Boolean isInsertTrigger, List<Quote_to_Contract_Product__c> newQtCproducts){
        Map<Id,Map<String,List<Quote_to_Contract_Product__c>>> q2cToQ2CProducts = new Map<Id,Map<String,List<Quote_to_Contract_Product__c>>>();
        List<Quote_to_Contract_Product__c> updateQ2CProdList = new List<Quote_to_Contract_Product__c>();
        Map<Id,RecordType> q2cProductsRecordTypeMap =new Map<Id,RecordType>( [select id,Name from RecordType where sobjecttype ='Quote_to_Contract_Product__c']);
        Set<Id> productIds = new Set<Id>();
        Quote_to_Contract_Product__c[] q2cProducts = [select Id,
                                                          Quote_to_Contract__c,
                                                          Product__r.Family,
                                                          Quantity__c ,
                                                          Product__r.MPA_ROI_Addend__c,
                                                          SYS_MPA_ROI_Addend__c ,
                                                          RecordType.Name 
                                                          from 
                                                          Quote_to_Contract_Product__c 
                                                          where 
                                                          Quote_to_Contract__c in : q2cIds];
       
            
        for( Quote_to_Contract_Product__c q2cProduct:q2cProducts){
            String prodFamilyName = q2cProduct.Product__r.Family;
           
            productIds.add(q2cProduct.Product__c);
            if(q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c) == null)
                q2cToQ2CProducts.put(q2cProduct.Quote_to_Contract__c,new Map<String,List<Quote_to_Contract_Product__c>>());
            
            if(q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).get(prodFamilyName) == null)
                q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).put(prodFamilyName,new List<Quote_to_Contract_Product__c>());
            
            q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).get(prodFamilyName).add(q2cProduct);
        }
        
        if(isInsertTrigger){
            
            for( Quote_to_Contract_Product__c q2cProduct:newQtCproducts){
                productIds.add(q2cProduct.Product__c);
               
            }
            Map<Id,Product2> prodMapForFamily = new Map<Id,Product2>([select id,Family,MPA_ROI_Addend__c from Product2 where Id in:productIds]);
            System.debug('prodMapForFamily::'+prodMapForFamily);
            for( Quote_to_Contract_Product__c q2cProduct:newQtCproducts){
                String prodFamilyName = prodMapForFamily.get(q2cProduct.Product__c).Family;
                if(q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c) == null)
                    q2cToQ2CProducts.put(q2cProduct.Quote_to_Contract__c,new Map<String,List<Quote_to_Contract_Product__c>>());
                
                if(q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).get(prodFamilyName) == null)
                    q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).put(prodFamilyName,new List<Quote_to_Contract_Product__c>());
                
                q2cToQ2CProducts.get(q2cProduct.Quote_to_Contract__c).get(prodFamilyName).add(q2cProduct);
            }
            System.debug('q2cToQ2CProducts>>'+q2cToQ2CProducts);
            
            for(Id q2cId : q2cToQ2CProducts.keySet()){
                for(String prodFamilyName : q2cToQ2CProducts.get(q2cId).keySet()){
                    Quote_to_Contract_Product__c[] meterProducts = new List<Quote_to_Contract_Product__c>();
                    Double mpaROI = 0.0;
                    for(Quote_to_Contract_Product__c q2cProd:q2cToQ2CProducts.get(q2cId).get(prodFamilyName)){
                        System.debug('q2cProd::'+q2cProd);
                        if(q2cProductsRecordTypeMap.get(q2cProd.recordTypeid).Name == 'Reagent Rental Equipment'){
                            meterProducts.add(q2cProd);
                            System.debug('meterProduct::'+q2cProd);
                        }
                        System.debug('q2cProd.SYS_MPA_ROI_Addend__c ::'+q2cProd.Product__r.MPA_ROI_Addend__c );
                        Decimal quantity = q2cProd.Quantity__c;
                        
                        if(newMap!=null && newMap.get(q2cProd.Id)!=null){
                            quantity = newMap.get(q2cProd.Id).Quantity__c;
                        }
                        System.debug('quantity ::'+quantity );
                        System.debug('prodMapForFamily::'+prodMapForFamily);
                        System.debug('prodMapForFamily.get(q2cProd.Product__c)::'+prodMapForFamily.get(q2cProd.Product__c));
                        System.debug('prodMapForFamily.get(q2cProd.Product__c).MPA_ROI_Addend__c::'+ prodMapForFamily.get(q2cProd.Product__c).MPA_ROI_Addend__c);
                        Decimal mpaROIAddend = prodMapForFamily.get(q2cProd.Product__c).MPA_ROI_Addend__c == null ? 
                                                0 : 
                                                prodMapForFamily.get(q2cProd.Product__c).MPA_ROI_Addend__c; 
                        mpaROI = mpaROI + ( mpaROIAddend  * quantity ) ;
                    }
                    
                    System.debug('isDeleteTrigger:'+isDeleteTrigger);
                    System.debug('newMap:'+newMap);
                    if(!meterProducts.isEmpty()){
                        for(Quote_to_Contract_Product__c meterProduct : meterProducts){
                            System.debug('meterProduct::'+meterProduct);
                            if(meterProduct.Id == null){
                                System.debug('Meter Product being inserted - '+meterProduct.Id+' with value '+mpaROI);
                                meterProduct.SYS_MPA_ROI_Balance__c  = mpaROI;
                            }else{
                                System.debug('Meter Product being updated - '+meterProduct.Id+' with value '+mpaROI);
                                meterProduct.SYS_MPA_ROI_Balance__c  = mpaROI;
                                updateQ2CProdList.add(meterProduct);
                            } 
                        }
                    }
                }
            }
            
        }else{
            
            System.debug('q2cToQ2CProducts>>'+q2cToQ2CProducts);
            
            
            for(Id q2cId : q2cToQ2CProducts.keySet()){
                for(String prodFamilyName : q2cToQ2CProducts.get(q2cId).keySet()){
                    Quote_to_Contract_Product__c[] meterProducts = new List<Quote_to_Contract_Product__c>();
                    Double mpaROI = 0.0;
                    for(Quote_to_Contract_Product__c q2cProd:q2cToQ2CProducts.get(q2cId).get(prodFamilyName)){
                        System.debug('q2cProd::'+q2cProd);
                        if(q2cProd.recordType.name == 'Reagent Rental Equipment'){
                            meterProducts.add(q2cProd);
                            System.debug('meterProduct::'+q2cProd);
                        }
                        System.debug('q2cProd.SYS_MPA_ROI_Addend__c ::'+q2cProd.Product__r.MPA_ROI_Addend__c );
                        Decimal quantity = q2cProd.Quantity__c;
                        
                        if(newMap!=null && newMap.get(q2cProd.Id)!=null){
                            quantity = newMap.get(q2cProd.Id).Quantity__c;
                        }
                        System.debug('quantity ::'+quantity );
                        Decimal mpaROIAddend = q2cProd.Product__r.MPA_ROI_Addend__c == null ? 
                                                0 : 
                                                q2cProd.Product__r.MPA_ROI_Addend__c; 
                        mpaROI = mpaROI + (mpaROIAddend  * quantity ) ;
                        
                        
                    }
                    
                    System.debug('isDeleteTrigger:'+isDeleteTrigger);
                    System.debug('newMap:'+newMap);
                    if(!meterProducts.isEmpty()){
                        for(Quote_to_Contract_Product__c meterProduct : meterProducts){
                            System.debug('meterProduct::'+meterProduct);
                            if(!isDeleteTrigger && newMap!=null && newMap.get(meterProduct.Id)!=null && meterProduct.Id != null){
                                System.debug('Meter Product being updated via List - '+meterProduct.Id+' with value '+mpaROI);
                                newMap.get(meterProduct.Id).SYS_MPA_ROI_Balance__c  = mpaROI;
                            }else if(meterProduct.Id == null){
                                System.debug('Meter Product being inserted - '+meterProduct.Id+' with value '+mpaROI);
                                meterProduct.SYS_MPA_ROI_Balance__c  = mpaROI;
                            }else{
                                System.debug('Meter Product being updated - '+meterProduct.Id+' with value '+mpaROI);
                                meterProduct.SYS_MPA_ROI_Balance__c  = mpaROI;
                                updateQ2CProdList.add(meterProduct);
                            } 
                        }
                    }
                }
            }
        }
        if(!updateQ2CProdList.isEmpty())
            update updateQ2CProdList;
    }
    public static void includeProductCodesfromLineItem(set<Id> q2cIds, List<Quote_to_Contract_Product__c> modifiedq2clineitems){
        system.debug('Entered product codes');
        Set<String> productcodes = new Set<String>();
        List<String> listCodes = new List<String>();
        String includeProductCodes;
    
                Quote_to_Contract__c q2c = [select Id, Includes_Product_Codes__c from Quote_to_Contract__c where id in:q2cids];   
                List<Quote_to_Contract_Product__c> q2cprod = [SELECT Id, Product__r.Productcode FROM Quote_to_Contract_Product__c WHERE Quote_to_Contract__c = :q2c.Id ];
                 system.debug('q2cprod'+q2cprod);
                    if (q2cprod.size()>0 && q2cprod.size()<=25){
                      for(Quote_to_Contract_Product__c q2cprods:q2cprod){
                       productcodes.add(q2cprods.Product__r.Productcode);
                       system.debug('productcodes'+productcodes);
                     }
                 listCodes.addAll(productcodes);
                 includeProductCodes = string.join(listCodes, ', ');
                 q2c.Includes_Product_Codes__c  = includeProductcodes;
              } else if (q2cprod.size()>25) {
                  q2c.Includes_Product_Codes__c  = 'OVER 25 CODES, TOO MANY TO LIST';
            
              } else {
                   q2c.Includes_Product_Codes__c  = '';
              }
              
              update q2c; 
                 
     }  
        

    
        
        
    
}