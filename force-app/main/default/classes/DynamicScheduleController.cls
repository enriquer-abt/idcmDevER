public with sharing class DynamicScheduleController {
    
    @AuraEnabled(cacheable=true)
    public static List<Dynamic_Schedule__c> getRelatedSchedules(Id parentRecordId) {
            List<Dynamic_Schedule__c> ds = new List<Dynamic_Schedule__c>();

                    ds = [
                        SELECT Id, Name, Date__c, Qty_Kits_or_Assets__c, Schedule_Revenue__c, Withdrawn__c,CurrencyIsoCode 
                        FROM Dynamic_Schedule__c 
                        WHERE Opportunity_Product__c = :parentRecordId AND Opportunity_Product__c!=null  ORDER BY Date__c ASC
                    ];
                
            return ds;

       }

    @AuraEnabled(cacheable=true)
    public static OpportunityLineItem getOpportunityLineItem(Id recordId) {
        
        return [
            SELECT Id, Delivery_Date__c, Quantity, Term_months__c, Every_N_Months__c 
            FROM OpportunityLineItem 
            WHERE Id = :recordId
            LIMIT 1
        ];
    }

    @AuraEnabled
    public static void saveScheduleData(List<Dynamic_Schedule__c> schedules) {
        try {
            update schedules;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Id createNewRecord(String scheduleDate, Integer qtyKitsOrAssets, Boolean withdrawn, String name, Id opportunityProductId) {
        try {
            // Create a new instance of the Dynamic Schedule object
            Dynamic_Schedule__c newRecord = new Dynamic_Schedule__c();
            // Set the fields
            newRecord.Date__c = Date.valueOf(scheduleDate);
            newRecord.Qty_Kits_or_Assets__c = qtyKitsOrAssets;
            newRecord.Withdrawn__c = withdrawn;
            newRecord.Name = name;
            newRecord.Opportunity_Product__c = opportunityProductId;
            
            // Insert the new record
            insert newRecord;
            
            // Return the record ID
            return newRecord.Id;
        } catch (Exception e) {
            throw new AuraHandledException('Error creating record: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void deleteRecords(List<Id> recordIds) {
        try {
            if(recordIds != null || !recordIds.isEmpty()) {
            // Delete the records with the provided IDs
            delete [SELECT Id FROM Dynamic_Schedule__c WHERE Id IN :recordIds];}
        } catch (Exception e) {
            throw new AuraHandledException('Error deleting records: ' + e.getMessage());
        }
    }
}