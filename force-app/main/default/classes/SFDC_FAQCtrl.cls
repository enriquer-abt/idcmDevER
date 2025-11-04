/*****************************************************************************************
* NAME         :  SFDC_FAQCtrl
* DESCRIPTION  :  Controller to implement fetch FAQ Links
* @AUTHOR      :  Amarender Pasham
* @DATE 		 :		18th July 2019 
*/
public class SFDC_FAQCtrl {
    /**
* method       :  fetchFAQLinks()
* Parameters   :  None
* Description  :  Method to fetch FAQ Links from SFDC_FAQ_Links__mdt object
* @AUTHOR      :  Amarender Pasham
* @DATE 		 :		18th July 2019 
**/
    @AuraEnabled
    public static LightningResponse fetchFAQLinks(){
        LightningResponse resp = new LightningResponse();
        resp.bIsSuccess=false;
        try{
            List<SFDC_FAQ_Links__mdt> objAssessment = [SELECT label,Question__c,Answer__c,isLink__c FROM SFDC_FAQ_Links__mdt];
            
            List<SFDC_FAQCtrl.FAQLinksWrapper> FAQLinksWrapperInformation = new List<SFDC_FAQCtrl.FAQLinksWrapper>();
            for (SFDC_FAQ_Links__mdt objInList : objAssessment){
                SFDC_FAQCtrl.FAQLinksWrapper obj = new FAQLinksWrapper(objInList);
                FAQLinksWrapperInformation.add(obj);
            }
            FAQLinksWrapperInformation.sort();
            System.debug('FAQLinksWrapperInformation : ' + FAQLinksWrapperInformation);
            resp.put('response',FAQLinksWrapperInformation);
            resp.bIsSuccess=true;
        }
        catch(Exception ex){
            System.debug('Error Occured');
        }
        
        return resp; 
    }
    
    /**
* class        :  FAQLinksWrapper
* Description  :  Wrapper class to display data in the lightning component
* @AUTHOR      :  Amarender Pasham
* @DATE 		 :		18th July 2019 
**/
    public class FAQLinksWrapper implements Comparable{	
        
        @AuraEnabled
        public String label{get;set;}
        @AuraEnabled
        public String answer{get;set;}
        @AuraEnabled
        public String question{get;set;}
        @AuraEnabled
        public Boolean isLink{get;set;}
        
        public FAQLinksWrapper(SFDC_FAQ_Links__mdt links){            
            this.label= links.label;           
            this.answer= links.Answer__c;
            this.question = links.Question__c;
            this.isLink = links.isLink__c;
        }
        
        /**
            * The comparator method used in sorting
            *
            * @param obj The object to compare to
            * @return the integer value of the comparison between the objects
            */
        public Integer compareTo(Object obj) {
          FAQLinksWrapper faqLinks = (FAQLinksWrapper)(obj);

            if (this.label > faqLinks.label) {
                return 1;
            }

            if (this.label == faqLinks.label) {
                return 0;
            }

            return -1;
        }
    }
}