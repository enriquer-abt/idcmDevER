trigger ContentDocumentLinkTrigger on ContentDocumentLink (after insert, before delete) {
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c){
        ContentDocumentLinkHandler contentDocumentLinkHandler = new ContentDocumentLinkHandler();
        
        // Collect IDs for Opportunity and Order content links
        List<ContentDocumentLink> opportunityLinks = new List<ContentDocumentLink>();
        List<ContentDocumentLink> orderLinks = new List<ContentDocumentLink>();
        
        
        for (ContentDocumentLink cdl : (Trigger.isInsert ? Trigger.new : Trigger.old)) {
            if (cdl.LinkedEntityId.getSObjectType() == Opportunity.sObjectType) {
                opportunityLinks.add(cdl);
            } else if (cdl.LinkedEntityId.getSObjectType() == Order.sObjectType) {
                orderLinks.add(cdl);
            }
        }
        
        // Process Opportunities if insert event
        if (Trigger.isInsert && !opportunityLinks.isEmpty()) {
            contentDocumentLinkHandler.updateRelatedOpportunity(opportunityLinks);
        }
        
        // Process Orders for both insert and delete events
        if (!orderLinks.isEmpty()) {
            contentDocumentLinkHandler.updateOrderTrialReceipt(orderLinks, Trigger.isInsert);
        }
    }
}