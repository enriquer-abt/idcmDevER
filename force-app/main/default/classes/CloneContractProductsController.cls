/*
* Class Name        : CloneContractProductsController
* Description       : Controller class for CloneContractWithProducts Aura Component - ARID4391.
* Created By        : Geetha Katta
* Created Date      : June 16, 2020
* History Version   : Created (ARID-4391)
*/
public class CloneContractProductsController {
    /*******************************************************************************************************
    * @description : Method for Cloning Contract With Products
    * @param       : Id of Source Contract Record and Contract fields
    * @return      : Id of Cloned Contract
    * 
    */
    @AuraEnabled
    public static String cloneContractWithProducts(String sourceConId,Contract clonedCon){
      //Intializing the Contract Product object
        Contract_Product__c clonedConLineItem;
     // Query to get the contract products 
        String strQueryCP;
       List<Contract_Product__c> listConLineItems = new List<Contract_Product__c>();
        try{
            Contract objCon = [SELECT Pricebook2Id,AccountId FROM Contract WHERE Id = :sourceConId];
            clonedCon.Id = null;
            clonedCon.AccountId = objCon.AccountId;
            clonedCon.Status = 'Draft';
            clonedCon.Pricebook2Id = objCon.Pricebook2Id;
            clonedCon.ContractTerm = Integer.valueOf(clonedCon.ContractTerm);
            system.debug('### Acc: '+clonedCon.AccountId);
            insert clonedCon;
            strQueryCP = 'SELECT ';
            for(Schema.SObjectField queryForContractProduct : Schema.getGlobalDescribe().get('Contract_Product__c').getDescribe().fields.getMap().values()){
                strQueryCP+= queryForContractProduct+',';
            }
            strQueryCP = strQueryCP.removeEnd(',');
            strQueryCP += ' FROM Contract_Product__c WHERE Contract__c = :sourceConId';
            for(Contract_Product__c conLineItems : Database.query(strQueryCP)){
                clonedConLineItem = conLineItems.clone(false,true,false,false);
                clonedConLineItem.Contract__c = clonedCon.Id;
                listConLineItems.add(clonedConLineItem);
            }
            if(!listConLineItems.isEmpty()){
                insert listConLineItems;
            }
            return clonedCon.Id;
        }
        catch(Exception clonedConExc){
            system.debug('### exception: '+clonedConExc.getMessage());
            system.debug('### stackTrace: '+clonedConExc.getStackTraceString());
            throw clonedConExc;
        }
    }

}