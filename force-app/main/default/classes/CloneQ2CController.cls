public class CloneQ2CController {
    
    @AuraEnabled
    public static String getContract(Id q2cId){
        String name = 'search...';
        Account acc = new Account();
        Contact con = new Contact();
        if(q2cId != null){
            Quote_to_Contract__c q2c = [Select Id,Opportunity__c, Account__c, Account__r.name, Opportunity__r.Name, Status__c, Request_Type__c,
                                        Primary_Contact__c, There_is_NO_related_Opportunity__c, recordtype.name, Request_Subtype__c,
                                        Equipment_Acquisition_Type__c, Sales_User_Segment__c, Distributor_Name__c, 
                                        Contract_Length_months__c, Legacy_ID__c, Original_Contract_Start_Date__c,
                                        IDN_Name__c from Quote_to_Contract__c where Id =: q2cId];
        	System.debug('+++++++q2c:'+q2c.RecordType.Name+'++++++++++++Account__c:'+q2c.Account__r.Name);
            q2c.Status__c = 'Not Submitted';
            Q2CWrapper tempWrapper = new Q2CWrapper(acc,q2c,con,name);
            tempWrapper.acc = acc;    
            tempWrapper.Q2C = q2c;
            tempWrapper.con = con;
            return System.JSON.serialize(tempWrapper);
        }
        return Label.Invalid_Q2C;
    }
    
    @AuraEnabled
    public static String createQ2C(String tempCon){
        Quote_to_Contract__c temp = new Quote_to_Contract__c();
        Q2CWrapper wrapper = (Q2CWrapper)System.JSON.deserialize(tempCon, Q2CWrapper.class);
        Quote_to_Contract__c newQ2C = wrapper.Q2C;
        temp.Account__c = newQ2C.Account__c;
        temp.Status__c = newQ2C.Status__c;
        temp.Opportunity__c = newQ2C.Opportunity__c;
        temp.There_is_NO_related_Opportunity__c = newQ2C.There_is_NO_related_Opportunity__c;
        temp.Equipment_Acquisition_Type__c = newQ2C.Equipment_Acquisition_Type__c;
        temp.Sales_User_Segment__c = newQ2C.Sales_User_Segment__c;
        temp.Distributor_Name__c = newQ2C.Distributor_Name__c;
        temp.Contract_Length_months__c = newQ2C.Contract_Length_months__c;
        temp.Request_Type__c = newQ2C.Request_Type__c;
        temp.Request_Subtype__c = newQ2C.Request_Subtype__c;		
        temp.RecordTypeId = newQ2C.RecordTypeId;        
        temp.Legacy_ID__c = newQ2C.Legacy_ID__c;
        temp.Original_Contract_Start_Date__c = newQ2C.Original_Contract_Start_Date__c;
        temp.IDN_Name__c = newQ2C.IDN_Name__c;
        insert temp;
        return System.JSON.serialize(temp.Id);
    }    
}