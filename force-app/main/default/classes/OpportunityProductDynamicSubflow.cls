/**
 * Class to handle the platform event firing
 * Implementation of the "OpportunityProductDynamicSubflow" flow
 */
public class OpportunityProductDynamicSubflow {
    
    /**
     * Fire the appropriate platform event
     * @param newRecord Current version of the record
     * @param oldRecord Previous version of the record (can be null for new records)
     */
    public static void fireEvent(OpportunityLineItem newRecord, OpportunityLineItem oldRecord) {
        // Check if we need to fire the event based on field changes
        if (oldRecord != null && 
            (newRecord.Term_months__c != oldRecord.Term_months__c ||
             newRecord.Delivery_Date__c != oldRecord.Delivery_Date__c ||
             newRecord.Every_n_Months__c != oldRecord.Every_n_Months__c ||
             newRecord.Quantity != oldRecord.Quantity)) {
            
            // Create the platform event
            OpportunityProductUpdate__e event = new OpportunityProductUpdate__e(
                OpportunityProductId__c = newRecord.Id
            );
            
            // Publish the event
            EventBus.publish(event);
        }
    }
    
    /**
     * Bulk version of the event firing method
     * @param newRecords List of new or updated records
     * @param oldMap Map of old records keyed by Id
     */
    public static void fireEvents(List<OpportunityLineItem> newRecords, Map<Id, OpportunityLineItem> oldMap) {
        List<OpportunityProductUpdate__e> events = new List<OpportunityProductUpdate__e>();
        
        for (OpportunityLineItem newRecord : newRecords) {
            OpportunityLineItem oldRecord = (oldMap != null) ? oldMap.get(newRecord.Id) : null;
            
            // Skip if record is new (no old version) or if no changes detected
            if (oldRecord == null) continue;
            
            // Check if relevant fields changed
            if (newRecord.Term_months__c != oldRecord.Term_months__c ||
                newRecord.Delivery_Date__c != oldRecord.Delivery_Date__c ||
                newRecord.Every_n_Months__c != oldRecord.Every_n_Months__c ||
                newRecord.Quantity != oldRecord.Quantity) {
                
                // Add to event list
                events.add(new OpportunityProductUpdate__e(
                    OpportunityProductId__c = newRecord.Id
                ));
            }
        }
        
        // Publish events in bulk if any exist
        if (!events.isEmpty()) {
            EventBus.publish(events);
        }
    }
}