/*
* Class Name        : CaseTriggerHandler
* Description       : Trigger Handler class for CaseTrigger trigger
* Created By        : Deloitte Team 
* Created Date      : Sep 13th, 2019
* History Version   : Created
*/
public class CaseTriggerHandler {
    /*******************************************************************************************************
* @description : It will initialize Sales Organization for newly created case .
* @param       : List of new cases
* @return      : void
* 
*/  
    public void beforeInsert(List<Case> newCaseList){
        /*Set<Id> parentAccSet = new Set<Id>();
        for(Case cs : newCaseList){
            parentAccSet.add(cs.AccountId);
        }
        
        Map<Id,Account> parentAccMap =  new Map<Id,Account>([select Id,Sales_Organization__c from Account where Id in : parentAccSet]); 

        Try{
            for(Case cs : newCaseList){
                System.debug('Sales Organization on Related Account: ' + parentAccMap.get(cs.AccountId).Sales_Organization__c);
                if(parentAccMap.get(cs.AccountId).Sales_Organization__c != null)
                    cs.Sales_Organization__c = parentAccMap.get(cs.AccountId).Sales_Organization__c;
            }
        }
        catch(Exception e){
            System.debug(' error ' + e.getMessage());
        }*/
    }
     /*******************************************************************************************************
    * @description : It will create case detail record for newly created case .
    * @param       : List of new cases
    * @return      : void
    * 
    */  
    public void handleInsert(List<Case> newCaseList){
        List<Case_Detail__c> mdFList = new List<Case_Detail__c>();

        Try{
            for(Case cs : newCaseList){
                string recordTypename = Schema.SObjectType.case.getRecordTypeInfosById().get(cs.recordtypeid).getname();
                System.debug(' == recordtypename ' + recordTypename);
                if(recordTypename != 'Masterdata request - new customer set up'){
                    
                Case_Detail__c cd = new Case_Detail__c();//= Master_Data_Form__c();
                system.debug('CAse id ' + cs.id);
                Address__c add =  new Address__c();
               
 			String childObjName =  'Case_Detail__c';
                        List<Object_Layout_Helper__mdt> sObjectFields = [Select Field_Name__c,Field_Type__c,Object_Name__c,Order__c,Account_Field__c,Label
                                                        from Object_Layout_Helper__mdt where Object_Name__c =: childObjName and Account_Field__c != null];
        String query = 'Select ';
        for(Object_Layout_Helper__mdt sObjectField : sObjectFields){
            query += String.valueOf(sObjectField.Account_Field__c);
            query += ' , ';
        }
        query = query.removeEnd(', ');
                string accountid = cs.AccountId;
                        query += ' from account where id =: accountid '; 
        System.debug('+++++++++++query:'+query);
         Account acc  = (Account)Database.query(query)[0];
                
                cd.Case__c = cs.id;

                cd.Account_Json__c = System.JSON.serialize(acc);
                
                System.debug('+++++++++++++++md:'+cd);
                mdFList.add(cd);
                
            }
            
            insert mdFList;
            }
        }
        catch(Exception e){
            System.debug(' error ' + e.getMessage());
        }
        
    }

    
}