/*
* Class Name        : RecordEditController
* Description       : Controller class for RecordEdit component
* Created By        : Deloitte Team 
* Created Date      : Sep 13th, 2019
* History Version   : Created 
*/
public class RecordEditController {
	
    /*******************************************************************************************************
    * @description : It will fetch all case details fields value and return to component.
    * @param       : current record id.
    * @return      : string
    * 
    */     
    @AuraEnabled
    public static String getLayoutFields(String currentRecordId){
        String countryOldValue = '';
        String cityOldValue = '';
        
        //Map<String,String> oldValueMap = (Map<String,String>) JSON.deserializeUntyped()
        List<FeildValueWrapper> wrapperList = new List<FeildValueWrapper>();
        String sObjName = Id.valueOf(currentRecordId).getSObjectType().getDescribe().getName();
        String childObjName =    Label.Master_Data_Form; //'Case_Detail__c';
        List<Object_Layout_Helper__mdt> sObjectFields = [Select Field_Name__c,Field_Type__c,Object_Name__c,Order__c,Account_Field__c,Label
                                                        from Object_Layout_Helper__mdt where Object_Name__c =: childObjName order by Order__c];
        String query = 'Select Last_Response_Captured__c, ';
        for(Object_Layout_Helper__mdt sObjectField : sObjectFields){
            query += String.valueOf(sObjectField.Field_Name__c);
            query += ' , ';
        }
        query = query.removeEnd(', ');
        query += ' from ' + childObjName + ' where Case__c =: currentRecordId';
        System.debug('+++++++++++query:'+query);
        sObject tempSObject = Database.query(query)[0];
        
        
        String oldResponse = tempSObject.get('Last_Response_Captured__c') != null ? String.valueOf(tempSObject.get('Last_Response_Captured__c')) : '';
        Map<String,String> oldValueMap = new Map<String,String>();
        
        Map<String, Object> tempOldValueMap  = String.isNotBlank(oldResponse) ?(Map<String,Object>)JSON.deserializeUntyped(oldResponse) : new Map<String,Object>();
        
        for(String oldKey : tempOldValueMap.keySet()) {
            oldValueMap.put(oldKey, String.valueOf(tempOldValueMap.get(oldKey)));
        }
        System.debug('------oldValueMap---'+oldValueMap);
        
        
        Account acc;
        System.debug('--------'+tempSObject.get(String.valueOf('Account_Json__c')));
        if(tempSObject.get(String.valueOf('Account_Json__c')) != null)
        	acc  = (Account) System.JSON.deserialize(String.valueOf(tempSObject.get(String.valueOf('Account_Json__c'))), Account.class);               
        System.debug('+++++++++++++++acc:'+acc);
        for(Object_Layout_Helper__mdt sObjectField : sObjectFields){
            if(sObjectField.Field_Name__c == 'Account_Field__c'){
                acc  = (Account) System.JSON.deserialize(String.valueOf(tempSObject.get(String.valueOf(sObjectField.Field_Name__c))), Account.class);               
                System.debug('+++++++++++++++acc:'+acc); 
             
            }
        }
        for(Object_Layout_Helper__mdt sObjectField : sObjectFields){
            FeildValueWrapper fvWrapper = new FeildValueWrapper();
            fvWrapper.fieldLabel = sObjectField.Label;
            System.debug('- sObjectField ' +  sObjectField.Account_Field__c);
            //if(sObjectField.Label == 'City'){
                // Account acc = (Account) System.JSON.deserialize(String.valueOf(tempSObject.get(String.valueOf(sObjectField.Field_Name__c))), Account.class);               
                //fvWrapper.oldValue =  sObjectField.Account_Field__c != null ? String.valueOf(acc.get(sObjectField.Account_Field__c)) : '';  //cityOldValue;
                String newValue = String.valueOf(tempSObject.get(String.valueOf(sObjectField.Field_Name__c)));
                
            	System.debug('+++++++++++++++newValue:'+newValue+'++++++++++++oldValue:'+cityOldvalue);
                if(newValue != ''){
                    fvWrapper.newValue = newValue;
                }
                else{
                    fvWrapper.newValue = '';
                }
            	System.debug('---69---');
            	fvWrapper.oldValue = String.isNotBlank(oldValueMap.get(String.valueOf(sObjectField.Field_Name__c))) ? oldValueMap.get(String.valueOf(sObjectField.Field_Name__c)) : '';
                System.debug('---71---'+fvWrapper.oldValue);    
                fvWrapper.fieldOrder = String.valueOf(sObjectField.Field_Name__c);
            if(sObjectField.Field_Name__c != 'Account_JSON__c'){
            	wrapperList.add(fvWrapper);   
            }
           // }
        }
        System.debug('+++++++++++sObjectList:'+wrapperList);
        return System.JSON.serialize(wrapperList);
    }
    
    /*******************************************************************************************************
    * @description : It will update the case details fields values.
    * @param       : current record id, updated field values.
    * @return      : string
    * 
    */        
    @AuraEnabled
    public static String updateRecord(String updatedValues,String currentRecordId){
        List<FeildValueWrapper> newValueList = (List<FeildValueWrapper>)System.JSON.deserialize(updatedValues, List<FeildValueWrapper>.class);
        System.debug('+++++++++newValueList:'+newValueList);
        Map<String,String> newValueMap = new Map<String,String>();
        for(FeildValueWrapper newValueWarpper : newValueList){
            newValueMap.put(newValueWarpper.fieldOrder, newValueWarpper.newValue);
        }
        String sObjName = Id.valueOf(currentRecordId).getSObjectType().getDescribe().getName();
        String childObjName = Label.Master_Data_Form; //'Case_Detail__c';
        List<Object_Layout_Helper__mdt> sObjectFields = [Select Field_Name__c,Field_Type__c,Object_Name__c,Order__c,Label
                                                        from Object_Layout_Helper__mdt where Object_Name__c =: childObjName];
        String query = 'Select ';
        for(Object_Layout_Helper__mdt sObjectField : sObjectFields){
            query += String.valueOf(sObjectField.Field_Name__c);
            query += ' , ';
        }
        query += ' Case__r.AccountId , ';
        query = query.removeEnd(', ');
        query += ' from ' + childObjName + ' where Case__c =: currentRecordId';
        System.debug('+++++++++++query:'+query);
        String oldValueToUpdate = '';
        sObject tempSObject = Database.query(query)[0];
        Case_Detail__c tempCase = (Case_Detail__c)tempSObject;
       // Id accId = tempCase.Case__r.AccountId;
       // Account acc = [select Id,Invoicing_Country__c, Invoicing_Street__c from account where id =: accId];
        
        Map<String,String> oldValueToUpdateMap = new Map<String,String>();
            
        
        for(FeildValueWrapper newValueWrapper : newValueList){
            
            System.debug('-------newValueWrapper----'+newValueWrapper);
            oldValueToUpdateMap.put(newValueWrapper.fieldOrder,newValueWrapper.oldValue);
            
            
            if(newValueWrapper.fieldOrder == 'Invoicing_Street__c'){
                tempSObject.put('Street__c', newValueMap.get(newValueWrapper.fieldOrder));
            }
            else if(newValueWrapper.fieldOrder == 'Invoicing_Country__c'){
                tempSObject.put('Country__c', newValueMap.get(newValueWrapper.fieldOrder));
            }
            else{
                if((tempSObject.get(newValueWrapper.fieldOrder) != newValueMap.get(newValueWrapper.fieldOrder)) && newValueMap.get(newValueWrapper.fieldOrder) != ''){
                    tempSObject.put(newValueWrapper.fieldOrder, newValueMap.get(newValueWrapper.fieldOrder));
                }
            }
            
            
            //tempSObject.put('Account_Json__c', System.JSON.serialize(acc));
        }
        
        oldValueToUpdate = JSON.serialize(oldValueToUpdateMap);
        System.debug('---oldValueToUpdate-'+oldValueToUpdate);
        
        try{
            if(oldValueToUpdate.length() > 5)
            	tempSObject.put('Last_Response_Captured__c', oldValueToUpdate);
            update tempSObject;
            
        }catch(Exception e){
            System.debug('----e--'+e.getMessage());
           // throw new AuraHandledException('Error: '+ e.getMessage());
            return 'Error';
        }
         return 'Success';
    }
}