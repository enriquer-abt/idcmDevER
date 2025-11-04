public class q2cProductWrapper {

    @AuraEnabled 
    public OpportunityLineItem oppLineItem {get;set;}
    
    @AuraEnabled 
    public String recordTypeId {get;set;}
    
    @AuraEnabled 
    public Integer distMargin {get;set;}
    
    public q2cProductWrapper(OpportunityLineItem oppLineItem, String recordTypeId, Integer distMargin){
        this.oppLineItem = oppLineItem;
        this.recordTypeId = recordTypeId;
        this.distMargin = distMargin;
    }
}