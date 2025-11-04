public with sharing class MultiEditTableController {
    @AuraEnabled
    public static void submitRecords(List<Dynamic_Schedule__c> records, Boolean isNew) {
        if (isNew) {
            // Insert new records
            try {
                OpportunityProductDynamicScheduleHandler.skipSchedules = true;
                insert records;
                OpportunityProductDynamicScheduleHandler.skipSchedules = false;
            } catch (DmlException e) {
                // Handle insert error
                throw new AuraHandledException('Error inserting new records: ' + e.getMessage());
            }
        } else {
            // Update existing records
            try {
                OpportunityProductDynamicScheduleHandler.skipSchedules = true;
                update records;
                OpportunityProductDynamicScheduleHandler.skipSchedules = false;
            } catch (DmlException e) {
                // Handle update error
                throw new AuraHandledException('Error updating records: ' + e.getMessage());
            }
        }
    }

    @AuraEnabled
    public static void insertNewRecords(List<Map<String, Object>> records) {
        // List to hold new SObjects to be inserted
        List<SObject> sObjectsToInsert = new List<SObject>();

        for (Map<String, Object> record : records) {
            // Dynamically create the SObject based on the apiName provided from the LWC
            String sObjectApiName = (String) record.get('apiName');
            
            if (sObjectApiName != null) {
                SObject newRecord = (SObject) Type.forName('Schema.' + sObjectApiName).newInstance();
                
                // Remove the apiName field as it's not part of the SObject schema
                record.remove('apiName');

                String dateValue = (String) record.get('Date__c');
                if (dateValue == null || String.isBlank(dateValue)) {
                    continue; 
                }
                OpportunityLineItem oppProd = [
                    SELECT CurrencyIsoCode 
                    FROM OpportunityLineItem 
                    WHERE Id = :((String)record.get('Opportunity_Product__c')) 
                    LIMIT 1
                ];
                String oppCurrency = oppProd.CurrencyIsoCode;
                newRecord.put('CurrencyIsoCode', oppCurrency);
                // Populate the fields of the SObject, but exclude Schedule_Revenue__c
                for (String fieldName : record.keySet()) {
                    if (fieldName == 'Schedule_Revenue__c') {
                        // Skip this field
                        continue;
                    }

                    Object fieldValue = record.get(fieldName);

                    // Handle Date fields (convert from String to Date)
                    if (fieldName.endsWith('__c') && fieldName == 'Date__c' && fieldValue != null) {
                        // Convert String to Date
                        newRecord.put(fieldName, Date.valueOf((String) fieldValue));
                    } else {
                        // For other fields, assign directly
                        newRecord.put(fieldName, fieldValue);
                    }
                }

                // Add the newly created SObject to the list
                sObjectsToInsert.add(newRecord);
            }
        }

        // Perform bulk insert operation for all new records
        if (!sObjectsToInsert.isEmpty()) {
            try {
                insert sObjectsToInsert; // Bulk insert for efficiency
            } catch (DmlException e) {
                throw new AuraHandledException('Error inserting new records: ' + e.getMessage());
            }
        }
    }

    
    @RemoteAction
    public static void submitRecordsVF(String records) {
        system.debug(records);
    }

    @AuraEnabled
    public static void updateTotalQuantityOnParent(Id opportunityProductId, Decimal totalQuantity,List<Id> deletiondIds) {
        // Set static variable to bypass custom logic
        
        OpportunityProductDynamicScheduleHandler.skipSchedules = true;

        // Fetch the Opportunity Product to be updated
        OpportunityLineItem opportunityProduct = [SELECT Id,staticReschedule__c,SkipDynamicSchedule__c, Quantity,unitprice,Delivery_Date__c,(Select id,Date__c from Dynamic_Schedules__r where id NOT IN:deletiondIds  order by Date__c asc limit 1) FROM OpportunityLineItem WHERE Id = :opportunityProductId LIMIT 1];

        // Update the total quantity
        opportunityProduct.staticReschedule__c=false;
        opportunityProduct.SkipDynamicSchedule__c=true;
        opportunityProduct.Quantity = totalQuantity;
        opportunityProduct.unitprice= opportunityProduct.unitprice;
        opportunityProduct.Delivery_Date__c = opportunityProduct.Dynamic_Schedules__r.isEmpty() ? opportunityProduct.Delivery_Date__c : opportunityProduct.Dynamic_Schedules__r[0].Date__c;

        try {
            // Update the opportunity product with the new total quantity
            update opportunityProduct;
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating total quantity: ' + e.getMessage());
        } finally {
            // Reset the static variable after the update
             OpportunityProductDynamicScheduleHandler.skipSchedules = false;
        }
    }
}