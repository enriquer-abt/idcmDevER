public class Q2CProductQuickActionController {
    
    public static Map<Id, String> recordtypemap {get;set;}
    
    /*******************************************************************************************************
    * @description : Method to get record type
    * @param       : API name of Object as a string
    * @return      : List of RecordType
    * 
    */
    @AuraEnabled        
    public static List<RecordType> fetchRecordTypeValues(String sObjectAPIName){
        List<RecordType> rtNames = new List<RecordType>();
        SObjectType sObjType = ((SObject) Type.forName(sObjectAPIName).newInstance()).getSObjectType();
        List<Schema.RecordTypeInfo> recordtypes = sObjType.getDescribe().getRecordTypeInfos();
        recordtypemap = new Map<Id, String>();
        for(RecordTypeInfo rt : recordtypes){
            
            if(rt.isAvailable() && rt.isMaster() == false){
                rtNames.add(new RecordType(Id = rt.getRecordTypeId(),Name = rt.getName()));
            }
        }        
        return rtNames;
    }
    
    @AuraEnabled        
    public static String getOppLineItems(Id sObjectId){
        Quote_to_Contract__c q2c = new Quote_to_Contract__c();
        List<OpportunityLineItem> oppLineItemList = New List<OpportunityLineItem>();
        
        q2c = [SELECT ID,Opportunity__c FROM Quote_to_Contract__c WHERE ID =: sObjectId];
        oppLineItemList = [Select ID, UnitPrice, Quantity,
                           Product2Id,Product2.ProductCode, Product2.Name, OpportunityId 
                           FROM OpportunityLineItem WHERE OpportunityId =: q2c.Opportunity__c];
        List<q2cProductWrapper> q2cWrapList = new List<q2cProductWrapper>();
        q2cProductWrapper q2cwrap;
        for(OpportunityLineItem oliObj: oppLineItemList){
            q2cwrap = new q2cProductWrapper(oliObj,'',0);
            q2cWrapList.add(q2cwrap);
        }
        return System.JSON.serialize(q2cWrapList);
    }
    
    @AuraEnabled
    public static String saveQ2CProducts(String q2cwrap, String sObjectId){
        String msg;
        Quote_to_Contract_Product__c tempQ2CProd = new Quote_to_Contract_Product__c();
        List<Quote_to_Contract_Product__c> q2cProdListToCreate = new List<Quote_to_Contract_Product__c>();
        List<q2cProductWrapper> q2cwrapList = new List<q2cProductWrapper>();
        q2cwrapList = (List<q2cProductWrapper>) System.JSON.deserialize(q2cwrap, List<q2cProductWrapper>.class);
        Id profileId= userinfo.getProfileId();
		String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        
        for(q2cProductWrapper q2cProd: q2cwrapList){
            tempQ2CProd = new Quote_to_Contract_Product__c();
            tempQ2CProd.Quote_to_Contract__c = sObjectId;
            tempQ2CProd.Product__c = q2cProd.oppLineItem.Product2Id;
            tempQ2CProd.Quantity__c = q2cProd.oppLineItem.Quantity;
            tempQ2CProd.End_User_Price_per_Kit__c = q2cProd.oppLineItem.UnitPrice;
            tempQ2CProd.RecordtypeID = q2cProd.recordTypeId;
            if(!profileName.contains('EUR')){
                tempQ2CProd.Distributor_Margin_PCT__c = q2cProd.distMargin;
            }
            q2cProdListToCreate.add(tempQ2CProd);
        }
        
        if(!q2cProdListToCreate.isEmpty()){
            try{
                insert q2cProdListToCreate;
                msg='Q2C Products created Successfully!';
            } catch(exception e){
                throw new AuraHandledException('Darn it! Something went wrong: '+ e.getMessage());
            }
        }
        return msg;
    }
}