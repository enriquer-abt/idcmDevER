/*
* Class Name: ContractTriggerHandler
* Description: Trigger Handler for Contract Object.
* Created By: Mayur Jaiswal
* Created Date: August 26, 2019
* History Version: Created
*/
public with sharing class ContractTriggerHandler{
    
    /*******************************************************************************************************
    * @description : All After Insert methods needs to be called from this method
    * @param       : null
    * @return      : void
    * 
    */
    
    public void afterInsert(){
        ContractTriggerHandler.handleInsert(trigger.new);
    }
    
    /*******************************************************************************************************
    * @description : All After Update methods needs to be called from this method
    * @param       : null
    * @return      : void
    */
    public void afterUpdate(){
        this.handleUpdate(trigger.new);
    }
    
    public static void handleInsert(List<Contract> contractList){
        List<Indirect_Contract__c> contractMemberList = new List<Indirect_Contract__c>();
        for(Contract con : contractList){        
            Indirect_Contract__c conMember = new Indirect_Contract__c();
            if(con.AccountId != null){
                conMember.Account__c = con.AccountId;
            }
            conMember.Contract__c = con.Id;
            if(con.StartDate != null){
                conMember.Start_Date__c = con.StartDate;
            }
            if(con.EndDate != null){
                conMember.End_Date__c = con.EndDate;
            }
            if(con.CurrencyIsoCode != null){
                conMember.CurrencyIsoCode = con.CurrencyIsoCode;
            }
            conMember.Status__c = 'Active';
            conMember.Member_Verified_Date__c = System.TODAY(); //Date.valueOf(conMember.CreatedDate);  ;
            contractMemberList.add(conMember);
        }
        try{
            insert contractMemberList;
        }catch(Exception e){
            System.debug('++++++++++++++++errorMsg:'+e.getMessage());
        }
    }

    public void handleUpdate(List<Contract> newContracts){
        List<Indirect_Contract__c> insertMemberList = new List<Indirect_Contract__c>();
        List<Id> deleteContractIds = new List<Id>();
        
        for(Contract updatedRecord : newContracts){
            Contract oldRecord = (Contract) trigger.oldMap.get(updatedRecord.Id);
            if(updatedRecord.AccountId != oldRecord.AccountId){
                deleteContractIds.add(oldRecord.Id);
                
                Indirect_Contract__c conMember = new Indirect_Contract__c();
                if(updatedRecord.AccountId != null){
                    conMember.Account__c = updatedRecord.AccountId;
                }
                conMember.Contract__c = updatedRecord.Id;
                if(updatedRecord.StartDate != null){
                    conMember.Start_Date__c = updatedRecord.StartDate;
                }
                if(updatedRecord.EndDate != null){
                    conMember.End_Date__c = updatedRecord.EndDate;
                }
                if(updatedRecord.CurrencyIsoCode != null){
                    conMember.CurrencyIsoCode = updatedRecord.CurrencyIsoCode;
                }
                conMember.Status__c = 'Active';
                insertMemberList.add(conMember);
            }
        }
        List<Indirect_Contract__c> deleteMemberList = [Select Id from Indirect_Contract__c where Contract__c in : deleteContractIds];
        try{
            insert insertMemberList;
            delete deleteMemberList;
        }catch(Exception e){
            System.debug('++++++++++++++++errorMsg:'+e.getMessage());
        }
    }
}