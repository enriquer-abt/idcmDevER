public class InsertWorkflowEventsController {
    
    @AuraEnabled
    public static Boolean insertWorkFlowEvents(String oppId, List<Event> eventsData) {
        Boolean eventsInserted = false ;
        try{
            List<Opportunity> oppRecord = [SELECT Id, Primary_Contact__c, Name, AccountId FROM Opportunity where Id =: OppId];
            
            Account a = [SELECT Id, Name FROM Account WHERE Id =: oppRecord[0].AccountId LIMIT 1][0];
            String primaryCnt = oppRecord[0].Primary_Contact__c ;
            String activitySubject = oppRecord[0].Name + ': ';
            String accountLink = URL.getSalesforceBaseUrl().toExternalForm()+'/'+a.Id;
            String oppLink = URL.getSalesforceBaseUrl().toExternalForm()+'/'+oppRecord[0].Id;
            String activityDescription = 'Account: ' + a.Name + ': ' + accountLink + '\r\n' + 'Opportunity: ' + oppRecord[0].Name + ': ' + oppLink;
                
            List<Event> eventToInsert = new List<Event>(); 
            for(Event evt : eventsData){
                Event evtRec = new Event();
                evtRec.ActivityDate = evt.ActivityDate ; //Date.today();//evt.ActivityDate ;
                evtRec.StartDateTime = evt.StartDateTime ;
                evtRec.EndDateTime = evt.EndDateTime ;
                evtRec.Subject = activitySubject + evt.Subject ;
                evtRec.DurationInMinutes = (Integer.valueOf(evt.EndDateTime.getTime() - evt.startDateTime.getTime()))/1000/60; //15;//Integer.valueOf(evt.EndDateTime) - Integer.valueOf(evt.StartDateTime); //15; //evt.DurationInMinutes ;
                evtRec.WhatId = oppId;
                evtRec.WhoId = primaryCnt;
                evtRec.ActivityDateTime = evt.ActivityDate;
                evtRec.Description = activityDescription;
                eventToInsert.add(evtRec);
            }
            insert eventToInsert;
            eventsInserted = true;
        } catch (Exception e){
            System.debug('e' + e);
            eventsInserted = false;
        } 
        return eventsInserted ;
        
    }
    
    
    public class eventDetails {
        public String ActivityDate;
        public String Subject;
        public Integer DurationInMinutes;
        public String eventWhatId;
        public String eventWhoId;

    }



    @AuraEnabled
    public static Boolean isEURprofile() {
        Boolean isEURprofile = false ;
        try{
            isEURprofile = [SELECT Id FROM Profile WHERE id =: userinfo.getProfileId() AND Name like 'EUR%' LIMIT 1].size() > 0 ? true : false ;
        } catch (Exception e){
            System.debug('e' + e);
            isEURprofile = false;
        } 
        return isEURprofile ;


    }
}