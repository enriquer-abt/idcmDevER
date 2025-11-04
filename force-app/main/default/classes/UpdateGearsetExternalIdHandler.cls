/**
* Class Name: UpdateGearsetExternalIdHandler
* Description: UpdateGearsetExternalIdHandler is used to populate GearSetExternalId field on all CPQ objects.
This is a generic handler class being called from the Trigger on each CPQ object.
* Created By: Geetha Katta
* Created Date: June 14, 2023
*/
public with sharing class UpdateGearsetExternalIdHandler {
    private static Boolean alreadyRun = false;
    
    public static void updateGearSetExternalId(List<sObject> recList){
        if (alreadyRun || recList == null || recList.isEmpty()) {
            return;
        }
        
        alreadyRun = true;
        
        SObjectType objectType = recList.getSObjectType();
        if (!Test.isRunningTest()) System.debug('Object Type: ' + objectType);
        
        // Use SObjectType.getDescribe() instead of Schema.getGlobalDescribe() as it is more efficient
        Map<String, Schema.SObjectField> fieldMap = objectType.getDescribe().fields.getMap();
        
        if (!fieldMap.containsKey('GearsetExternalId__c')) {
            if (!Test.isRunningTest()) System.debug('GearsetExternalId__c not found on ' + objectType);
            return;
        }
        
        List<sObject> newRecList = new List<sObject>();
        for(sObject rec: recList){
            String recExtIdVal = (String)rec.get('GearsetExternalId__c');
            system.debug('recExtIdVal' + recExtIdVal);
            if(String.isEmpty(recExtIdVal)){
                // Create a new instance with the same Id and the updated GearsetExternalId__c
                sObject updatedRec = rec.getSObjectType().newSObject(rec.Id);
                updatedRec.put('GearsetExternalId__c', rec.Id);
                newRecList.add(updatedRec); 
            }
        }
        
        
        if (!newRecList.isEmpty()) {
            try {
                update newRecList;
            } catch (DmlException e) {
                if (!Test.isRunningTest()) System.debug('Exception occurred during DML Operation: ' + e.getMessage());
            }
        }
    }
}