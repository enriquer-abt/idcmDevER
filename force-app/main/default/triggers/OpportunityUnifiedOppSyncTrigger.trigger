trigger OpportunityUnifiedOppSyncTrigger on Opportunity (before insert, after update, after delete) {
    
    if (Trigger.isBefore && Trigger.isInsert) {
        // Handle CPQ Amendment Hub Linking in BEFORE INSERT
        // This allows us to modify the records before they're inserted
        OpportunityUnifiedOppSync.linkCPQAmendmentsToHub(Trigger.new);
        
    } else if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            List<Opportunity> linkedOpportunities = new List<Opportunity>();
            List<Opportunity> clearedHubOpportunities = new List<Opportunity>();
            List<Opportunity> refreshHubOpportunities = new List<Opportunity>();
            
            for (Opportunity opp : Trigger.new) {
                Opportunity oldOpp = Trigger.oldMap.get(opp.Id);
                
                // Check for Refresh_Hub__c checkbox being checked
                if (!oldOpp.Refresh_Hub__c && opp.Refresh_Hub__c) {
                    refreshHubOpportunities.add(opp);
                }
                
                // Detect cleared Unified_Hub_Opportunity__c reference
                if (oldOpp.Unified_Hub_Opportunity__c != null && opp.Unified_Hub_Opportunity__c == null) {
                    clearedHubOpportunities.add(opp);
                }
                
                // Include opportunities linked to Hub with probability > 0
                // Any opportunity type can be Contribute (non-Claim) or Claim
                if (opp.Unified_Hub_Opportunity__c != null && 
                    ((opp.Deal_Type__c != 'Unified Deal - Claim' && opp.Probability > 0) || 
                     (opp.Deal_Type__c == 'Unified Deal - Claim' && opp.Probability > 0))) {
                    linkedOpportunities.add(opp);
                }
            }
            
            // Process Hub refresh requests first
            if (!refreshHubOpportunities.isEmpty()) {
                OpportunityUnifiedOppSync.refreshHubCalculations(refreshHubOpportunities);
            }
            
            // Process linked opportunities (Contribute and Claim)
            if (!linkedOpportunities.isEmpty()) {
                OpportunityUnifiedOppSync.recreateProductsOnParent(linkedOpportunities);
            }
            
            // Handle cleared Hub references
            if (!clearedHubOpportunities.isEmpty()) {
                OpportunityUnifiedOppSync.handleClearedHubReference(clearedHubOpportunities, Trigger.oldMap);
            }
            
        } else if (Trigger.isDelete) {
            // Get products from deleted opportunities
            List<OpportunityLineItem> deletedProducts = [
                SELECT Id, Product2Id, Quantity, Opportunity.Unified_Hub_Opportunity__c, Opportunity.Deal_Type__c 
                FROM OpportunityLineItem 
                WHERE OpportunityId IN :Trigger.oldMap.keySet()
            ];
            
            // Collect Hub IDs that need refreshing due to deleted linked opportunities
            Set<Id> affectedHubIds = new Set<Id>();
            for (Opportunity deletedOpp : Trigger.old) {
                if (deletedOpp.Unified_Hub_Opportunity__c != null) {
                    affectedHubIds.add(deletedOpp.Unified_Hub_Opportunity__c);
                }
            }
            
            // Handle deleted products using existing method
            if (!deletedProducts.isEmpty()) {
                OpportunityUnifiedOppSync.handleDeletedProducts(deletedProducts);
            }
            
            // For additional safety, force refresh affected Hubs
            if (!affectedHubIds.isEmpty()) {
                OpportunityUnifiedOppSync.refreshHubsAfterDeletion(affectedHubIds);
            }
        }
    }
}