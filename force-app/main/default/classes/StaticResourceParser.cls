public class StaticResourceParser {
    public StaticResourceParser(){
		    
    }
    @AuraEnabled
    public static void loadDataFromCSVs(){
        String ack;
        Map<String,StaticResource> mapStaticResource = new Map<String,StaticResource>();
        
        for(StaticResource loopRes : [SELECT Id,Body,Name FROM StaticResource WHERE Name LIKE '%_Object']){
            if(loopRes.Body != null){
                mapStaticResource.put(loopRes.Name,loopRes);
            }
        }
        
        for (Sandbox_Data_Seed__c loopCustSet : [SELECT id, Object__c, File_Name__c, Order__c, External_Id_FIeld__c FROM Sandbox_Data_Seed__c where Synchronous__c = True order by order__c asc]){
            if(loopCustSet.File_Name__c != null){
                
                ack = StaticResourceParsingHelper.loadDataToObject(mapStaticResource.get(loopCustSet.File_Name__c).Body.toString(),loopCustSet.Object__c);   
                ApexPages.addMessage(new ApexPages.Message(ack == 'Success'? ApexPages.Severity.CONFIRM : ApexPages.Severity.ERROR, ack));
            }
        }
        
        for (Sandbox_Data_Seed__c loopCustSet : [SELECT id, Object__c, File_Name__c, Order__c, External_Id_FIeld__c FROM Sandbox_Data_Seed__c where Synchronous__c = False order by order__c asc]){
            if(loopCustSet.File_Name__c != null){
                
                StaticResourceParsingHelper.loadDataToObjectAssync(mapStaticResource.get(loopCustSet.File_Name__c).Body.toString(),loopCustSet.Object__c);   
            }
        }
    }  
}