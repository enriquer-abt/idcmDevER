/*
* Class Name: UpdateAccountFrequencyBatch
* Description: UpdateAccountFrequencyBatch class is a Batch Class
                This class to update  frequency field of account whcih have closed Opportunies in current month.
* Created By:Geetha
  Story: ARID-6692
  Created Date : 07/12/2022
*/
				
Global class UpdateAccountFrequencyBatch implements Database.Batchable<SObject> {
    global Database.QueryLocator start (Database.BatchableContext BC) {
        //return Database.getQueryLocator([Select Id, (SELECT Id, CloseDate FROM Opportunities WHERE CloseDate < LAST_N_DAYS:30) FROM Account]);  
       // return Database.getQueryLocator([Select Id, Geography__c, January_Frequency__c, February_Frequency__c, March_Frequency__c, April_Frequency__c, May_Frequency__c, June_Frequency__c, July_Frequency__c, August_Frequency__c, Septmember_Frequency__c, October_Frequency__c, November_Frequency__c, December_Frequency__c, (SELECT Id, CloseDate, OwnerId FROM Opportunities WHERE CloseDate = THIS_YEAR AND Owner.Profile.Name like '%ID%' and Probability = 100) FROM Account WHERE Geography__c = 'APAC']); 
         return Database.getQueryLocator([Select Id, Geography__c, January_Frequency__c, February_Frequency__c, March_Frequency__c, April_Frequency__c, May_Frequency__c, June_Frequency__c, July_Frequency__c, August_Frequency__c, Septmember_Frequency__c, October_Frequency__c, November_Frequency__c, December_Frequency__c, (SELECT Id, CloseDate, OwnerId FROM Opportunities WHERE CloseDate = THIS_YEAR AND Owner.Profile.Name like '%ID%' and Probability = 100) FROM Account WHERE Geography__c In ('APAC', 'CHN','IND') AND Id IN (SELECT AccountId FROM Opportunity WHERE CloseDate = THIS_YEAR AND Owner.Profile.Name like '%ID%' and Probability = 100)]);
    }
    global void execute(Database.BatchableContext BC, List<Account> accList) {
        if( accList != null && !accList.isEmpty() ){
            List<Account> accsToUpdate = new list<Account>();
            for(Account ac: accList){
                System.debug('acc loop');
                List<Integer> closedMonthDetails = new list<Integer>(); //++
                for(Opportunity op: ac.Opportunities){
                    date closedDate = op.CloseDate;
                    Integer closedMonth = closedDate.month();
                    Boolean updateThisAc = false;
                    if(closedMonthDetails.isEmpty() ){
                        closedMonthDetails.add(closedMonth);
                    } else if (!closedMonthDetails.contains(closedMonth)) {
                        closedMonthDetails.add(closedMonth);
                    }
                }
                if(!closedMonthDetails.isEmpty()){
                    if(closedMonthDetails.contains(1)){
                        ac.January_Frequency__c = 1;
                    }else{
                        ac.January_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(2)){
                        ac.February_Frequency__c = 1;
                    }else{
                        ac.February_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(3)){
                        ac.March_Frequency__c = 1;
                    }else{
                        ac.March_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(4)){
                        ac.April_Frequency__c = 1;
                    }else{
                        ac.April_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(5)){
                        ac.May_Frequency__c = 1;
                    }else{
                        ac.May_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(6)){
                        ac.June_Frequency__c = 1;
                    }else{
                        ac.June_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(7)){
                        ac.July_Frequency__c = 1;
                    }else{
                        ac.July_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(8)){
                        ac.August_Frequency__c = 1;
                    }else{
                        ac.August_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(9)){
                        ac.Septmember_Frequency__c = 1;
                    }else{
                        ac.Septmember_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(10)){
                        ac.October_Frequency__c = 1;
                    }else{
                        ac.October_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(11)){
                        ac.November_Frequency__c = 1;
                    }else{
                        ac.November_Frequency__c = 0;
                    }
                    if(closedMonthDetails.contains(12)){
                        ac.December_Frequency__c = 1;
                    }else{
                        ac.December_Frequency__c = 0;
                    }
                    accsToUpdate.add(ac);
                }
                
            }
            
            System.debug('accsToUpdate' + accsToUpdate);
            update accsToUpdate ;
        }
        
    }
    global void finish(Database.BatchableContext BC) {
        System.debug('listsize:');
    }
}