/*
* Class Name        : CloneQ2CProductsController
* Description       : Controller class for CloneQ2CWithProducts Aura Component - ARID-4214.
* Created By        : Geetha Katta
* Created Date      : April 28, 2020
* History Version   : Created (ARID-4214)
*/
public class CloneQ2CProductsController {
    /*******************************************************************************************************
    * @description : Method for Cloning Q2C With Products
    * @param       : Id of Source Q2C record and Q2C fields
    * @return      : Id of Cloned Q2C
    * 
    */
    @AuraEnabled 
    public static String cloneQ2CWithProducts(String sourceQ2CId,Quote_to_Contract__c clonedQ2C){
        //Intializing the Q2c Product object
        Quote_to_Contract_Product__c clonedQ2CProducts;
        // Query to get the cloned q2cproducts  
        String strQueryQ2CProds;
        //List to add the  q2cproducts 
       List<Quote_to_Contract_Product__c> listQ2CProducts = new List<Quote_to_Contract_Product__c>();
        
        Quote_to_Contract__c recQ2C = [SELECT Id, Account__c FROM Quote_to_Contract__c WHERE Id =: sourceQ2CId ];
        Account accRec  = [SELECT Id, Geography__c FROM Account WHERE Id =: recQ2C.Account__c ];
        String geographyLocation = accRec.Geography__c;
        /*Quote_to_Contract_Product__c productQ2C = [SELECT Id, Quote_to_Contract__c, Product__c FROM Quote_to_Contract_Product__c WHERE Quote_to_Contract__c = :sourceQ2CId];
        String prodId = productQ2C.Product__c;
        Product2 recProduct = [SELECT Id, Q2C_Ready_AUS__c, Q2C_Ready_EUR__c, Q2C_Ready_USA__c FROM Product2 WHERE Id =:prodId ];
        Boolean addQueryQ2CProds = true;
        
        if( (geographyLocation == 'AUS' && recProduct.Q2C_Ready_AUS__c == true) || (geographyLocation == 'EUR' && recProduct.Q2C_Ready_EUR__c == true) || (geographyLocation == 'USA' && recProduct.Q2C_Ready_USA__c == true) ){
            addQueryQ2CProds = false;
        } else {
            addQueryQ2CProds = true;
        }*/
        try{
            clonedQ2C.Id = null;
            clonedQ2C.Status__c = 'Not Submitted';
            insert clonedQ2C;
            strQueryQ2CProds = 'SELECT ';
            for(Schema.SObjectField queryForQ2cProduct : Schema.getGlobalDescribe().get('Quote_to_Contract_Product__c').getDescribe().fields.getMap().values()){
               strQueryQ2CProds+= queryForQ2cProduct+',';
            }
             strQueryQ2CProds= strQueryQ2CProds.removeEnd(',');
             strQueryQ2CProds+= ' FROM Quote_to_Contract_Product__c WHERE Quote_to_Contract__c = :sourceQ2CId';
            for(  Quote_to_Contract_Product__c q2cProducts : Database.query(strQueryQ2CProds)){
                Quote_to_Contract_Product__c productQ2C = [SELECT Id, Product__c FROM Quote_to_Contract_Product__c WHERE Id =: q2cProducts.Id];
                Product2 recProduct = [SELECT Id, Q2C_Ready_AUS__c, Q2C_Ready_EUR__c, Q2C_Ready_USA__c FROM Product2 WHERE Id =:productQ2C.Product__c ];
                Boolean addQueryQ2CProds = true;
                if( (geographyLocation == 'AUS' && recProduct.Q2C_Ready_AUS__c == false) || (geographyLocation == 'EUR' && recProduct.Q2C_Ready_EUR__c == false) || (geographyLocation == 'USA' && recProduct.Q2C_Ready_USA__c == false) ){
                    addQueryQ2CProds = false;
                } else {
                    addQueryQ2CProds = true;
                }
                if(addQueryQ2CProds == true){
                    clonedQ2CProducts = q2cProducts.clone(false,true,false,false);
                    clonedQ2CProducts.Quote_to_Contract__c = ClonedQ2C.Id;
                    clonedQ2CProducts.CurrencyIsoCode = ClonedQ2c.CurrencyIsocode;
                    listQ2CProducts.add(clonedQ2CProducts);
                }
            }
            if(!listQ2CProducts.isEmpty()){
                insert listQ2CProducts;
            }
            return clonedQ2C.Id;
        }
        catch(Exception clonedQ2CExc){
            system.debug('### exception: '+clonedQ2CExc.getMessage());
            system.debug('### stackTrace: '+clonedQ2CExc.getStackTraceString());
            throw clonedQ2cExc;
        }
    }
    @AuraEnabled
    public static List<RecType> getRecTypes(String pQ2CId){
        List<RecType> listRecTypes = new List<RecType>();
       	
        String recTypeId = getQ2CRecType(pQ2CId);
        for(RecordTypeInfo loopRecTypeInfo : Schema.getGlobalDescribe().get('Quote_to_Contract__c').getDescribe().getRecordTypeInfos()){
            if(loopRecTypeInfo.isAvailable() && loopRecTypeInfo.getName() != 'Master'){
                Boolean defaultVal = loopRecTypeInfo.getRecordTypeId()==recTypeId? true : false;
                listRecTypes.add(new RecType(loopRecTypeInfo.getRecordTypeId(),loopRecTypeInfo.getName(),defaultVal));
            }
        }
        return listRecTypes;
    }
    public class RecType{
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public String Name;
        @AuraEnabled
        public Boolean selected;
        public RecType(String Id,String Name,Boolean selected){
            this.Id = Id;
            this.Name = Name;
            this.selected = selected;
        }
    }
    @AuraEnabled
    public static String getQ2CRecType(String pQ2CId){
        return [SELECT RecordTypeId FROM Quote_to_Contract__c WHERE Id = :pQ2CId].RecordTypeId;
    }
}