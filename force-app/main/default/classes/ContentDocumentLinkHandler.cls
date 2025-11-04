/*
* Description       : Trigger Handler class for contentDocumentLinkTrigger trigger
* Created By        : Felix Markman
* Created Date      : August 23, 2023
* Jira              : ARID-8280: Checkbox when an Opportunity has an Attachment 
*/
public class ContentDocumentLinkHandler {
    Opportunity globalOpp = new Opportunity();
    public void updateRelatedOpportunity(List<ContentDocumentLink> ContentDocumentLinks){
        System.debug('List<ContentDocumentLink> ContentDocumentLinks: ' + ContentDocumentLinks);
        
        List<Opportunity> updateOpps = new List<Opportunity>();
        for(ContentDocumentLink c: ContentDocumentLinks){
            // linkedentityId stores Id of parent record 
            Id parentId = Id.valueOf(c.LinkedEntityId);
            Schema.SObjectType st = parentId.getSobjectType();
            // only if related linkedEntity is an opportunity check the attachment name
            if(String.valueOf(parentId.getSobjectType()) == 'Opportunity'){
                Opportunity o = [SELECT Id, Name FROM Opportunity WHERE Id =: parentId LIMIT 1][0];
                globalOpp = o;
                System.debug('global opp: ' + globalOpp);
                // if attachment name contains Blue Sheet, blue sheet, Blue sheet or blue Sheet, update related opportunity flag
                ContentDocument cD = [SELECT Id, FileType, ParentId, Title FROM ContentDocument WHERE Id =: c.ContentDocumentId LIMIT 1][0];
                String ContentDocumentTitle = cd.Title.toLowerCase();
                if((ContentDocumentTitle.contains('blue') && ContentDocumentTitle.contains('sheet') || ContentDocumentTitle.contains('bluesheet'))){
                    o.Blue_Sheet_Attached__c = true;
                    updateOpps.add(o);
                }
            }
        } 
        update updateOpps;
    }
    
    public void updateOrderTrialReceipt(List<ContentDocumentLink> contentDocumentLinks, Boolean isInsert) {
        System.debug('operation type'+isInsert);
        Set<Id> orderIds = new Set<Id>();
        
        for (ContentDocumentLink cdl : contentDocumentLinks) {
            if (cdl.LinkedEntityId.getSObjectType() == Order.sObjectType) {
                orderIds.add(cdl.LinkedEntityId);
            }
        }
        
        if (!orderIds.isEmpty()) {
            List<Order> ordersToUpdate = [SELECT Id, Trial_Receipt__c FROM Order WHERE Id IN :orderIds];
            for (Order ord : ordersToUpdate) {
                if (isInsert) {
                    ord.Trial_Receipt__c = true;
                } 
            }
            update ordersToUpdate;
        }
    }
    
    
}