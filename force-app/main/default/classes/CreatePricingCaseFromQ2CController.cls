public class CreatePricingCaseFromQ2CController {
    @AuraEnabled
    public static string getNewCaseFromQ2C(String pStrIdQ2C){
        Case objCase;
        Quote_to_Contract__c objQ2C;
       
        objQ2C = [SELECT Id,Name, Status__c, Account__c,SYS_Sales_Organization__c, Sales_User_Segment__c, Quote_Expiry_Date__c FROM Quote_to_Contract__c WHERE Id = :pStrIdQ2C];
         Id devRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Masterdata_request_pricing_set_up_change').getRecordTypeId();
        objCase = new Case();
        objCase.Subject = objQ2C.Name;
        objCase.Subcategory__c = 'Pricing Creation';
        objCase.Origin = 'Email';
        objCase.Distribution_Channel__c = '10 Domestic';
        objCase.Description = 'New price set up';
        objCase.AccountId = objQ2c.Account__c;
        objCase.Sales_Organization__c = objQ2C.SYS_Sales_Organization__c;
        objCase.Q2C_Price_Request__c = objQ2C.ID;
        objCase.RecordtypeID = devRecordTypeID;
        CaseWrapper tempWrapper = new CaseWrapper();
            tempWrapper.cas = objCase;    
            tempWrapper.q2c = objQ2C;
            return System.JSON.serialize(tempWrapper);
    }
    @AuraEnabled
    public static List<Case_Product__c> getCaseProds(String pStrIdQ2C){
        List<Case_Product__c> listCaseProds = new List<Case_Product__c>();
       
       
        for(Quote_to_Contract_Product__c loopQ2CProd : [SELECT Id,Product__c, End_User_Price_per_Kit__c,Quantity__c,Name, Quote_to_Contract__r.SYS_Sales_Organization__c, Quote_to_Contract__r.Name,Quote_to_Contract__r.Quote_Expiry_Date__c  FROM Quote_to_Contract_Product__c WHERE Quote_to_Contract__c = :pStrIdQ2C]){
            Case_Product__c objCaseProd = new Case_Product__c();
            objCaseProd.Product__c = loopQ2CProd.Product__c;
           
           // objCaseProd.Price_Type__c = 'Customer specific price (ZPR0)';
            objCaseProd.Valid_From__c = System.today();
            objCaseProd.Valid_To__c = Date.newInstance(System.today().year()+1,03,31);
            objCaseProd.Sales_Organization__c = loopQ2CProd.Quote_to_Contract__r.SYS_Sales_Organization__c;
            
          if( loopQ2CProd.Quote_to_Contract__r.SYS_Sales_Organization__c == '1054' || loopQ2CProd.Quote_to_Contract__r.SYS_Sales_Organization__c == 'Portugal'){
                objCaseProd.Price_Type__c = 'Customer Net price (ZPR00)';
                objCaseProd.Expiry_Date__c = loopQ2CProd.Quote_to_Contract__r.Quote_Expiry_Date__c;
            }else {
                objCaseProd.Price_Type__c = 'Customer specific price (ZPR0)';
            }
            objCaseProd.Amount__c = loopQ2CProd.End_User_Price_per_Kit__c;
            objCaseProd.Quantity__c = loopQ2CProd.Quantity__c;
            objCaseProd.Product_Description__c = loopQ2CProd.Name;
            objCaseProd.Quote__c = loopQ2CProd.Quote_to_Contract__r.Name;
           listCaseProds.add(objCaseProd);
        }
        system.debug('### listCaseProds: '+listCaseProds);
        return listCaseProds;
    }
  @AuraEnabled
    public static String saveCaseAndCaseProds(String pObjCase, List<Case_Product__c> pListCaseProds, String pObjQ2CId){
        String strAck;
        system.debug('pObjCase'+pObjCase);
        system.debug('pObjQ2CId'+pObjQ2CId);
        Savepoint sp = Database.setSavepoint();
        Case newCase = (Case)JSON.deserialize(pObjCase, Case.class);
        
       
       try{
            insert newCase;
            System.debug('###newtry###'+ newCase);
            for(Case_Product__c loopCaseProd : pListCaseProds){
                loopCaseProd.Case__c = newCase.Id;
            }
            System.debug('##pObjQ2CId'+ pObjQ2CId);
            insert pListCaseProds;
            Quote_to_Contract__c pObjQ2C = [Select SYS_Sales_Organization__c, Sales_User_Segment__c FROM Quote_to_Contract__c where Id =: pObjQ2CId];
           System.debug('###pObjQ2C' + pObjQ2C);
            
            if((pObjQ2C.SYS_Sales_Organization__c == '1054' || pObjQ2C.SYS_Sales_Organization__c == 'Portugal') && pObjQ2C.Sales_User_Segment__c == 'ID'){
                System.debug('###inside update condition');
               pObjQ2C.Status__c = 'Ready for Processing';
            }
            update pObjQ2C;
            strAck = newCase.Id;
        }
        Catch(Exception pObjExc){
            strAck = 'Failed: '+pObjExc.getMessage();
            system.debug('### stackTrace: '+pObjExc.getStackTraceString());
            Database.rollback(sp);
        }
        return strAck;
    }
    
    
}