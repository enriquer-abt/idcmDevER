/*
* Class Name        : CloneOrderProductsController
* Description       : Controller class for CloneOrderWithProducts Aura Component - ARID2639.
* Created By        : Geetha Katta
* Created Date      : Dec 3, 2019
* History Version   : Created (ARID-2639)
*/

public class CloneOrderProductsController{
    /*******************************************************************************************************
    * @description : Method for Cloning Order With Products
    * @param       : Id of Source Order Record and Order fields
    * @return      : Id of Cloned Order
    * 
    */
    @AuraEnabled
    public static String cloneOrderWithProducts(String sourceOrderId,Order clonedOrd){
        OrderItem clonedOI;
        string recordtypeID; 
        String strQueryOI;
       List<OrderItem> listOrderItems = new List<OrderItem>();
        try{
            clonedOrd.Id = null;
            clonedOrd.Status = 'Not Submitted';
            if(clonedOrd.RecordTypeId == '0121U000000NdqpQAC')
            clonedOrd.Estimated_Ship_Date__c = null;
            clonedOrd.Shipping_Status__c = '';
            clonedOrd.Description = '';
            
            clonedOrd.Pricebook2Id = [SELECT Pricebook2Id FROM Order WHERE Id = :sourceOrderId].Pricebook2Id;
            insert clonedOrd;
            strQueryOI = 'SELECT ';
            for(Schema.SObjectField queryForOrdItem : Schema.getGlobalDescribe().get('OrderItem').getDescribe().fields.getMap().values()){
                strQueryOI += queryForOrdItem+',';
            }
            strQueryOI = strQueryOI.removeEnd(',');
            strQueryOI += ' FROM OrderItem WHERE OrderId = :SourceOrderId';
            for(OrderItem orderProducts : Database.query(strQueryOI)){
                clonedOI = orderProducts.clone(false,true,false,false);
                clonedOI.OrderId = ClonedOrd.Id;
                listOrderItems.add(ClonedOI);
            }
            if(!listOrderItems.isEmpty()){
                insert listOrderItems;
            }
            return clonedOrd.Id;
        }
        catch(Exception clonedOrdExc){
            system.debug('### exception: '+clonedOrdExc.getMessage());
            system.debug('### stackTrace: '+clonedOrdExc.getStackTraceString());
            throw clonedOrdExc;
        }
    }
}