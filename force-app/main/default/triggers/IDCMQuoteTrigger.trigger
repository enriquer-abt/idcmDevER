/*
* Trigger Name        : IDCMQuoteTrigger
* Description       : Trigger for Customer Study
* Created By        : Felix Markman
* Created Date      : July 25, 2023
* History Version   : Created
* Updated By:       : Felix Markman : ARID-7843
* Refactored in ARID-8602 to improve opportunity update efficiency 
*/
trigger IDCMQuoteTrigger on SBQQ__Quote__c (after update) {
    if(!TriggerCustomSetting__c.getInstance().Disable_All_Triggers__c){
        // check if prior value of Quote CONTRACT ATTACHED was false and is now TRUE
        System.debug('IDCMQuoteTrigger');
        List<dsfs__DocuSign_Status__c> incompleteStatusRecords = [SELECT Id, dsfs__DocuSign_Envelope_ID__c, dsfs__Envelope_Status__c, dsfs__Opportunity__c, Quote_Lookup__c, Quote_Lookup__r.SBQQ__Opportunity2__c 
                                                                          FROM  dsfs__DocuSign_Status__c 
                                                                          WHERE dsfs__Envelope_Status__c != 'Completed' 
                                                                          AND dsfs__Envelope_Status__c != 'Void'];
        List<SBQQ__Quote__c> quoteIds = new List< SBQQ__Quote__c >();
        for (SBQQ__Quote__c quote: Trigger.new) {
            Id sharedOpportunity = quote.SBQQ__Opportunity2__c;
            // Only perform the query and updates if there is an opportunity linked
            if(sharedOpportunity != null){
                // if a quote in the trigger has an opportunity lookup, and if the Contract Attached checkbox on the quote is checked 
                // (this is done when the DocuSign Status record is marked Completed via DocuSign integration
                // add the quote to the update list so that related envelopes are voided via REST API callout
                SBQQ__Quote__c oldQuoteState = Trigger.oldMap.get(quote.Id);
                if(oldQuoteState.CONTRACT_ATTACHED__c == false ){
                    if(quote.CONTRACT_ATTACHED__c == true && quote.SBQQ__Status__c == 'Approved'){
                       quoteIds.add(quote);
                    }
                } 
            } 
        }
        
        // iterate over envelopes that are not completed and not void
        // then find only those related to the quote records of interest to this trigger
        List<dsfs__DocuSign_Status__c> updateEnvelopeList = new List<dsfs__DocuSign_Status__c>();
        for(dsfs__DocuSign_Status__c ds : incompleteStatusRecords){
           for(SBQQ__Quote__c q : quoteIds){
               if(ds.Quote_Lookup__c == q.Id || ds.dsfs__Opportunity__c == q.SBQQ__Opportunity2__c){
                   // initiate DocuSign Apex Callout to void unsigned envelopes since this quote has a signed envelope
                   DocuSignAPICallClass.voidEnvelope(ds.dsfs__DocuSign_Envelope_ID__c);
                   ds.dsfs__Envelope_Status__c = 'Void';
                   updateEnvelopeList.add(ds);
               }
           }             
       }
        update updateEnvelopeList;
    }
}