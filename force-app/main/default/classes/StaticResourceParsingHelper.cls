public class StaticResourceParsingHelper {
    public static String loadDataToObject(String pStrCSV,String pStrObjName){
        String resp = 'Success';
        List<sObject> listObjs;
        List<String> listFieldsData;
        List<String> listRawRecords;
        Map<String,Schema.RecordTypeInfo> mapRecordTypes;
        Map<Integer,String> mapColIndexToColName;
        Integer intTotalNumOfColumns;
        
        system.debug('### processing for obj: '+pStrObjName);
        listObjs = new List<sObject>();
        listRawRecords = new List<String>();
        mapColIndexToColName = new Map<Integer,String>();
        
        Map<String,Id> mapActId = new Map<String,Id>();
        Map<String,Id> mapConId = new Map<String,Id>();
        Map<String,Id> mapOppId = new Map<String,Id>();
        Map<String,Id> mapQ2cId = new Map<String,Id>();
        Map<String,Id> mapTerrMapId = new Map<String,Id>();
        
        //for Team Member Relationship
        if (pStrObjName == 'Team_Member__c'){
            for (Territory_Map__c  tMapList : [Select Id, Data_Seed_Id__c from Territory_Map__c where Data_Seed_Id__c != '']){
                mapTerrMapId.put(tMapList.Data_Seed_Id__c,tMapList.id);
            }
        }
        
        //for Contact Relationship
        if (pStrObjName == 'Contact'){
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }     
        }
        
        //for Opportunity Relationship
        if (pStrObjName == 'Opportunity'){
            for (Contact conList : [Select Id, Data_Seed_Id__c from Contact where Data_Seed_Id__c != '']){
                mapConId.put(conList .Data_Seed_Id__c,conList.id);
            }     
            
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }
        }
        
        //for Opportunity Line Item Relationship
        if (pStrObjName == 'OpportunityLineItem'){
            for (Opportunity oppList : [Select Id, Data_Seed_Id__c from Opportunity where Data_Seed_Id__c != '']){
                mapOppId.put(oppList.Data_Seed_Id__c,oppList.id);
            }    
        }
        
        //for Quote to Contract Relationship
        if (pStrObjName == 'Quote_to_Contract__c'){
            for (Contact conList : [Select Id, Data_Seed_Id__c from Contact where Data_Seed_Id__c != '']){
                mapConId.put(conList .Data_Seed_Id__c,conList.id);
            }     
            
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }
            
            for (Opportunity oppList : [Select Id, Data_Seed_Id__c from Opportunity where Data_Seed_Id__c != '']){
                mapOppId.put(oppList.Data_Seed_Id__c,oppList.id);
            }
        }
        
        //for Quote to Contract Line Item Relationship
        if (pStrObjName == 'Quote_to_Contract_Product__c'){
            for (Quote_to_Contract__c q2cList : [Select Id, Data_Seed_Id__c from Quote_to_Contract__c where Data_Seed_Id__c != '']){
                mapQ2cId.put(q2cList.Data_Seed_Id__c,q2cList.id);
            }    
        }
        
        try{
            pStrCSV = pStrCSV.normalizeSpace().trim().replaceAll('"','');
            mapRecordTypes = new Map<String,Schema.RecordTypeInfo>();
            if(pStrCSV.containsIgnoreCase('RecordTypeName')){
                mapRecordTypes = Schema.getGlobalDescribe().get(pStrObjName).getDescribe().getRecordTypeInfosByName();
            }
            system.debug('### mapRecordTypes: '+mapRecordTypes);
            listRawRecords = pStrCSV.split('EOL');
            system.debug('### total no.of rows incl. header: '+listRawRecords.size());
            if(listRawRecords.isEmpty()){
                resp = 'No records available in csv file';
                return resp;
            }
            pStrCSV = '';//nullifying to reduce heapsize
            intTotalNumOfColumns = countNumberOfCols(listRawRecords[0]);
            system.debug('### intTotalNumOfColumns: '+intTotalNumOfColumns);
            mapColIndexToColName = indexColumns(listRawRecords[0]);
            
            Map<String, Schema.SObjectType> m = Schema.getGlobalDescribe() ;
            Schema.SObjectType s = m.get(pStrObjName) ;   
            Schema.DescribeSObjectResult r = s.getDescribe() ;
            Map<String,Schema.SObjectField> fields = r.fields.getMap();
            
            for(Integer loopVar=1; loopVar<listRawRecords.size(); loopVar++){
                
                sObject obj = Schema.getGlobalDescribe().get(pStrObjName).newSObject();
                  
                listFieldsData = listRawRecords[loopVar].split(',');
                
                if(!listFieldsData.isEmpty()){
                    for(Integer loopVarI=0; loopVarI<listFieldsData.size(); loopVarI++){
                                    
                        String strFieldValue = listFieldsData[loopVarI].removeStart(' ').removeEnd(' ');
                        
                        if(String.isBlank(strFieldValue)){                            
                            continue;
                        }
                        system.debug('### loopVarI: '+loopVarI);
                        system.debug('### mapColIndexToColName.get(loopVarI): '+mapColIndexToColName.get(loopVarI));
                        system.debug('### listFieldsData[loopVarI]: '+strFieldValue);
                        
                        system.debug('### mapContains: '+mapRecordTypes.containsKey(listFieldsData[loopVarI]));
                        if('RecordTypeName'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapRecordTypes.containsKey(strFieldValue)){
                            obj.put('RecordTypeId',mapRecordTypes.get(strFieldValue).getRecordTypeId());
                        } 
                        else {
                            if('TeamMemTerr__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapTerrMapId.containsKey(strFieldValue)){
                                obj.put('Territory_Map__c',mapTerrMapId.get(strFieldValue));
                            } else if('AcctCont__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('AccountId',mapActId.get(strFieldValue));
                            } else if('AcctOpp__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('AccountId',mapActId.get(strFieldValue));
                            } else if('ConOpp__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapConId.containsKey(strFieldValue)){
                                obj.put('Primary_Contact__c',mapConId.get(strFieldValue));
                            } else if('OppLineOppty__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapOppId.containsKey(strFieldValue)){
                                obj.put('OpportunityId',mapOppId.get(strFieldValue));
                            } else if('AcctQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('Account__c',mapActId.get(strFieldValue));
                            } else if('ConQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapConId.containsKey(strFieldValue)){
                                obj.put('Primary_Contact__c',mapConId.get(strFieldValue));
                            } else if('OppQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapOppId.containsKey(strFieldValue)){
                                obj.put('Opportunity__c',mapOppId.get(strFieldValue));
                            } else if('Q2CLineQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapQ2cId.containsKey(strFieldValue)){
                                obj.put('Quote_to_Contract__c',mapQ2cId.get(strFieldValue));
                            } else {
                                Schema.DescribeFieldResult currentField = fields.get(mapColIndexToColName.get(loopVarI)).getDescribe();
                                if(currentField.getType() == Schema.DisplayType.Date){
                                    obj.put(mapColIndexToColName.get(loopVarI),Date.ValueOf(Date.parse(strFieldValue)));
                                } else if(currentField.getType() == Schema.DisplayType.Boolean){
                                    obj.put(mapColIndexToColName.get(loopVarI),Boolean.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Currency){
                                    system.debug('jed - currency');
                                    obj.put(mapColIndexToColName.get(loopVarI),Decimal.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Percent){
                                    system.debug('jed - percent');
                                    obj.put(mapColIndexToColName.get(loopVarI),Double.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Integer){
                                    system.debug('jed - integer');
                                    obj.put(mapColIndexToColName.get(loopVarI),Integer.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Double){
                                    system.debug('jed - double' + strFieldValue);
                                    obj.put(mapColIndexToColName.get(loopVarI),Integer.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Picklist){
                                    system.debug('jed - picklist' + '|'+strFieldValue+'|');
                                    
                                    Schema.DescribeFieldResult fieldResult = fields.get(mapColIndexToColName.get(loopVarI)).getDescribe();
                                    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                                    for( Schema.PicklistEntry pickListVal : ple){
                                        System.debug('|' + pickListVal.getLabel() +'|'+pickListVal.getValue()+'|');
                                    }   
                                    
                                    obj.put(mapColIndexToColName.get(loopVarI),strFieldValue.trim());
                                } else { 
                                    system.debug('jed - text' + strFieldValue);
                                    obj.put(mapColIndexToColName.get(loopVarI),strFieldValue);  
                                }
                            } 
                        }
                        system.debug('Test insert ' + mapColIndexToColName.get(loopVarI) + ' && ' + strFieldValue);
                    }
                    listObjs.add(obj);
                }
            }
            system.debug('### listObjs.size: '+listObjs.size());
            if(!listObjs.isEmpty()){
                insert listObjs;
            }
        }
        catch(Exception pObjEXC){
            system.debug('### pObjEXC.msg: '+pObjEXC.getMessage());
            system.debug('### pObjEXC.stackTrace: '+pObjEXC.getStackTraceString());
            resp = 'Error Msg: '+pObjEXC.getMessage()+'\n Failed at: '+pObjEXC.getStackTraceString();
        }
        return resp;
    }
    
    @future
    public static void loadDataToObjectAssync(String pStrCSV,String pStrObjName){
        String resp = 'Success';
        List<sObject> listObjs;
        List<String> listFieldsData;
        List<String> listRawRecords;
        Map<String,Schema.RecordTypeInfo> mapRecordTypes;
        Map<Integer,String> mapColIndexToColName;
        Integer intTotalNumOfColumns;
        
        system.debug('### processing for obj: '+pStrObjName);
        listObjs = new List<sObject>();
        listRawRecords = new List<String>();
        mapColIndexToColName = new Map<Integer,String>();
        
        Map<String,Id> mapActId = new Map<String,Id>();
        Map<String,Id> mapConId = new Map<String,Id>();
        Map<String,Id> mapOppId = new Map<String,Id>();
        Map<String,Id> mapQ2cId = new Map<String,Id>();
        Map<String,Id> mapTerrMapId = new Map<String,Id>();
        
        //for Team Member Relationship
        if (pStrObjName == 'Team_Member__c'){
            for (Territory_Map__c  tMapList : [Select Id, Data_Seed_Id__c from Territory_Map__c where Data_Seed_Id__c != '']){
                mapTerrMapId.put(tMapList.Data_Seed_Id__c,tMapList.id);
            }
        }
        
        //for Contact Relationship
        if (pStrObjName == 'Contact'){
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }     
        }
        
        //for Opportunity Relationship
        if (pStrObjName == 'Opportunity'){
            for (Contact conList : [Select Id, Data_Seed_Id__c from Contact where Data_Seed_Id__c != '']){
                mapConId.put(conList .Data_Seed_Id__c,conList.id);
            }     
            
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }
        }
        
        //for Opportunity Line Item Relationship
        if (pStrObjName == 'OpportunityLineItem'){
            for (Opportunity oppList : [Select Id, Data_Seed_Id__c from Opportunity where Data_Seed_Id__c != '']){
                mapOppId.put(oppList.Data_Seed_Id__c,oppList.id);
            }    
        }
        
        //for Quote to Contract Relationship
        if (pStrObjName == 'Quote_to_Contract__c'){
            for (Contact conList : [Select Id, Data_Seed_Id__c from Contact where Data_Seed_Id__c != '']){
                mapConId.put(conList .Data_Seed_Id__c,conList.id);
            }     
            
            for (Account actList : [Select Id, Data_Seed_Id__c from Account where Data_Seed_Id__c != '']){
                mapActId.put(actList.Data_Seed_Id__c,actList.id);
            }
            
            for (Opportunity oppList : [Select Id, Data_Seed_Id__c from Opportunity where Data_Seed_Id__c != '']){
                mapOppId.put(oppList.Data_Seed_Id__c,oppList.id);
            }
        }
        
        //for Quote to Contract Line Item Relationship
        if (pStrObjName == 'Quote_to_Contract_Product__c'){
            for (Quote_to_Contract__c q2cList : [Select Id, Data_Seed_Id__c from Quote_to_Contract__c where Data_Seed_Id__c != '']){
                mapQ2cId.put(q2cList.Data_Seed_Id__c,q2cList.id);
            }    
        }
        
        try{
            pStrCSV = pStrCSV.normalizeSpace().trim().replaceAll('"','');
            mapRecordTypes = new Map<String,Schema.RecordTypeInfo>();
            if(pStrCSV.containsIgnoreCase('RecordTypeName')){
                mapRecordTypes = Schema.getGlobalDescribe().get(pStrObjName).getDescribe().getRecordTypeInfosByName();
            }
            system.debug('### mapRecordTypes: '+mapRecordTypes);
            listRawRecords = pStrCSV.split('EOL');
            system.debug('### total no.of rows incl. header: '+listRawRecords.size());
            if(listRawRecords.isEmpty()){
                resp = 'No records available in csv file';
                //return resp;
            }
            pStrCSV = '';//nullifying to reduce heapsize
            intTotalNumOfColumns = countNumberOfCols(listRawRecords[0]);
            system.debug('### intTotalNumOfColumns: '+intTotalNumOfColumns);
            mapColIndexToColName = indexColumns(listRawRecords[0]);
            
            Map<String, Schema.SObjectType> m = Schema.getGlobalDescribe() ;
            Schema.SObjectType s = m.get(pStrObjName) ;   
            Schema.DescribeSObjectResult r = s.getDescribe() ;
            Map<String,Schema.SObjectField> fields = r.fields.getMap();
            
            for(Integer loopVar=1; loopVar<listRawRecords.size(); loopVar++){
                
                sObject obj = Schema.getGlobalDescribe().get(pStrObjName).newSObject();
                  
                listFieldsData = listRawRecords[loopVar].split(',');
                
                if(!listFieldsData.isEmpty()){
                    for(Integer loopVarI=0; loopVarI<listFieldsData.size(); loopVarI++){
                                    
                        String strFieldValue = listFieldsData[loopVarI].removeStart(' ').removeEnd(' ');
                        
                        if(String.isBlank(strFieldValue)){                            
                            continue;
                        }
                        system.debug('### loopVarI: '+loopVarI);
                        system.debug('### mapColIndexToColName.get(loopVarI): '+mapColIndexToColName.get(loopVarI));
                        system.debug('### listFieldsData[loopVarI]: '+strFieldValue);
                        
                        system.debug('### mapContains: '+mapRecordTypes.containsKey(listFieldsData[loopVarI]));
                        if('RecordTypeName'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapRecordTypes.containsKey(strFieldValue)){
                            obj.put('RecordTypeId',mapRecordTypes.get(strFieldValue).getRecordTypeId());
                        } 
                        else {
                            if('TeamMemTerr__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapTerrMapId.containsKey(strFieldValue)){
                                obj.put('Territory_Map__c',mapTerrMapId.get(strFieldValue));
                            } else if('AcctCont__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('AccountId',mapActId.get(strFieldValue));
                            } else if('AcctOpp__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('AccountId',mapActId.get(strFieldValue));
                            } else if('ConOpp__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapConId.containsKey(strFieldValue)){
                                obj.put('Primary_Contact__c',mapConId.get(strFieldValue));
                            } else if('OppLineOppty__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapOppId.containsKey(strFieldValue)){
                                obj.put('OpportunityId',mapOppId.get(strFieldValue));
                            } else if('AcctQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapActId.containsKey(strFieldValue)){
                                obj.put('Account__c',mapActId.get(strFieldValue));
                            } else if('ConQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapConId.containsKey(strFieldValue)){
                                obj.put('Primary_Contact__c',mapConId.get(strFieldValue));
                            } else if('OppQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapOppId.containsKey(strFieldValue)){
                                obj.put('Opportunity__c',mapOppId.get(strFieldValue));
                            } else if('Q2CLineQ2C__c'.equalsIgnoreCase(mapColIndexToColName.get(loopVarI)) && mapQ2cId.containsKey(strFieldValue)){
                                obj.put('Quote_to_Contract__c',mapQ2cId.get(strFieldValue));
                            } else {
                                Schema.DescribeFieldResult currentField = fields.get(mapColIndexToColName.get(loopVarI)).getDescribe();
                                if(currentField.getType() == Schema.DisplayType.Date){
                                    obj.put(mapColIndexToColName.get(loopVarI),Date.ValueOf(Date.parse(strFieldValue)));
                                } else if(currentField.getType() == Schema.DisplayType.Boolean){
                                    obj.put(mapColIndexToColName.get(loopVarI),Boolean.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Currency){
                                    system.debug('jed - currency');
                                    obj.put(mapColIndexToColName.get(loopVarI),Decimal.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Percent){
                                    system.debug('jed - percent');
                                    obj.put(mapColIndexToColName.get(loopVarI),Double.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Integer){
                                    system.debug('jed - integer');
                                    obj.put(mapColIndexToColName.get(loopVarI),Integer.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Double){
                                    system.debug('jed - double' + strFieldValue);
                                    obj.put(mapColIndexToColName.get(loopVarI),Integer.ValueOf(strFieldValue));
                                } else if(currentField.getType() == Schema.DisplayType.Picklist){
                                    system.debug('jed - picklist' + '|'+strFieldValue+'|');
                                    
                                    Schema.DescribeFieldResult fieldResult = fields.get(mapColIndexToColName.get(loopVarI)).getDescribe();
                                    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                                    for( Schema.PicklistEntry pickListVal : ple){
                                        System.debug('|' + pickListVal.getLabel() +'|'+pickListVal.getValue()+'|');
                                    }   
                                    
                                    obj.put(mapColIndexToColName.get(loopVarI),strFieldValue.trim());
                                } else { 
                                    system.debug('jed - text' + strFieldValue);
                                    obj.put(mapColIndexToColName.get(loopVarI),strFieldValue);  
                                }
                            } 
                        }
                        system.debug('Test insert ' + mapColIndexToColName.get(loopVarI) + ' && ' + strFieldValue);
                    }
                    listObjs.add(obj);
                }
            }
            system.debug('### listObjs.size: '+listObjs.size());
            if(!listObjs.isEmpty()){
                insert listObjs;
            }
        }
        catch(Exception pObjEXC){
            system.debug('### pObjEXC.msg: '+pObjEXC.getMessage());
            system.debug('### pObjEXC.stackTrace: '+pObjEXC.getStackTraceString());
            resp = 'Error Msg: '+pObjEXC.getMessage()+'\n Failed at: '+pObjEXC.getStackTraceString();
        }
        //return resp;
    }
    
    private static Integer countNumberOfCols(String pStrHeaderRow){
        pStrHeaderRow = pStrHeaderRow.normalizeSpace().trim().removeEnd(',');
        return pStrHeaderRow.split(',').size();
    }
    private static Map<Integer,String> indexColumns(String pStrHeaderRow){
        List<String> listColNames;
        Map<Integer,String> mapColIndexToColName;
        
        listColNames = new List<String>();
        mapColIndexToColName = new Map<Integer,String>();
        
        pStrHeaderRow = pStrHeaderRow.normalizeSpace().trim().removeEnd(',');
        listColNames = pStrHeaderRow.split(',');
        for(Integer loopVar=0; loopVar<listColNames.size(); loopVar++){
            mapColIndexToColName.put(loopVar,listColNames[loopVar]);
        }
        return mapColIndexToColName;
    }
}