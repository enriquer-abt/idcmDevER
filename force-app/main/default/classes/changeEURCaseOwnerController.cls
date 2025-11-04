public with sharing class changeEURCaseOwnerController {
    
    @AuraEnabled
    public static String getCase(String caseId)
    {
        Case c = [Select Id,OwnerId,Owner.Name,Owner.Profile.Name,Subcategory__c,Sales_Organization__c, RecordType.DeveloperName from Case where Id =:caseId];
        System.debug(' Subcategory: ' + c.Subcategory__c + ' Sales Organization: ' + c.Sales_Organization__c);
        String queue;
        
        EUR_Case_Routing__mdt[] values = [Select Record_Type__c,Sales_Organisation__c,Subcategory__c,Queue_Name__c from EUR_Case_Routing__mdt];
        
        if(!values.isEmpty() && values.size() > 0 && values != null) 
        {
            for(EUR_Case_Routing__mdt caseRoutingValue : values)
            {
                if(!c.RecordType.DeveloperName.contains('Masterdata_request') && c.RecordType.DeveloperName == caseRoutingValue.Record_Type__c && c.Subcategory__c == caseRoutingValue.Subcategory__c && c.Sales_Organization__c == caseRoutingValue.Sales_Organisation__c)
                {
                    queue = caseRoutingValue.Queue_Name__c;
                    System.debug('Preffered Queue of the Case: ' + queue);
                }
                else if(c.RecordType.DeveloperName.contains('Masterdata_request') && c.RecordType.DeveloperName == caseRoutingValue.Record_Type__c && c.Subcategory__c == caseRoutingValue.Subcategory__c)
                {
                    queue = caseRoutingValue.Queue_Name__c;
                    System.debug('Preffered Queue of the Case: ' + queue);
                }
            }
            return queue;
        }
        else
            return null;
    }
    
    @AuraEnabled
    public static Case updateCaseOwner(String queueName, String caseId) {
        Group g = [Select Id,Name from Group where Type = 'Queue' AND Name =: queueName];
        System.debug('Queue Name: ' + g.Name + ' Queue Id: ' + g.Id);
        
        Case c;
        if(g.Id != null && caseId != null) {
            c = new Case(Id=caseId,OwnerId=g.Id);
            update c;
            System.debug('Updated Case Owner: ' + c.Owner.Name);
        }
        return c;
    }
    
}