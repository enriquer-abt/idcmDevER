/*
* Class Name        : OpportunityTriggerHandler
* Description       : Trigger Handler class for Opportunity trigger
* Created By        : Narendra Singh 
* Created Date      : June 20, 2019
* History Version   : Created
*/
public with sharing class OpportunityTriggerHandler extends TriggerHandler{
    
    /*******************************************************************************************************
    * @description : All before insert methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void beforeInsert(){
        
        defaultPriceBook();  // EUR functionality to default pricebook on opportunity
    }
    
    /*******************************************************************************************************
    * @description : All before update methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void beforeUpdate(){
        
        checkMandatoryFieldForCommit();
    }
     /*******************************************************************************************************
    * @description : All after Insert methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    
    public override void afterInsert(){
        
        createcontactrole();// method to create contact role on Opprtunity creation.
    }
    
    /*******************************************************************************************************
    * @description : All after Update methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void afterUpdate(){
        if(checkRecursive.HandlerMethod()){
            calculateChildAmount();
        }
      }
    
    /*******************************************************************************************************
    * @description : All after delete methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void afterDelete(){
            calculateChildAmount();
        
    }
    
    
    
    /*******************************************************************************************************
    * @description : Method to update Total Opportunity amount on parent Opportunity
    * @param       : null
    * @return      : void
    * 
    */
    public void calculateChildAmount(){
        try{
            Id afrTenOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
            
            Set<Id> parentopportunityIdSet = new Set<Id>();
            List<Opportunity> newOpportunityList = Trigger.isUpdate ? Trigger.new : Trigger.old;
            
            for(Opportunity opp : newOpportunityList){
                
                if(opp.RecordTypeId == afrTenOppRecordTypeId && opp.Parent_Opportunity__c != null){
                    
                    parentopportunityIdSet.add(opp.Parent_Opportunity__c);
                }
            }
            
            Map<Id,List<Opportunity>> childOpportunityPerParentOppIdMap = new Map<Id,List<Opportunity>>();
            for(Opportunity opp : [SELECT Amount, Parent_Opportunity__c,Parent_Opportunity__r.Amount 
                                    FROM Opportunity WHERE Parent_Opportunity__c IN : parentopportunityIdSet]){
                if(childOpportunityPerParentOppIdMap.containsKey(opp.Parent_Opportunity__c)){
                    childOpportunityPerParentOppIdMap.get(opp.Parent_Opportunity__c).add(opp);
                }else{
                    childOpportunityPerParentOppIdMap.put(opp.Parent_Opportunity__c, new List<Opportunity>{opp});
                }
            }
            
            
            List<Opportunity> opportunityListToUpdate = new List<Opportunity>();
            if(parentopportunityIdSet.size() > 0){
                for(Id parentoppId : parentopportunityIdSet){
                    if(childOpportunityPerParentOppIdMap.containsKey(parentoppId)){
                        Double Amount = 0;
                        for(Opportunity opp : childOpportunityPerParentOppIdMap.get(parentoppId)){
                            if(opp.Amount != null){
                                Amount += opp.Amount;
                            }
                        }
                        Double parentAmount = 0;
                        if(childOpportunityPerParentOppIdMap.get(parentoppId)[0].Parent_Opportunity__r.Amount != null){
                            parentAmount = childOpportunityPerParentOppIdMap.get(parentoppId)[0].Parent_Opportunity__r.Amount;
                        }
                        Opportunity oppObj = new Opportunity();
                        oppObj.Id = parentoppId;
                        oppObj.Sum_of_Child_Amount__c = Amount + parentAmount;
                        
                        opportunityListToUpdate.add(oppObj);
                    }
                    
                }
                update opportunityListToUpdate;
                
            }
        }catch(Exception e){
            
        }
    }
    
    /*******************************************************************************************************
    * @description : Method to check if required field of Opportunity line item is filled or not
    * @param       : null
    * @return      : void
    * 
    */
    public void checkMandatoryFieldForCommit(){
        
        Id afrIdOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Standard_Opportunity').getRecordTypeId();
        Id afrTenOppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('AFR_ID_Tender_Opportunity').getRecordTypeId();
        
        Set<Id> opportunityIdSet = new Set<Id>();
        for(Opportunity opp : (List<Opportunity>)Trigger.new){
                        
            if((opp.RecordTypeId == afrIdOppRecordTypeId || 
                opp.RecordTypeId == afrTenOppRecordTypeId) && (opp.Probability >= 70 || opp.INCO_Terms__c == NULL)){
                    
                    opportunityIdSet.add(opp.Id);
                }
        }
        
        Map<Id,List<OpportunityLineItem>> oppLineListPerOppIdMap = new Map<Id,List<OpportunityLineItem>>();
        for(OpportunityLineItem oppline : [SELECT Delivery_Date__c, OpportunityId
                                           FROM OpportunityLineItem
                                           WHERE OpportunityId IN : opportunityIdSet 
                                           AND Delivery_Date__c = NULL]){
                                                    
                                                    if(oppLineListPerOppIdMap.containsKey(oppline.OpportunityId)){
                                                        oppLineListPerOppIdMap.get(oppline.OpportunityId).add(oppline);
                                                    }else{
                                                        oppLineListPerOppIdMap.put(oppline.OpportunityId,new List<OpportunityLineItem>{oppline});
                                                    }
                                                }
        
        
        for(Opportunity opp : (List<Opportunity>)Trigger.new){
            
            if(opp.Probability >= 70 && (opp.RecordTypeId == afrIdOppRecordTypeId || 
                opp.RecordTypeId == afrTenOppRecordTypeId) && (opp.INCO_Terms__c == NULL || oppLineListPerOppIdMap.containsKey(opp.Id))){
                opp.addError(Label.OpportunityHandlerErrorMessage);
            }
        }
    }
    
    /*****************************
     * * @description : Method to create opportunity contact role on opportunity creation from New Opportunity quick action
    * @param       : null
    * @return      : void
    * * **********************/
     public void createcontactrole(){
         system.debug('entered create contactrole');
        try{
          set<Id>oppId= new set<ID>();
            set<Id> conID = new set<Id>();
            List<OpportunityContactrole> conrolelist = new List<OpportunityContactrole>();
            List<Opportunity> newOpportunityList = Trigger.new ;
            for(Opportunity opp : newOpportunityList){
                if(opp.primary_contact__c!=null){
                    oppid.add(opp.id);
                    conid.add(opp.Primary_Contact__c);
                    system.debug('oppid'+oppid);
                    system.debug('conid'+conid);
                 list<OpportunityContactrole> oppconrolelist = [Select id,ContactId, OpportunityId from OpportunityContactrole where OpportunityId in : oppId and ContactId in : conId];
                system.debug('@@@'+oppconrolelist.size());
                 system.debug('oppconrolelist'+oppconrolelist);
                    if(oppconrolelist.size() == 0){
              OpportunityContactrole oppcon = new OpportunityContactRole();
                 oppcon.ContactId = opp.Primary_Contact__c;
                 oppcon.OpportunityId = opp.id;
                 oppcon.IsPrimary = true;
                  conrolelist.add(oppcon);
               }
           }
        }
         if(!conrolelist.isEmpty()){
		   insert conrolelist;
		  }

        }      catch(Exception e){
            
        }
     }
    
    /*******************************************************************************************************
    * @description : Method to default pricebook on opportunity for custom Account
    * @param       : null
    * @return      : void
    * 
    */
    public void defaultPriceBook(){
        
        Set<ID> accIDs = new Set<ID>();
        Set<String> priceBookNames = new Set<String>();
        Map<String,ID> mapPbIdWithPbName = new Map<String,ID>();
        Map<Id,String> mapAccountIdWithPriceBookName = new Map<Id,String>();
         
        //get the account Ids into a set
        for(Opportunity opp : (List<Opportunity>)Trigger.new){
             accIDs.add(opp.AccountId);
        }
        
        //get the pricebook name from account where Geography is EUR
        For(Account acc : [SELECT Id,EUR_Price_List__c,Geography__c FROM Account WHERE ID IN: accIDs AND Geography__c = 'EUR']){
            priceBookNames.add(acc.EUR_Price_List__c);
            mapAccountIdWithPriceBookName.put(acc.Id,acc.EUR_Price_List__c);
        }
        //create a map with pricebook name and pricebook id
        for(Pricebook2 pb : [SELECT Id,Name FROM Pricebook2 WHERE Name IN: priceBookNames]){
            mapPbIdWithPbName.put(pb.Name,pb.Id);
        }
        
        //check if account exist in the map and then get the pricebook id
        for(Opportunity opp : (List<Opportunity>)Trigger.new){
            if(mapAccountIdWithPriceBookName.containsKey(opp.AccountId)){
                String pbName = mapAccountIdWithPriceBookName.get(opp.AccountId);
                if(mapPbIdWithPbName.containsKey(pbName)){
                    opp.Pricebook2Id = mapPbIdWithPbName.get(pbName);
                }
            }
        }
    }
}