public class CreateEditTenderChecklistController {
    @AuraEnabled
    public static List<iChecklist> getChecklistItems(String pStrOppyId){
        List<Tender_Checklist__c> listTC = new List<Tender_Checklist__c>();
        List<Tender_Checklist_Item__c> listCIs = new List<Tender_Checklist_Item__c>();
        List<iChecklist> listTCIs = new List<iChecklist>();
        Map<String,Tender_Checklist_Master__c> mapQnToTCM = new Map<String,Tender_Checklist_Master__c>();
        
        mapQnToTCM = getMapTCM(pStrOppyId);
        //### if Checklist items already saved
        if([SELECT count() FROM Tender_Checklist__c WHERE Opportunity__c = :pStrOppyId AND Status__c = 'Active'] >= 1){
            for(Tender_Checklist_Item__c loopTCI : [SELECT Id,Current_Score__c,Legacy_ID__c,Question__c,Region__c,
                                                        Status__c,Name,Response__c,Tender_Checklist__c,Comments__c,
                                                        Actions_Needed_Deadlines__c,Resources_and_Leads_for_Actions__c
                                                        FROM Tender_Checklist_Item__c 
                                                        WHERE Tender_Checklist__r.Opportunity__c = :pStrOppyId]){
                listTCIs.add(new iChecklist(loopTCI,Integer.valueOf(mapQnToTCM.get(loopTCI.Question__c).Weightage__c),mapQnToTCM.get(loopTCI.Question__c).Type__c));
            }
        }
        //### Checklist items not save already
        else{
			listTCIs = prepareTCIs(mapQnToTCM);
        }
        return listTCIs;
    }
    private static Map<String,Tender_Checklist_Master__c> getMapTCM(String pStrOppyId){
        Map<String,Tender_Checklist_Master__c> mapQnToTCM = new Map<String,Tender_Checklist_Master__c>();
		        
        String strOppyRecTypeName = [SELECT RecordType.DeveloperName FROM Opportunity WHERE Id = :pStrOppyId].RecordType.DeveloperName;
        for(Tender_Checklist_Master__c loopTCM : [SELECT Id,Available_Record_Types__c,Description__c,Legacy_ID__c,
                                                  Order__c,Region__c,Status__c,Type__c,Version__c,Weightage__c,
                                                  Question__c 
                                                  FROM Tender_Checklist_Master__c 
                                                  WHERE Status__c = 'Active' ORDER BY Type__c,Order__c]){
           	if(String.isNotBlank(loopTCM.Available_Record_Types__c) && loopTCM.Available_Record_Types__c.containsIgnoreCase(strOppyRecTypeName)){
            	mapQnToTCM.put(loopTCM.Question__c,loopTCM);  
                system.debug('@@@'+mapQnToTCM);
            }
        }
        return mapQnToTCM;
        
    }
    private static List<iChecklist> prepareTCIs(Map<String,Tender_Checklist_Master__c> pMapQnToTCM){
        Tender_Checklist_Item__c objTCI;
        List<iChecklist> listTCIs = new List<iChecklist>();
        
        for(Tender_Checklist_Master__c loopTCM : pMapQnToTCM.values()){
            objTCI = new Tender_Checklist_Item__c();
            objTCI.Question__c = loopTCM.Question__c;
            objTCI.Region__c = loopTCM.Region__c;
            objTCI.Legacy_ID__c = loopTCM.Legacy_ID__c;
            objTCI.Actions_Needed_Deadlines__c = '';
            objTCI.Comments__c = '';
            objTCI.Resources_and_Leads_for_Actions__c = '';
            objTCI.Response__c = false;
            listTCIs.add(new iChecklist(objTCI,Integer.valueOf(loopTCM.Weightage__c),loopTCM.Type__c));
            system.debug('@@@'+listTCIs);
        }
        return listTCIs;
        
    }
    @AuraEnabled
    public static String saveChecklistItems(String pStrScoreItemsJSON,String pStrOppyId,Integer pTotalScore){
        String strSaveResp = 'SUCCESS';
        Tender_Checklist__c objTC;
        Tender_Checklist_Item__c objTCI;
        List<Tender_Checklist_Item__c> listCIs = new List<Tender_Checklist_Item__c>();
        List<iChecklist> listTCIs = new List<iChecklist>();
        
        try{
            listTCIs = (List<CreateEditTenderChecklistController.iChecklist>)JSON.deserialize(pStrScoreItemsJSON,List<CreateEditTenderChecklistController.iChecklist>.class);
            system.debug('### listTCIs.size: '+listTCIs.size());
            if(!listTCIs.isEmpty()){
                if(listTCIs[0].objTCI.Tender_Checklist__c == null){
                    objTC = new Tender_Checklist__c(Opportunity__c=pStrOppyId,Status__c='Active',Tender_Checklist_Total__c=pTotalScore);
                    insert objTC;
                }
                else{
                    objTC = new Tender_Checklist__c(Id=listTCIs[0].objTCI.Tender_Checklist__c,Tender_Checklist_Total__c=pTotalScore);
                    update objTC;
                }
                for(iChecklist loopTCI : listTCIs){
                    objTCI = loopTCI.objTCI;
                    objTCI.Current_Score__c = objTCI.Response__c? loopTCI.intWeightage : 0;
                    if(objTCI.Tender_Checklist__c == null){
                        objTCI.Tender_Checklist__c = objTC.Id;
                    }
                    listCIs.add(objTCI);
                }
                upsert listCIs;
            }
            else{
                strSaveResp = 'No Tender Scorecard Items to save!';
            }
        }
        catch(Exception pObjExc){
            strSaveResp = pObjExc.getMessage();
            system.debug('### pObjExc.getMessage: '+pObjExc.getMessage());
            system.debug('### pObjExc.stack: '+pObjExc.getStackTraceString());
        }
        return strSaveResp;
    }
    public class iChecklist{
        @AuraEnabled
        public Tender_Checklist_Item__c objTCI;
        @AuraEnabled
        public Integer intWeightage;
        @AuraEnabled
        public Integer intScore;
        @AuraEnabled
        public String strType;
        public iChecklist(Tender_Checklist_Item__c pObjTCI,Integer pIntWeightage,String pStrType){
            objTCI = pObjTCI;
            intWeightage = pIntWeightage;
            strType = pStrType;
            intScore = pObjTCI.Response__c? pIntWeightage : 0;
        }
    }
}