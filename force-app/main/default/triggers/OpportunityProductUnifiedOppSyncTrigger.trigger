trigger OpportunityProductUnifiedOppSyncTrigger on OpportunityLineItem (after insert, after update, after delete) {
    
    System.debug('OpportunityProductUnifiedOppSyncTrigger fired - Context: ' + 
                 (Trigger.isInsert ? 'INSERT' : Trigger.isUpdate ? 'UPDATE' : 'DELETE'));
    
    Set<Id> affectedOpportunityIds = new Set<Id>();
    Boolean hasSignificantChanges = false;
    
    if (Trigger.isDelete) {
        // For deletes, always process
        for (OpportunityLineItem item : Trigger.old) {
            affectedOpportunityIds.add(item.OpportunityId);
        }
        hasSignificantChanges = true;
        
    } else if (Trigger.isInsert) {
        // For inserts, always process
        for (OpportunityLineItem item : Trigger.new) {
            affectedOpportunityIds.add(item.OpportunityId);
        }
        hasSignificantChanges = true;
        
    } else if (Trigger.isUpdate) {
        // For updates, check if there were meaningful changes
        for (OpportunityLineItem newItem : Trigger.new) {
            OpportunityLineItem oldItem = Trigger.oldMap.get(newItem.Id);
            
            // Check for quantity changes
            Decimal oldQty = oldItem.Quantity != null ? oldItem.Quantity : 0;
            Decimal newQty = newItem.Quantity != null ? newItem.Quantity : 0;
            
            // Check for price changes
            Decimal oldPrice = oldItem.UnitPrice != null ? oldItem.UnitPrice : 0;
            Decimal newPrice = newItem.UnitPrice != null ? newItem.UnitPrice : 0;
            
            // Check for product changes
            Boolean productChanged = oldItem.Product2Id != newItem.Product2Id;
            
            if (oldQty != newQty || oldPrice != newPrice || productChanged) {
                affectedOpportunityIds.add(newItem.OpportunityId);
                hasSignificantChanges = true;
                System.debug('Significant change detected on OpportunityLineItem ' + newItem.Id + 
                           ': Qty(' + oldQty + '→' + newQty + '), Price(' + oldPrice + '→' + newPrice + ')');
            }
        }
    }
    
    System.debug('Affected opportunities: ' + affectedOpportunityIds.size() + ', Has significant changes: ' + hasSignificantChanges);
    
    if (affectedOpportunityIds.isEmpty() || !hasSignificantChanges) {
        System.debug('No significant changes detected, skipping Hub sync');
        return;
    }
    
    // Get the opportunities that have Hub links
    List<Opportunity> linkedOpportunities = [
        SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount
        FROM Opportunity 
        WHERE Id IN :affectedOpportunityIds
        AND Unified_Hub_Opportunity__c != null
        AND Probability > 0
    ];
    
    System.debug('Found ' + linkedOpportunities.size() + ' linked opportunities affected by OpportunityLineItem changes');
    
    if (!linkedOpportunities.isEmpty()) {
        // FIXED: Call the sync method ONCE with all affected opportunities
        // This prevents multiple SOQL queries for the same Hub
        OpportunityUnifiedOppSync.recreateProductsOnParent(linkedOpportunities);
    }
}