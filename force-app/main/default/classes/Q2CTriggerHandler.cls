/*
* Class Name        : Q2CTriggerHandler
* Description       : Handler Class for Q2CTriggerHandler.
* Created By        : Mayur
* Created Date      : May 21, 2019
* History Version   : Created
*/
public With Sharing class Q2CTriggerHandler extends TriggerHandler{
    
    /*******************************************************************************************************
    * @description : All before Insert methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    public override void beforeInsert(){
        this.populateOppFields(Trigger.new);
        this.Q2Cversioning(Trigger.new);
    }
    
    /*******************************************************************************************************
    * @description : All before Update methods needs to be called from this method
    * @param       : null
    * @return      : void
    */
    public override void beforeUpdate(){
        this.populateOppFields(Trigger.new);
    }
    
    /*******************************************************************************************************
    * @description : Method for autopopulating field
    * @param       : List<Quote_to_Contract__c>
    * @return      : void
    */
    public void populateOppFields(List<Quote_to_Contract__c> q2cList){
        List<Q2C_Status_Mapping__mdt> q2cMappingList = [Select MasterLabel,Status_Name__c from Q2C_Status_Mapping__mdt
                                                   where MasterLabel =:Label.Closed ];
        Set<String> closedStatus=new Set<String>();
        for(Q2C_Status_Mapping__mdt q2cMapping : q2cMappingList){
            closedStatus.add(q2cMapping.Status_Name__c);
        }
        for(Quote_to_Contract__c newQ2C : q2cList){
            if(newQ2C.Opportunity__c != null && newQ2C.Status__c != null){
                if(!(closedStatus.contains(newQ2C.Status__c))){
                    newQ2C.Open_Q2C__c = Label.Open;
                }
                else{
                    newQ2C.Open_Q2C__c = null;
                }
                newQ2C.Opportunity_Id__c = String.valueOf(newQ2C.Opportunity__c);
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Method for Q2C Versioning
    * @param       : List<Quote_to_Contract__c>
    * @return      : void
    */
    public void Q2Cversioning(List<Quote_to_Contract__c> q2cList){
        List<Id> oppIDs = new List<Id>();
        Set<ID> recordTypeIDSet = new Set<ID>();
        Id recordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Contracted').getRecordTypeId();
        recordTypeIDSet.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Approved_Pricing_Request').getRecordTypeId();
        recordTypeIDSet.add(recordTypeId);
		recordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Non_Contracted').getRecordTypeId();
        recordTypeIDSet.add(recordTypeId);
        recordTypeId = Schema.SObjectType.Quote_to_Contract__c.getRecordTypeInfosByDeveloperName().get('EUR_Pricing_Request_Quote').getRecordTypeId();
        recordTypeIDSet.add(recordTypeId);
        List<Quote_to_Contract__c> finalQuote2ContractLst= new List<Quote_to_Contract__c>();
        Integer Counter = 1;
        for(Quote_to_Contract__c q2c : q2cList){
            if(recordTypeIDSet.contains(q2c.RecordTypeId)){
                if(q2c.Opportunity__c != null)
           			 oppIDs.add(q2c.Opportunity__c);
            }
        }
        List<Quote_to_Contract__c> sameq2cList = [Select Id, Name, Opportunity__c from Quote_to_Contract__c where Opportunity__c in: oppIDs And Status__c != 'Submitted for Pricing Approval'];
        List<Quote_to_Contract__c> sameq2cList1 = [Select Id, Name, Opportunity__c from Quote_to_Contract__c where Opportunity__c in: oppIDs];
        for(Quote_to_Contract__c q2cObj : q2cList){
            for(Quote_to_Contract__c q2cSameObj : sameq2cList){
				if(q2cObj.Opportunity__c == q2cSameObj.Opportunity__c)
                    q2cSameObj.Active__c = 'No';
                	finalQuote2ContractLst.add(q2cSameObj);
                    Counter++;           
            }
            if(sameq2cList1 != null){
                Integer listsize = sameq2cList1.size();
                listsize++;
            	q2cObj.Version__c = listsize;      
            }
              
            q2cObj.Active__c = 'Yes';
        }
        update finalQuote2ContractLst;
    }
}