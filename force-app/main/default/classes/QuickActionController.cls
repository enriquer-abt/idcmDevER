/*
* Class Name        : QuickActionController
* Description       : Controller class for Q2cQuickAction Aura Component.
* Created By        : Sumanta Das
* Created Date      : May 21, 2019
* History Version   : Created
*/
public class QuickActionController {
    
    public static Map<Id, String> recordtypemap {get;set;}
    
    /*******************************************************************************************************
    * @description : Method to get Opportunity record type
    * @param       : API name of Object as a string
    * @return      : List of RecordType
    * 
    */
    /*@AuraEnabled        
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
        
    }*/
    @AuraEnabled        
    public static List<RecordType> fetchRecordTypeValues(String sObjectAPIName, String oppId){
        List<Quote_to_Contract__c> q2cRec = new List<Quote_to_Contract__c>();
        q2cRec = [SELECT Id, Opportunity__c FROM Quote_to_Contract__c where Opportunity__c =: oppId];
        if(q2cRec.isEmpty() || q2cRec.size() < 5){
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
        } else {
            return null;
        }
    }
    
    /*******************************************************************************************************
    * @description : Method to get Opportunity record
    * @param       : record Id, fields to query as string and Object API name
    * @return      : Opportunity record
    * 
    */
    @AuraEnabled        
    public static Opportunity getContactDetails(Id sObjectId, String sourceObjectField, String sourceObject){
        String soqlQuery = 'SELECT '+sourceObjectField+' FROM '+sourceObject+' WHERE ID =: sObjectId';
        
        return database.query(soqlQuery);
    }

}