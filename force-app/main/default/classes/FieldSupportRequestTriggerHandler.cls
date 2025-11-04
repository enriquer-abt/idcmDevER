public class FieldSupportRequestTriggerHandler extends TriggerHandler {
    public void handler(List<Field_Support_Request__c> newFieldSupportRequest, Map<Id,Field_Support_Request__c> oldMap){
     Id navRecordtypeID = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('USA_NAVICA_Onboard_Request').getRecordTypeId();
      system.debug('navRecordtypeID '+navRecordtypeID );
       for(Field_Support_Request__c fr : newFieldSupportRequest){
               Field_Support_Request__c oldfieldsupportrequest = oldMap.get(fr.Id);
                if(fr.Access_Request_Status__c != oldfieldsupportrequest.Access_Request_Status__c && fr.Access_Request_Status__c == 'Access Requested - CONNECT' && fr.RecordTypeId == navRecordtypeID ){
               FieldSupportRequestCallout.frIntegrationupdate(fr.id);
           }
       }
     
   }
     public void afterinserthandler(List<Field_Support_Request__c> newFieldSupportRequest){
      Id navRecordtypeID = Schema.SObjectType.Field_Support_Request__c.getRecordTypeInfosByDeveloperName().get('USA_NAVICA_Onboard_Request').getRecordTypeId();
        system.debug('navRecordtypeID '+navRecordtypeID ); 
        for(Field_Support_Request__c fr : newFieldSupportRequest){
            if(fr.Access_Request_Status__c == 'Access Requested - CONNECT' && fr.RecordTypeId == navRecordtypeID){
              FieldSupportRequestCallout.frIntegrationupdate(fr.id);
            }
       }
     }
    

}