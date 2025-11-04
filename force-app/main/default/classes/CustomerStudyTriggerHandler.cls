/*
* Class Name        : CustomerStudyTriggerHandler
* Description       : Trigger Handler class for CustomerStudyTrigger trigger
* Created By        : Geetha Katta
* Created Date      : Nov 18th, 2020
* Updated By:       : Felix Markman : ARID-7835
* Updated Date:     : May 23, 2023
* History Version   : Created
*/
public class CustomerStudyTriggerHandler extends TriggerHandler{
     public void handler(List<Customer_Study__c> newCustomerStudy, Map<Id,Customer_Study__c> oldMap){
         Id navRecordtypeID = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('X2020_NAVICA_Implementation_Study').getRecordTypeId();
           for(Customer_Study__c cs : newCustomerStudy){
                   Customer_Study__c oldcuststudy = oldMap.get(cs.Id);
                    if(cs.Request_Type__c != oldcuststudy.Request_Type__c && cs.Request_Status__c == 'Access Requested' && cs.RecordTypeId == navRecordtypeID ){
                  CustomerStudyCallout.csIntegrationupdate(cs.id);
                }
           }
     }
     public void afterinserthandler(List<Customer_Study__c> newCustomerStudy){
      Id navRecordtypeID = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('X2020_NAVICA_Implementation_Study').getRecordTypeId();
       for(Customer_Study__c cs :newCustomerStudy){
            if(cs.Request_Status__c == 'Access Requested' && cs.RecordTypeId == navRecordtypeID){
              CustomerStudyCallout.csIntegrationupdate(cs.id);
            }
       }
     }
     public void beforeInsertHandler(List<Customer_Study__c> newCustomerStudy){
       Id cmEURRecordtypeID = Schema.SObjectType.Customer_Study__c.getRecordTypeInfosByDeveloperName().get('CM_EUR_Segmentation_Update').getRecordTypeId();
       List<Customer_Study__c> existingCustomerStudyRecords = [SELECT Id, RecordTypeId, Account__c FROM Customer_Study__c WHERE RecordTypeId =: cmEURRecordtypeID AND Account__c <> null];
       Set<Id> accountSet = new Set<Id>();
       for(Customer_Study__c csR : existingCustomerStudyRecords){
           accountSet.add(csR.Account__c);
       }
       System.debug('existingCustomerStudyRecords size ' + existingCustomerStudyRecords.size());
       for(Customer_Study__c cs :newCustomerStudy){
            if(cs.RecordTypeId == cmEURRecordtypeID && accountSet.contains(cs.Account__c) && existingCustomerStudyRecords.size() > 0){
            System.debug('cs.account: ' + cs.Account__c);
               // check if current cs has account that exists in list above
               cs.addError('A Customer Study with Record Type CM EUR Segmentation Update already exists. Only one such record is allowed at a time.');
            }
       }
     }
}