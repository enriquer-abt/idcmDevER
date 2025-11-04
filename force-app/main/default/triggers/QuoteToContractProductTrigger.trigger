trigger QuoteToContractProductTrigger on Quote_to_Contract_Product__c (before insert, after delete, before update, after insert, after update) {
    Set<Id> qtcQuoteIDSet = new Set<Id>();
    system.debug('### isBefore: '+Trigger.isBefore);
    system.debug('### isAfter: '+Trigger.isAfter);
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c && !TriggerCustomSetting__c.getInstance().Disable_Q2C_Product_Trigger__c){ 
    if(Trigger.isBefore && !QuoteToContractProductTriggerHelper.runQ2CBeforeTriggerOnce){
        QuoteToContractProductTriggerHelper.runQ2CBeforeTriggerOnce = true;
        if(Trigger.isInsert){
            for(Quote_to_Contract_Product__c qli:Trigger.new){
                qtcQuoteIDSet.add(qli.Quote_to_Contract__c);
                }
            QuoteToContractProductTriggerHelper.calculateROIOnQ2CProducts(qtcQuoteIDSet,Trigger.newMap,Trigger.isDelete,Trigger.isInsert, Trigger.new);

      	}
        if(Trigger.isUpdate){
            for(Quote_to_Contract_Product__c qli:Trigger.new){
                if(trigger.oldmap.get(qli.Id).Quantity__c  != qli.Quantity__c  || 
                   trigger.oldmap.get(qli.Id).Reset_Price_Floors__c  != qli.Reset_Price_Floors__c ||
                  	trigger.oldmap.get(qli.Id).Product__c  != qli.Product__c){  // what other fields needs to trigger this action
                       qtcQuoteIDSet.add(qli.Quote_to_Contract__c );
                     
                   }
                 QuoteToContractProductTriggerHelper.calculateROIOnQ2CProducts(qtcQuoteIDSet,Trigger.newMap,Trigger.isDelete,Trigger.isInsert, Trigger.new);
                         
            }
        }
    }
    	if(Trigger.isAfter && !QuoteToContractProductTriggerHelper.runQ2CAfterTriggerOnce){
            QuoteToContractProductTriggerHelper.runQ2CAfterTriggerOnce=true;
            if(Trigger.isInsert || Trigger.isUpdate){
                for(Quote_to_Contract_Product__c qli:Trigger.new){
                    qtcQuoteIDSet.add(qli.Quote_to_Contract__c );
                }
                QuoteToContractProductTriggerHelper.includeProductCodesfromLineItem(qtcQuoteIDSet, Trigger.new);
            }
            
            if(Trigger.isDelete){
                for(Quote_to_Contract_Product__c qli:Trigger.old){
                    qtcQuoteIDSet.add(qli.Quote_to_Contract__c );
                }
                QuoteToContractProductTriggerHelper.calculateROIOnQ2CProducts(qtcQuoteIDSet,Trigger.newMap,Trigger.isDelete,Trigger.isInsert, Trigger.new);
                 QuoteToContractProductTriggerHelper.includeProductCodesfromLineItem(qtcQuoteIDSet, Trigger.old);
            }
		}
        System.debug('Trigger.newMap::'+Trigger.new);
       
    }    
}