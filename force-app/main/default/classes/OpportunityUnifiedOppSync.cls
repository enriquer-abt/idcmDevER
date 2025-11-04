/**
 * @description       : 
 * @author            : sreenath Tella
 * @group             : 
 * @last modified on  : 09-11-2025
 * @last modified by  : sreenath Tella
**/
public class OpportunityUnifiedOppSync {
    
    // Constants for opportunity types
    private static final String TYPE_CLAIM = 'Unified Deal - Claim';
    // Note: Any opportunity with Unified_Hub_Opportunity__c populated that is NOT a Claim is considered a Contribute
    
    // Static variable to prevent recursive execution
    private static Boolean isExecuting = false;

    public static void recreateProductsOnParent(List<Opportunity> opportunities) {
        // Prevent recursive calls
        if (isExecuting) {
            System.debug('Preventing recursive call to recreateProductsOnParent');
            return;
        }
        isExecuting = true;
        Set<Id> hubOpportunityIds = new Set<Id>();
        Set<Id> linkedOpportunityIds = new Set<Id>();

        for (Opportunity opp : opportunities) {
            if (opp.Unified_Hub_Opportunity__c != null) {
                hubOpportunityIds.add(opp.Unified_Hub_Opportunity__c);
                linkedOpportunityIds.add(opp.Id);
            }
        }

        if (hubOpportunityIds.isEmpty()) {
            return;
        }

        // Get all contributing opportunities
        List<Opportunity> contributeOpportunities = [
            SELECT Id, Probability, Amount, Unified_Hub_Opportunity__c, Deal_Type__c
            FROM Opportunity 
            WHERE Unified_Hub_Opportunity__c IN :hubOpportunityIds
        ];

        // Calculate weighted probabilities and amounts
        Map<Id, Decimal> hubOpportunityProbabilities = new Map<Id, Decimal>();
        Map<Id, Decimal> hubOpportunityAmounts = new Map<Id, Decimal>();

        for (Opportunity contributeOpp : contributeOpportunities) {
            Id hubId = contributeOpp.Unified_Hub_Opportunity__c;
            Decimal amount = contributeOpp.Amount != null ? contributeOpp.Amount : 0;
            Decimal probability = contributeOpp.Probability != null ? contributeOpp.Probability : 0;

            Decimal currentAmount = hubOpportunityAmounts.get(hubId);
            currentAmount = currentAmount != null ? currentAmount : 0;
            hubOpportunityAmounts.put(hubId, currentAmount + amount);

            Decimal currentProb = hubOpportunityProbabilities.get(hubId);
            currentProb = currentProb != null ? currentProb : 0;
            hubOpportunityProbabilities.put(hubId, currentProb + (probability * amount));
        }

        // Update Hub opportunity probabilities
        List<Opportunity> hubUpdates = new List<Opportunity>();
        for (Id hubId : hubOpportunityProbabilities.keySet()) {
            Decimal totalAmount = hubOpportunityAmounts.get(hubId);
            if (totalAmount > 0) {
                hubUpdates.add(new Opportunity(
                    Id = hubId,
                    Probability = hubOpportunityProbabilities.get(hubId) / totalAmount
                ));
            }
        }

        if (!hubUpdates.isEmpty()) {
            update hubUpdates;
        }

        // Get all Contribute and Claim products and Hub products in single queries
        List<OpportunityLineItem> linkedProducts = [
            SELECT Id, Product2Id, Quantity, UnitPrice, 
                   Opportunity.Unified_Hub_Opportunity__c, 
                   Opportunity.Deal_Type__c,
                   Opportunity.LastModifiedDate
            FROM OpportunityLineItem 
            WHERE Opportunity.Unified_Hub_Opportunity__c IN :hubOpportunityIds
            ORDER BY Opportunity.LastModifiedDate DESC
        ];

        List<OpportunityLineItem> hubProducts = [
            SELECT Id, Product2Id, Quantity, UnitPrice, OpportunityId 
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :hubOpportunityIds
        ];

        // Calculate aggregated quantities and collect pricing from Contribute opportunities
        Map<Id, Map<Id, Decimal>> hubProductQuantities = new Map<Id, Map<Id, Decimal>>();
        Map<Id, Map<Id, Decimal>> hubProductPricing = new Map<Id, Map<Id, Decimal>>();
        Map<Id, Map<Id, DateTime>> hubProductPricingDate = new Map<Id, Map<Id, DateTime>>();
        Map<Id, Map<Id, Decimal>> hubProductContributeQuantities = new Map<Id, Map<Id, Decimal>>();
        
        // Process each individual opportunity's products first (to handle CPQ amendments)
        Map<Id, List<OpportunityLineItem>> productsByOpportunity = new Map<Id, List<OpportunityLineItem>>();
        for (OpportunityLineItem linkedProduct : linkedProducts) {
            Id oppId = linkedProduct.OpportunityId;
            if (!productsByOpportunity.containsKey(oppId)) {
                productsByOpportunity.put(oppId, new List<OpportunityLineItem>());
            }
            productsByOpportunity.get(oppId).add(linkedProduct);
        }
        
        // Process each opportunity individually to handle duplicates within that opportunity
        for (Id oppId : productsByOpportunity.keySet()) {
            List<OpportunityLineItem> oppProducts = productsByOpportunity.get(oppId);
            
            System.debug('Processing opportunity ' + oppId + ' with ' + oppProducts.size() + ' products');
            
            // Handle duplicate products within THIS opportunity only
            Map<Id, OpportunityLineItem> consolidatedProducts = consolidateProductsWithinOpportunity(oppProducts);
            
            // Now process the consolidated products for Hub aggregation
            for (OpportunityLineItem consolidatedProduct : consolidatedProducts.values()) {
                processConsolidatedProductForHub(consolidatedProduct, hubProductQuantities, hubProductPricing, 
                                               hubProductPricingDate, hubProductContributeQuantities);
            }
        }

        // Create map of existing Hub products for efficient lookup
        Map<String, OpportunityLineItem> existingHubProducts = new Map<String, OpportunityLineItem>();
        for (OpportunityLineItem hubProduct : hubProducts) {
            String key = hubProduct.OpportunityId + '-' + hubProduct.Product2Id;
            existingHubProducts.put(key, hubProduct);
        }

        // Process Hub product updates, new products, and products to zero out or delete
        List<OpportunityLineItem> updatedHubProducts = new List<OpportunityLineItem>();
        List<OpportunityLineItem> newHubProducts = new List<OpportunityLineItem>();
        List<OpportunityLineItem> hubProductsToZero = new List<OpportunityLineItem>();
        List<OpportunityLineItem> hubProductsToDelete = new List<OpportunityLineItem>();

        // First, handle products that have contributors
        for (Id hubId : hubProductQuantities.keySet()) {
            for (Id productId : hubProductQuantities.get(hubId).keySet()) {
                String key = hubId + '-' + productId;
                Decimal newQty = hubProductQuantities.get(hubId).get(productId);
                Decimal contributeQty = hubProductContributeQuantities.get(hubId).get(productId);
                contributeQty = contributeQty != null ? contributeQty : 0;
                Decimal newPrice = hubProductPricing.get(hubId).get(productId);
                newPrice = newPrice != null ? newPrice : 0;
                
                OpportunityLineItem existingProduct = existingHubProducts.get(key);
                
                if (existingProduct != null) {
                    // Update existing product with quantity and pricing
                    // Ensure quantity never goes below 0 (floor at 0)
                    Decimal finalQty = newQty < 0 ? 0 : newQty;
                    
                    if (finalQty > 0) {
                        existingProduct.Quantity = finalQty;
                        existingProduct.UnitPrice = newPrice;
                        updatedHubProducts.add(existingProduct);
                    } else if (contributeQty == 0) {
                        // No Contribute quantity remains - DELETE the product
                        hubProductsToDelete.add(existingProduct);
                    } else {
                        // Contribute quantity exists but net quantity is 0 (or negative, floored to 0) due to Claims
                        existingProduct.Quantity = 0;
                        existingProduct.UnitPrice = newPrice;
                        hubProductsToZero.add(existingProduct);
                    }
                } else if (newQty > 0) {
                    // Create new product with pricing from Contribute opportunities
                    // Floor quantity at 0 (though this shouldn't be negative for new products)
                    Decimal finalQty = newQty < 0 ? 0 : newQty;
                    if (finalQty > 0) {
                        newHubProducts.add(new OpportunityLineItem(
                            OpportunityId = hubId,
                            Product2Id = productId,
                            Quantity = finalQty,
                            UnitPrice = newPrice
                        ));
                    }
                }
            }
        }

        // Second, handle existing Hub products that no longer have any contributors
        for (OpportunityLineItem existingHubProduct : hubProducts) {
            String key = existingHubProduct.OpportunityId + '-' + existingHubProduct.Product2Id;
            
            // If this Hub product is not in our calculated quantities, it means no contributors remain
            if (!hubProductQuantities.containsKey(existingHubProduct.OpportunityId) ||
                !hubProductQuantities.get(existingHubProduct.OpportunityId).containsKey(existingHubProduct.Product2Id)) {
                
                // DELETE this Hub product since no contributors remain
                hubProductsToDelete.add(existingHubProduct);
            }
        }

        // Perform DML operations
        List<OpportunityLineItem> allUpdates = new List<OpportunityLineItem>();
        allUpdates.addAll(updatedHubProducts);
        allUpdates.addAll(newHubProducts);
        allUpdates.addAll(hubProductsToZero);
        
        if (!allUpdates.isEmpty()) {
            upsert allUpdates;
        }
        
        // DELETE products that no longer have any Contribute contributors
        if (!hubProductsToDelete.isEmpty()) {
            delete hubProductsToDelete;
        }

        // Update Claim products with Hub pricing (only Claim products get pricing updates)
        List<OpportunityLineItem> updatedClaimProducts = new List<OpportunityLineItem>();
        for (OpportunityLineItem linkedProduct : linkedProducts) {
            if (linkedProduct.Opportunity.Deal_Type__c == TYPE_CLAIM) {
                String key = linkedProduct.Opportunity.Unified_Hub_Opportunity__c + '-' + linkedProduct.Product2Id;
                OpportunityLineItem hubProduct = existingHubProducts.get(key);
                
                if (hubProduct != null) {
                    linkedProduct.UnitPrice = hubProduct.UnitPrice;
                    updatedClaimProducts.add(linkedProduct);
                }
            }
        }

        if (!updatedClaimProducts.isEmpty()) {
            update updatedClaimProducts;
        }

        // FIXED: Only set Incremental_Kit_Qty_Offset__c for CONTRIBUTE opportunities
        // Claim opportunities should NOT have their offset modified
        Set<Id> contributeOppIds = new Set<Id>();
        for (Opportunity opp : opportunities) {
            // Any opportunity linked to Hub that is NOT a Claim is considered Contribute
            if (opp.Unified_Hub_Opportunity__c != null && 
                opp.Deal_Type__c != TYPE_CLAIM) {
                contributeOppIds.add(opp.Id);
            }
        }

        if (!contributeOppIds.isEmpty()) {
            List<OpportunityLineItem> contributeProducts = [
                SELECT Id, Quantity, OpportunityId
                FROM OpportunityLineItem 
                WHERE OpportunityId IN :contributeOppIds
            ];

            List<OpportunityLineItem> updatedContributeProducts = new List<OpportunityLineItem>();
            for (OpportunityLineItem product : contributeProducts) {
                product.Incremental_Kit_Qty_Offset__c = product.Quantity != null ? -product.Quantity : 0;
                updatedContributeProducts.add(product);
            }

            if (!updatedContributeProducts.isEmpty()) {
                update updatedContributeProducts;
            }
        }
    }

    public static void refreshHubCalculations(List<Opportunity> hubOpportunities) {
        // Prevent recursive calls
        if (isExecuting) {
            System.debug('Preventing recursive call to refreshHubCalculations');
            return;
        }
        
        // This method is called when Refresh_Hub__c is checked on Hub opportunities
        Set<Id> hubIds = new Set<Id>();
        List<Opportunity> hubsToUncheck = new List<Opportunity>();
        
        for (Opportunity hubOpp : hubOpportunities) {
            if (hubOpp.Refresh_Hub__c) {
                hubIds.add(hubOpp.Id);
                // Prepare to uncheck the Refresh_Hub__c field
                hubsToUncheck.add(new Opportunity(
                    Id = hubOpp.Id,
                    Refresh_Hub__c = false
                ));
            }
        }
        
        if (hubIds.isEmpty()) {
            return;
        }
        
        System.debug('Refreshing Hub calculations for ' + hubIds.size() + ' Hub opportunities');
        
        // Find all opportunities linked to these Hubs
        List<Opportunity> allLinkedOpportunities = [
            SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount, LastModifiedDate
            FROM Opportunity 
            WHERE Unified_Hub_Opportunity__c IN :hubIds
            AND Probability > 0
        ];
        
        System.debug('Found ' + allLinkedOpportunities.size() + ' linked opportunities for Hub refresh');
        
        // Clear existing Hub products first for a clean refresh
        List<OpportunityLineItem> existingHubProducts = [
            SELECT Id 
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :hubIds
        ];
        
        if (!existingHubProducts.isEmpty()) {
            delete existingHubProducts;
            System.debug('Deleted ' + existingHubProducts.size() + ' existing Hub products for refresh');
        }
        
        // Reset Hub probabilities to 0
        List<Opportunity> hubsToResetProb = new List<Opportunity>();
        for (Id hubId : hubIds) {
            hubsToResetProb.add(new Opportunity(
                Id = hubId,
                Probability = 0
            ));
        }
        
        if (!hubsToResetProb.isEmpty()) {
            update hubsToResetProb;
            System.debug('Reset probabilities for ' + hubsToResetProb.size() + ' Hub opportunities');
        }
        
        // Now recalculate everything using the standard logic
        if (!allLinkedOpportunities.isEmpty()) {
            recreateProductsOnParent(allLinkedOpportunities);
            System.debug('Recalculated Hub products for ' + allLinkedOpportunities.size() + ' linked opportunities');
        }
        
        // Finally, uncheck the Refresh_Hub__c checkbox
        if (!hubsToUncheck.isEmpty()) {
            update hubsToUncheck;
            System.debug('Unchecked Refresh_Hub__c for ' + hubsToUncheck.size() + ' Hub opportunities');
        }
    }

    public static void refreshHubsAfterDeletion(Set<Id> hubIds) {
        // Prevent recursive calls
        if (isExecuting) {
            System.debug('Preventing recursive call to refreshHubsAfterDeletion');
            return;
        }
        
        if (hubIds.isEmpty()) {
            return;
        }
        
        System.debug('Refreshing ' + hubIds.size() + ' Hubs after opportunity deletion');
        
        // Find all remaining opportunities linked to these Hubs
        List<Opportunity> remainingLinkedOpportunities = [
            SELECT Id, Unified_Hub_Opportunity__c, Deal_Type__c, Probability, Amount, LastModifiedDate
            FROM Opportunity 
            WHERE Unified_Hub_Opportunity__c IN :hubIds
            AND Probability > 0
        ];
        
        // Group opportunities by Hub
        Map<Id, List<Opportunity>> oppsByHub = new Map<Id, List<Opportunity>>();
        for (Opportunity opp : remainingLinkedOpportunities) {
            Id hubId = opp.Unified_Hub_Opportunity__c;
            if (!oppsByHub.containsKey(hubId)) {
                oppsByHub.put(hubId, new List<Opportunity>());
            }
            oppsByHub.get(hubId).add(opp);
        }
        
        // Process each Hub
        for (Id hubId : hubIds) {
            List<Opportunity> hubOpps = oppsByHub.get(hubId);
            
            if (hubOpps == null || hubOpps.isEmpty()) {
                // No remaining linked opportunities - clear Hub completely
                List<OpportunityLineItem> hubProductsToDelete = [
                    SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :hubId
                ];
                if (!hubProductsToDelete.isEmpty()) {
                    delete hubProductsToDelete;
                }
                
                // Reset Hub probability
                update new Opportunity(Id = hubId, Probability = 0);
                System.debug('Cleared Hub ' + hubId + ' - no remaining linked opportunities');
                
            } else {
                // Recalculate Hub based on remaining opportunities
                recreateProductsOnParent(hubOpps);
                System.debug('Recalculated Hub ' + hubId + ' based on ' + hubOpps.size() + ' remaining opportunities');
            }
        }
    }

    public static void handleDeletedProducts(List<OpportunityLineItem> deletedProducts) {
        // Prevent recursive calls
        if (isExecuting) {
            System.debug('Preventing recursive call to handleDeletedProducts');
            return;
        }
        Set<Id> hubIds = new Set<Id>();
        
        // Filter and collect Hub IDs (only for Claim products)
        List<OpportunityLineItem> claimProducts = new List<OpportunityLineItem>();
        for (OpportunityLineItem item : deletedProducts) {
            if (item.Opportunity.Unified_Hub_Opportunity__c != null &&
                item.Opportunity.Deal_Type__c == TYPE_CLAIM) {
                hubIds.add(item.Opportunity.Unified_Hub_Opportunity__c);
                claimProducts.add(item);
            }
        }

        if (hubIds.isEmpty()) {
            return;
        }

        // Get all Hub products
        List<OpportunityLineItem> hubProducts = [
            SELECT Id, Product2Id, Quantity, OpportunityId 
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :hubIds
        ];

        // Create lookup map for efficient processing
        Map<String, OpportunityLineItem> hubProductMap = new Map<String, OpportunityLineItem>();
        for (OpportunityLineItem hubProduct : hubProducts) {
            String key = hubProduct.OpportunityId + '-' + hubProduct.Product2Id;
            hubProductMap.put(key, hubProduct);
        }

        // Process updates
        List<OpportunityLineItem> updates = new List<OpportunityLineItem>();
        for (OpportunityLineItem deleted : claimProducts) {
            String key = deleted.Opportunity.Unified_Hub_Opportunity__c + '-' + deleted.Product2Id;
            OpportunityLineItem hubProduct = hubProductMap.get(key);
            
            if (hubProduct != null) {
                Decimal deletedQty = deleted.Quantity != null ? deleted.Quantity : 0;
                Decimal currentQty = hubProduct.Quantity != null ? hubProduct.Quantity : 0;
                Decimal newQty = currentQty + deletedQty;
                
                hubProduct.Quantity = newQty < 0 ? 0 : newQty;
                updates.add(hubProduct);
            }
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }

    public static void handleClearedHubReference(List<Opportunity> clearedOpportunities, Map<Id, Opportunity> oldMap) {
        // Prevent recursive calls
        if (isExecuting) {
            System.debug('Preventing recursive call to handleClearedHubReference');
            return;
        }
        Set<Id> affectedHubIds = new Set<Id>();
        Set<Id> clearedOppIds = new Set<Id>();

        // Collect affected Hub IDs and cleared opportunity IDs
        for (Opportunity opp : clearedOpportunities) {
            Opportunity oldOpp = oldMap.get(opp.Id);
            if (oldOpp != null && oldOpp.Unified_Hub_Opportunity__c != null) {
                affectedHubIds.add(oldOpp.Unified_Hub_Opportunity__c);
                clearedOppIds.add(opp.Id);
            }
        }

        if (clearedOppIds.isEmpty()) {
            return;
        }

        // FIXED: Single query instead of query in loop
        List<OpportunityLineItem> clearedProducts = [
            SELECT Id, Incremental_Kit_Qty_Offset__c, OpportunityId
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :clearedOppIds
        ];

        // Reset the offset field
        List<OpportunityLineItem> resetProducts = new List<OpportunityLineItem>();
        for (OpportunityLineItem product : clearedProducts) {
            product.Incremental_Kit_Qty_Offset__c = null;
            resetProducts.add(product);
        }

        if (!resetProducts.isEmpty()) {
            update resetProducts;
        }

        // Recalculate Hub products based on remaining contributing opportunities
        if (!affectedHubIds.isEmpty()) {
            List<Opportunity> remainingContributeOpps = [
                SELECT Id, Probability, Amount, Unified_Hub_Opportunity__c, Deal_Type__c
                FROM Opportunity 
                WHERE Unified_Hub_Opportunity__c IN :affectedHubIds
            ];

            if (!remainingContributeOpps.isEmpty()) {
                // There are still linked opportunities, recalculate normally
                recreateProductsOnParent(remainingContributeOpps);
            } else {
                // NO remaining contributors - delete all Hub products for affected Hubs
                List<OpportunityLineItem> hubProductsToDelete = [
                    SELECT Id
                    FROM OpportunityLineItem 
                    WHERE OpportunityId IN :affectedHubIds
                ];
                
                if (!hubProductsToDelete.isEmpty()) {
                    delete hubProductsToDelete;
                    System.debug('Deleted ' + hubProductsToDelete.size() + ' Hub products - no contributors remain');
                }
                
                // Also reset Hub probability to 0 since no contributors remain
                List<Opportunity> hubsToReset = new List<Opportunity>();
                for (Id hubId : affectedHubIds) {
                    hubsToReset.add(new Opportunity(
                        Id = hubId,
                        Probability = 0
                    ));
                }
                
                if (!hubsToReset.isEmpty()) {
                    update hubsToReset;
                    System.debug('Reset probability to 0 for ' + hubsToReset.size() + ' Hub opportunities');
                }
            }
        }
    }

    public static void linkCPQAmendmentsToHub(List<Opportunity> newOpportunities) {
        // Collect amendment opportunities that need Hub linking
        Set<Id> amendedContractIds = new Set<Id>();
        List<Opportunity> amendmentOpportunities = new List<Opportunity>();
        
        for (Opportunity opp : newOpportunities) {
            // Check if this is a CPQ amendment opportunity
            if (opp.SBQQ__AmendedContract__c != null && 
                opp.Unified_Hub_Opportunity__c == null) { // Not already linked to a Hub
                amendedContractIds.add(opp.SBQQ__AmendedContract__c);
                amendmentOpportunities.add(opp);
            }
        }
        
        if (amendedContractIds.isEmpty()) {
            return;
        }
        
        // Query the amended contracts to get their original opportunities
        List<Contract> amendedContracts = [
            SELECT Id, SBQQ__Opportunity__c, SBQQ__Quote__c
            FROM Contract 
            WHERE Id IN :amendedContractIds
            AND SBQQ__Opportunity__c != null
        ];
        
        if (amendedContracts.isEmpty()) {
            return;
        }
        
        // Get the original opportunity IDs
        Set<Id> originalOpportunityIds = new Set<Id>();
        Map<Id, Id> contractToOriginalOppMap = new Map<Id, Id>();
        
        for (Contract contract : amendedContracts) {
            originalOpportunityIds.add(contract.SBQQ__Opportunity__c);
            contractToOriginalOppMap.put(contract.Id, contract.SBQQ__Opportunity__c);
        }
        
        // Query original opportunities to check if they're linked to Hubs
        List<Opportunity> originalOpportunities = [
            SELECT Id, Unified_Hub_Opportunity__c
            FROM Opportunity 
            WHERE Id IN :originalOpportunityIds
            AND Unified_Hub_Opportunity__c != null
        ];
        
        if (originalOpportunities.isEmpty()) {
            return;
        }
        
        // Create map of original opportunity to Hub
        Map<Id, Id> originalOppToHubMap = new Map<Id, Id>();
        for (Opportunity originalOpp : originalOpportunities) {
            originalOppToHubMap.put(originalOpp.Id, originalOpp.Unified_Hub_Opportunity__c);
        }
        
        // Link amendment opportunities to the same Hub as their original
        // NOTE: This now modifies Trigger.new records directly in before insert
        for (Opportunity amendmentOpp : amendmentOpportunities) {
            Id originalOppId = contractToOriginalOppMap.get(amendmentOpp.SBQQ__AmendedContract__c);
            if (originalOppId != null && originalOppToHubMap.containsKey(originalOppId)) {
                amendmentOpp.Unified_Hub_Opportunity__c = originalOppToHubMap.get(originalOppId);
                
                // Optional: Add debug logging
                System.debug('Amendment Opp ' + amendmentOpp.Id + ' linked to Hub ' + amendmentOpp.Unified_Hub_Opportunity__c);
            }
        }
        
        // No DML needed - we're modifying the records before they're inserted
        System.debug('Linked CPQ amendment opportunities to Hubs in before insert');
    }

    // Helper method to consolidate duplicate products within a single opportunity (CPQ amendments)
    private static Map<Id, OpportunityLineItem> consolidateProductsWithinOpportunity(List<OpportunityLineItem> oppProducts) {
        Map<Id, OpportunityLineItem> consolidatedProducts = new Map<Id, OpportunityLineItem>();
        
        // Group by Product2Id within this opportunity
        Map<Id, List<OpportunityLineItem>> productGroups = new Map<Id, List<OpportunityLineItem>>();
        for (OpportunityLineItem product : oppProducts) {
            Id productId = product.Product2Id;
            if (!productGroups.containsKey(productId)) {
                productGroups.put(productId, new List<OpportunityLineItem>());
            }
            productGroups.get(productId).add(product);
        }
        
        // Process each product group
        for (Id productId : productGroups.keySet()) {
            List<OpportunityLineItem> productRows = productGroups.get(productId);
            
            System.debug('Product ' + productId + ' has ' + productRows.size() + ' rows in opportunity');
            
            if (productRows.size() == 1) {
                // Single row - use as-is
                consolidatedProducts.put(productId, productRows[0]);
                System.debug('  Single row: Qty=' + productRows[0].Quantity + ', Price=' + productRows[0].UnitPrice);
            } else {
                // Multiple rows - consolidate (CPQ amendment scenario)
                OpportunityLineItem consolidatedProduct = consolidateMultipleRows(productRows);
                consolidatedProducts.put(productId, consolidatedProduct);
                System.debug('  Consolidated: Qty=' + consolidatedProduct.Quantity + ', Price=' + consolidatedProduct.UnitPrice);
            }
        }
        
        return consolidatedProducts;
    }
    
    // Helper method to consolidate multiple rows of the same product (CPQ amendment)
    @TestVisible
    private static OpportunityLineItem consolidateMultipleRows(List<OpportunityLineItem> productRows) {
        // Find the row with the highest quantity (prefer positive over negative when equal absolute values)
        OpportunityLineItem dominantRow = productRows[0];
        Decimal totalQty = 0;
        
        for (OpportunityLineItem row : productRows) {
            Decimal qty = row.Quantity != null ? row.Quantity : 0;
            totalQty += qty;
            
            // Track which row should be dominant for pricing
            Decimal currentDominantQty = dominantRow.Quantity != null ? dominantRow.Quantity : 0;
            
            // Prefer positive quantities, then higher absolute values
            Boolean shouldBeDominant = false;
            if (qty > 0 && currentDominantQty <= 0) {
                // This row is positive, current dominant is not
                shouldBeDominant = true;
            } else if (qty > 0 && currentDominantQty > 0) {
                // Both positive, pick higher value
                shouldBeDominant = qty > currentDominantQty;
            } else if (qty <= 0 && currentDominantQty <= 0) {
                // Both negative or zero, pick higher absolute value (closer to zero)
                shouldBeDominant = Math.abs(qty) > Math.abs(currentDominantQty);
            }
            
            if (shouldBeDominant) {
                dominantRow = row;
            }
            
            System.debug('    Row: Qty=' + qty + ', Price=' + row.UnitPrice + 
                        (row == dominantRow ? ' (DOMINANT)' : ''));
        }
        
        // Create consolidated product
        OpportunityLineItem consolidated = new OpportunityLineItem();
        consolidated.OpportunityId = dominantRow.OpportunityId;
        consolidated.Product2Id = dominantRow.Product2Id;
        consolidated.Quantity = totalQty;
        consolidated.UnitPrice = dominantRow.UnitPrice;
        
        // Copy the opportunity reference for Hub processing
        consolidated.Opportunity = dominantRow.Opportunity;
        
        System.debug('CPQ Amendment consolidated: Total Qty=' + totalQty + 
                    ', Price=' + dominantRow.UnitPrice + ' (from row with qty=' + dominantRow.Quantity + ')');
        
        return consolidated;
    }
    
    // Helper method to process consolidated product for Hub aggregation
    private static void processConsolidatedProductForHub(OpportunityLineItem consolidatedProduct,
                                                        Map<Id, Map<Id, Decimal>> hubProductQuantities,
                                                        Map<Id, Map<Id, Decimal>> hubProductPricing,
                                                        Map<Id, Map<Id, DateTime>> hubProductPricingDate,
                                                        Map<Id, Map<Id, Decimal>> hubProductContributeQuantities) {
        
        Id hubId = consolidatedProduct.Opportunity.Unified_Hub_Opportunity__c;
        Id productId = consolidatedProduct.Product2Id;
        Decimal qty = consolidatedProduct.Quantity != null ? consolidatedProduct.Quantity : 0;
        Decimal unitPrice = consolidatedProduct.UnitPrice != null ? consolidatedProduct.UnitPrice : 0;
        DateTime lastModified = consolidatedProduct.Opportunity.LastModifiedDate;

        if (!hubProductQuantities.containsKey(hubId)) {
            hubProductQuantities.put(hubId, new Map<Id, Decimal>());
            hubProductPricing.put(hubId, new Map<Id, Decimal>());
            hubProductPricingDate.put(hubId, new Map<Id, DateTime>());
            hubProductContributeQuantities.put(hubId, new Map<Id, Decimal>());
        }

        Map<Id, Decimal> productMap = hubProductQuantities.get(hubId);
        Map<Id, Decimal> pricingMap = hubProductPricing.get(hubId);
        Map<Id, DateTime> pricingDateMap = hubProductPricingDate.get(hubId);
        Map<Id, Decimal> contributeMap = hubProductContributeQuantities.get(hubId);
        
        Decimal currentQty = productMap.get(productId);
        currentQty = currentQty != null ? currentQty : 0;
        
        Decimal currentContributeQty = contributeMap.get(productId);
        currentContributeQty = currentContributeQty != null ? currentContributeQty : 0;

        // Add for Contribute deals (any non-Claim), subtract for Claim deals
        if (consolidatedProduct.Opportunity.Deal_Type__c == TYPE_CLAIM) {
            productMap.put(productId, currentQty - qty);
            // Claim opportunities don't contribute to pricing or contribute quantity tracking
        } else {
            // Contribute opportunities: add quantity and capture pricing
            productMap.put(productId, currentQty + qty);
            contributeMap.put(productId, currentContributeQty + qty);
            
            // Use pricing from most recently modified Contribute opportunity
            DateTime existingPricingDate = pricingDateMap.get(productId);
            if (unitPrice > 0 && (existingPricingDate == null || lastModified > existingPricingDate)) {
                pricingMap.put(productId, unitPrice);
                pricingDateMap.put(productId, lastModified);
            }
        }
    }
}