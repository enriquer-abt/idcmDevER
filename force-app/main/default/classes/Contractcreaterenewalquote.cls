global class Contractcreaterenewalquote implements Database.Batchable<sObject>,Database.stateful, Schedulable{
    global database.QueryLocator start(Database.Batchablecontext bc){
        return database.getQueryLocator('SELECT id,SBQQ__Renewalforecast__c, SBQQ__Renewalquoted__c  from Contract WHERE EndDate<= NEXT_N_DAYS:120 AND SBQQ__Renewalforecast__c= FALSE AND SBQQ__Renewalquoted__c = FALSE');
        
    }
    Global void execute (database.Batchablecontext bc, List<Contract> scope){
            List<contract> ContractsToUpdate= new List<Contract>();
         	List<SBQQ__Subscription__c> subscriptionsToUpdate= new List<SBQQ__Subscription__c>();
        	Map<String, PricebookEntry> productPriceMap= new Map<string, PricebookEntry>();
            set<id> prodids = new set<id>();
        system.debug(scope);
            for(Contract conRec:scope){
                system.debug('SBQQ__RenewalQuoted__c'+conRec.SBQQ__RenewalQuoted__c);
                    conRec.SBQQ__RenewalQuoted__c =TRUE;
                contractsToUpdate.add(conRec);
                 system.debug('SBQQ__RenewalQuoted__c'+conRec.SBQQ__RenewalQuoted__c);
                        }
            if(!contractsToUpdate.isEmpty()){
                database.update(contractsToUpdate,false);
            }  
             } 
    
    
                    
    Global void finish (Database.BatchableContext bc){     
    
    }
    Global void execute(SchedulableContext sc){
        database.executebatch(new Contractcreaterenewalquote(),1);
    }
}