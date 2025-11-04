trigger QuoteToContractTrigger on Quote_to_Contract__c (before insert, before update) {
		if((Trigger.isInsert || Trigger.isUpdate)  && Trigger.isBefore){
            QuoteToContractHandler.quoteToContractOrder(Trigger.new);
        }
    
    	/*if(Trigger.isUpdate  && Trigger.isBefore){
        	QuoteToContractHandler.quoteToContractOrderUpdate(Trigger.new, Trigger.oldmap);
    	}*/
    
    	
}