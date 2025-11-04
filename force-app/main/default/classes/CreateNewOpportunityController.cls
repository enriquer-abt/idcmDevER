/*
* Class Name        : CreateNewOpportunityController
* Description       : Controller class for CreateNewOpportunity Aura Component.
* Created By        : Narendra Singh 
* Created Date      : May 10, 2019
* History Version   : Created
*/
public class CreateNewOpportunityController {
    public static Map<Id, String> recordtypemap {get;set;}
    
    /*******************************************************************************************************
    * @description : Method to get Opportunity record type
    * @param       : null
    * @return      : List of RecordType
    * 
    */
    @AuraEnabled        
    public static List<RecordType> fetchRecordTypeValues(){
        List<RecordType> rtNames = new List<RecordType>();
        List<Schema.RecordTypeInfo> recordtypes = Opportunity.SObjectType.getDescribe().getRecordTypeInfos();    
        recordtypemap = new Map<Id, String>();
        for(RecordTypeInfo rt : recordtypes){
            
            if(rt.isAvailable() && rt.isMaster() == false){
                rtNames.add(new RecordType(Id = rt.getRecordTypeId(),Name = rt.getName()));
            }
        }        
        return rtNames;
    }
    
    /*******************************************************************************************************
    * @description : Method to get Contact details
    * @param       : Contact id
    * @return      : Contact Record
    * 
    */
    @AuraEnabled        
    public static Contact getContactDetails(Id contactId){
        return [SELECT Id,AccountId FROM Contact WHERE Id =: contactId];
    }
    
    /*******************************************************************************************************
    * @description : Method to get Account details
    * @param       : Id
    * @return      : Account Record
    * 
    */
    @AuraEnabled
    public static Account getAccountDetails(Id accountId){
        return [SELECT Id FROM ACCOUNT WHERE Id =: accountId];
    }
}