public class FeildValueWrapper {
    
	@AuraEnabled
    public String fieldLabel{get;set;}
    @AuraEnabled
    public String oldValue{get;set;}
	@AuraEnabled
    public String newValue{get;set;}
	@AuraEnabled
    public String fieldOrder{get;set;}
    @AuraEnabled
    public String Order{get;set;}
	
    public FeildValueWrapper(){
        this.newValue = '';
    }   
}