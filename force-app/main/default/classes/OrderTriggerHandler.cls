/*
* Class Name        : OrderTriggerHandler
* Description       : Trigger Handler class for Order trigger
* Created By        : Deloitte Team
* Created Date      : Oct 09, 2019
* History Version   : Created
*/
public class OrderTriggerHandler {

    /*******************************************************************************************************
    * @description : Method to default pricebook on order for custom Account
    * @param       : null
    * @return      : void
    * 
    */
    public static void defaultPriceBook(List<Order> lstOrders){
        
        Set<ID> accIDs = new Set<ID>();
        Set<String> priceBookNames = new Set<String>();
        Map<String,ID> mapPbIdWithPbName = new Map<String,ID>();
        Map<Id,String> mapAccountIdWithPriceBookName = new Map<Id,String>();
         
        //get the account Ids into a set
        for(Order opp : (List<Order>)Trigger.new){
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
        for(Order ord : (List<Order>)Trigger.new){
            if(mapAccountIdWithPriceBookName.containsKey(ord.AccountId)){
                String pbName = mapAccountIdWithPriceBookName.get(ord.AccountId);
                if(mapPbIdWithPbName.containsKey(pbName)){
                    System.debug('-mapPbIdWithPbName.get(pbName) ' + mapPbIdWithPbName.get(pbName));
                    ord.Pricebook2Id = mapPbIdWithPbName.get(pbName);
                }
            }
        }
}
    
}