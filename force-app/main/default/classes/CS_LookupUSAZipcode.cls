/*
* Class Name:CS_LookupUSAZipcode
* Description: CS_LookupUSAZipcode is a controller class for searchUSAZIPCode. VF page is used on sites to lookup USA Zipcode Details
* Created By: Geetha Katta
* Created Date: 11/15/2020
* Modified By : 
* Modified Date 
* User Story Number/s : ARID-4543
*/
public class CS_LookupUSAZipcode {
    public string searchZipCode{get;set;}
    public List<ZIPCodeWrapper> zipcode{get;set;}
    public Boolean showNoAccsMsg{get;set;}
    //public Boolean validationError{get;set;}
    public String strValidationMsg{get;set;}
    //defining constructor
    public CS_LookupUSAZipcode (){
        zipcode = new List<ZIPCodeWrapper>();
        showNoAccsMsg = false;
        strValidationMsg = '';
    }
    public List<ZIPCodeWrapper> getZipcode(){
        zipcode = new List<ZIPCodeWrapper>();
        system.debug('### searchziocode: '+searchZipCode);
        strValidationMsg = '';
        strValidationMsg = String.isBlank(searchZipCode)? 'Please enter Search criteria' : 
        					searchZipCode.length()<5? 'Zipcode must be at least 5 digits' : '';
        if(String.isBlank(strValidationMsg)){
        	for(Zip_Code_Mapping__c loopZIP : [SELECT Id,Zip_Code__c,
                                                ID_HOS_AE__r.Email,ID_HOS_AE__r.Phone,
                                                ID_HOS_AE__r.Manager.Email, ID_HOS_AE__r.Manager.Phone,ID_HOS_AE__r.SAP_Number__c,
                                                ID_POL_AE__r.Email,ID_POL_AE__r.Phone,
                                                ID_POL_AE__r.Manager.Email,ID_POL_AE__r.Manager.Phone,ID_POL_AE__r.SAP_Number__c,
                                                ID_Technical_Consultant__r.Email,ID_Technical_Consultant__r.Phone,
                                                ID_Technical_Consultant__r.Manager.Email,ID_Technical_Consultant__r.Manager.Phone,ID_Technical_Consultant__r.SAP_Number__c,
                                                ID_SBE__r.Email,ID_SBE__r.Phone,
                                                ID_SBE__r.Manager.Email,ID_SBE__r.Manager.Phone,ID_SBE__r.SAP_Number__c,
                                                ID_ISE__r.Email,ID_ISE__r.Phone,
                                                ID_ISE__r.Manager.Email,ID_ISE__r.Manager.Phone,ID_ISE__r.SAP_Number__c,
                                                CM_AE__r.Email,CM_AE__r.Phone,
                                                CM_AE__r.Manager.Email,CM_AE__r.Manager.Phone,CM_AE__r.SAP_Number__c,
                                                CM_Technical_Consultant__r.Email,CM_Technical_Consultant__r.Phone,
                                                CM_Technical_Consultant__r.Manager.Email,CM_Technical_Consultant__r.Manager.Phone, CM_Technical_Consultant__r.SAP_Number__c,
                                                CM_ISE__r.Email,CM_ISE__r.Phone,
                                                CM_ISE__r.Manager.Email,CM_ISE__r.Manager.Phone,CM_ISE__r.SAP_Number__c
                                                FROM Zip_Code_Mapping__c WHERE Zip_Code__c =:searchZipCode]){
            	zipcode.add(new ZIPCodeWrapper('ID HOS AE',loopZIP.ID_HOS_AE__r.Email,loopZIP.ID_HOS_AE__r.Phone,loopZIP.ID_HOS_AE__r.SAP_Number__c,loopZIP.ID_HOS_AE__r.Manager.Email,loopZIP.ID_HOS_AE__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('ID POL AE',loopZIP.ID_POL_AE__r.Email,loopZIP.ID_POL_AE__r.Phone,loopZIP.ID_POL_AE__r.SAP_Number__c,loopZIP.ID_POL_AE__r.Manager.Email,loopZIP.ID_POL_AE__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('ID Technical Consultant',loopZIP.ID_Technical_Consultant__r.Email,loopZIP.ID_Technical_Consultant__r.Phone,loopZIP.ID_Technical_Consultant__r.SAP_Number__c, loopZIP.ID_Technical_Consultant__r.Manager.Email, loopZIP.ID_Technical_Consultant__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('ID Strategic Business Executive',loopZIP.ID_SBE__r.Email,loopZIP.ID_SBE__r.Phone,loopZIP.ID_SBE__r.SAP_Number__c,loopZIP.ID_SBE__r.Manager.Email,loopZIP.ID_SBE__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('ID Inside Sales Executive',loopZIP.ID_ISE__r.Email,loopZIP.ID_ISE__r.Phone,loopZIP.ID_ISE__r.SAP_Number__c,loopZIP.ID_ISE__r.Manager.Email,loopZIP.ID_ISE__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('CM AE',loopZIP.CM_AE__r.Email,loopZIP.CM_AE__r.Phone,loopZIP.CM_AE__r.SAP_Number__c, loopZIP.CM_AE__r.Manager.Email,loopZIP.CM_AE__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('CM Technical Consultant',loopZIP.CM_Technical_Consultant__r.Email,loopZIP.CM_Technical_Consultant__r.Phone,loopZIP.CM_Technical_Consultant__r.SAP_Number__c, loopZIP.CM_Technical_Consultant__r.Manager.Email,loopZIP.CM_Technical_Consultant__r.Manager.Phone));
                zipcode.add(new ZIPCodeWrapper('CM Inside Sales Executive',loopZIP.CM_ISE__r.Email,loopZIP.CM_ISE__r.Phone,loopZIP.CM_ISE__r.SAP_Number__c,loopZIP.CM_ISE__r.Manager.Email,loopZIP.CM_ISE__r.Manager.Phone));
        	}
        }
        return zipcode;
	}
    public void currentZipCode(){
       zipcode = new List<ZIPCodeWrapper>();
       strValidationMsg = '';
       zipcode = getZipCode();
       showNoAccsMsg = String.isNotBlank(strValidationMsg)? false : zipcode.isEmpty();
    }
	public PageReference reset() {
        showNoAccsMsg = false;
        strValidationMsg = '';
        PageReference pg = new PageReference(System.currentPageReference().getURL());
        pg.setRedirect(true);
        return pg;
    }
    public class ZIPCodeWrapper{
        public String strTitle{get;set;}
        public String strEmail{get;set;}
        public String strPhone{get;set;}
        public String strSAPNum{get;set;}
        public String strManagerEmail{get;set;}
        public String strManagerPhone{get;set;}
        public ZIPCodeWrapper(String pTitle,String pEmail,String pPhone,String pSAPNum,String pManagerEmail,String pManagerPhone){
            strTitle = pTitle;
            strEmail = pEmail;
            strPhone = pPhone;
            strSAPNum = pSAPNum;
            strManagerEmail = pManagerEmail;
            strManagerPhone = pManagerPhone;
            
        }
    }
}