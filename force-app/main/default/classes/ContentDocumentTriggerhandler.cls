public class ContentDocumentTriggerhandler {

    public void updateOrderTrialReceipt(List<ContentDocument> contentDocument) {
        
               List<Id> documentIds = new List<Id>();
        if (contentDocument != null && !contentDocument.isEmpty()) {
        // Extract IDs from contentDocumentList
        for (ContentDocument doc : contentDocument) {
            documentIds.add(doc.Id);
        }
        }
        List<ContentDocumentLink> lst = new List<ContentDocumentLink>();
         if (documentIds != null && !documentIds.isEmpty()) {
       	 lst = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId IN :documentIds];
         }
        
        
        Set<Id> orderIds = new Set<Id>();
        for (ContentDocumentLink cdl : lst) {
            if (cdl.LinkedEntityId.getSObjectType() == Order.sObjectType) {
                orderIds.add(cdl.LinkedEntityId);
            }
        }
        if(!orderIds.isempty()){
        	List<Order> ordersToUpdate = [SELECT Id, Trial_Receipt__c FROM Order WHERE Id IN :orderIds];
            set<id> orderid = new set<id>();
            for(ContentDocumentLink cdl:[select id,LinkedEntityId from ContentDocumentLink where LinkedEntityId in : orderIds AND id NOT in :lst ] ){
            	orderid.add(cdl.LinkedEntityId);
        	}
            for(order od :ordersToUpdate){
                if(orderid.contains(od.id)){
                    od.Trial_Receipt__c=true;
                }else{
                    od.Trial_Receipt__c=false;
                }
            }
            update ordersToUpdate;
    	}
    }
}