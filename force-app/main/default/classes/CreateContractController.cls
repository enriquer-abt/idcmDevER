/*
* Class Name        : CreateContractController
* Description       : Controller class for CreateContractFromQ2C Aura Component.
* Created By        : Mayur Jaiswal 
* Created Date      : June 13, 2019
* History Version   : Created
*/
public class CreateContractController {
    
    /*******************************************************************************************************
    * @description : Method for retriving Q2C and Account
    * @param       : Id of Q2C record
    * @return      : ContractWrapper in string
    * 
    */
       
        @AuraEnabled
    public static String getContract(Id q2cId){
        if(q2cId != null && Contract.sObjectType.getDescribe().isCreateable()){
            Account acc;
            Quote_to_Contract__c q2c = [Select Id, Account__c, Account__r.Geography__c, Contract__c, Primary_Contact__c, Contract_Length_months__c,Original_Contract_Start_Date__c, Quote_Expiry_Date__c, Distributor_Name__c, Total_Reagent_Dollars__c, Commitment_Amount__c,Commitment_Level__c,Commitment_Volume__c from Quote_to_Contract__c where Id =: q2cId];
            Contract newContract = new Contract();
            if(q2c.Account__c != null){
                newContract.AccountId = q2c.Account__c;
                acc = [Select Id,Name from Account where id=:q2c.Account__c];
            }
            else{
                newContract.AccountId = q2c.Account__c;
                acc = new Account();
            }
            
            newContract.Distributor_Name__c = q2c.Distributor_Name__c;
            newContract.StartDate = q2c.Original_Contract_Start_Date__c;
            newContract.Status = 'Draft';
            newContract.Auto_renewal__c = null;
            newContract.OwnerExpirationNotice = '90';
            newContract.Commitment_Level__c = q2c.Commitment_Level__c;
            newContract.Commitment_Volume__c = q2c.Commitment_Volume__c;
            if(q2c.Account__c != null && q2c.Account__r.Geography__c=='USA'){
                newContract.Commitment_Amount__c =q2c.Total_Reagent_Dollars__c;
                
            }else if(q2c.Account__c != null && q2c.Account__r.Geography__c=='EUR'){
               newContract.Commitment_Amount__c =q2c.Commitment_Amount__c;
               newContract.Contract_Contact__c = q2c.Primary_Contact__c;
              }

            newContract.ContractTerm = q2c.Contract_Length_months__c != null? Integer.valueOf(q2c.Contract_Length_months__c) : newContract.ContractTerm;
            System.debug('++++++++++++q2cId:'+q2cId);
            ContractWrapper tempWrapper = new ContractWrapper();
            tempWrapper.acc = acc;    
            tempWrapper.con = newContract;
            return System.JSON.serialize(tempWrapper);
        }
        System.debug('++++++++++++q2cId:'+q2cId);
        return Label.Invalid_Q2C;
    }
    
    /*******************************************************************************************************
    * @description : Method for creating Contract Line Item
    * @param       : Id of Q2C record, Contract Record and Date
    * @return      : Contract Id
    * 
    */
    @AuraEnabled
    public static String createContractLineItem(Id q2cId, String tempCon){
        system.debug('@@@@@@@@@@@@@@@'+tempCon+'###############'+q2cId);
       
        //System.debug('+++++++++++++eDate:'+eDate);
        // Id devRecordTypeId = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('US Contract').getRecordTypeId();
        if(q2cId != null){
            Contract temp = new Contract();
            Contract newContract = (Contract)System.JSON.deserialize(tempCon, Contract.class);
            system.debug('@@@'+newContract);
            try{
                Quote_to_Contract__c existingQ2C = [Select Id,Distributor_Name__c, Contract__c,  (Select Quantity__c, End_User_Price_per_Kit__c, Annual_Test_Qty__c,Product__c,CurrencyIsoCode
                                                                from Quote_to_Contract_Product__r) from Quote_to_Contract__c where
                                                    id =: q2cId];
                 Quote_to_Contract__c q2cadditionalsites = [Select Id, (Select id, Account__c, Legacy_ID__c,Member_Name__c, Member_City__c, Member_Street__c, Member_State__c, Member_Zip_Postal_Code__c, Member_Country__c, Member_Phone__c, Distributor_Customer_Code__c, Abbott_L1_Customer_ID_QMEM__c 
                                                                from Q2C_Additional_Sites__r) from Quote_to_Contract__c where
                                                    id =: q2cId];              
                temp.RecordTypeId = newContract.RecordTypeId;
                temp.StartDate = newContract.StartDate;
               
                temp.Auto_renewal__c = newContract.Auto_renewal__c;
                temp.Status = newContract.Status;
                temp.ContractTerm = newContract.ContractTerm;
                temp.OwnerExpirationNotice = newContract.OwnerExpirationNotice;
                system.debug('@@@'+temp.Status);
                temp.Non_Renewal_Notice_Period__c = newContract.Non_Renewal_Notice_Period__c;
                temp.Name = newContract.Name;
                temp.AccountId = newContract.AccountId;
                temp.Distributor_Name__c = newContract.Distributor_Name__c;
                temp.Contract_Type__c = newContract.Contract_Type__c;
                temp.Commitment_Amount__c =newContract.Commitment_Amount__c;
                temp.Commitment_Level__c = newContract.Commitment_Level__c;
                temp.Commitment_Volume__c = newContract.Commitment_Volume__c;
                temp.Contract_Sub_Type__c = newContract.Contract_Sub_Type__c;
                temp.Contract_Contact__c = newContract.Contract_Contact__c;
                temp.Id = newcontract.Id;
                System.debug('@@@@@@@@@@@@@@@'+existingQ2C+'###############'+temp);
                
                 system.debug('@@@'+Contract.sObjectType.getDescribe().isCreateable());
                 Database.SaveResult sResult = Database.insert(temp, false);
                 System.debug('database.saveresult : ' + sResult);
                
                if(sResult.isSuccess()){
                    System.debug('Success'+temp.Id);
                    Quote_to_Contract__c q2c = [Select Id, Contract__c from Quote_to_Contract__c where id=: q2cId ];
                      q2c.Contract__c =temp.Id;
                      Update q2c;
                    system.debug('@@@'+q2c+'####'+q2c.Contract__c);
                 List<Quote_to_Contract_Product__c> q2cLineItemList = existingQ2C.Quote_to_Contract_Product__r;
                 List<Q2C_Additional_Site__c> q2cadditionalSitesList = q2cadditionalsites.Q2C_Additional_Sites__r;
                    system.debug('@@@'+q2cadditionalSitesList);
                    system.debug('@@@'+q2cadditionalSitesList.size());
                   System.debug('Success'+q2cLineItemList);
                    
                    if(!q2cLineItemList.isEmpty()){
                        List<Contract_Product__c> cLineItemList = new List<Contract_Product__c>();
                        for(Quote_to_Contract_Product__c q2cLineItem : q2cLineItemList){
                            Contract_Product__c conLineItem = new Contract_Product__c();
                            conLineItem.Contract__c = temp.Id;
                            conLineItem.Start_Date__c = temp.StartDate;
                            conLineItem.End_Date__c = temp.EndDate;
                            if(q2cLineItem.CurrencyIsoCode != null){
                                conLineItem.CurrencyIsoCode = q2cLineItem.CurrencyIsoCode;
                            }
                            if(q2cLineItem.End_User_Price_per_Kit__c != null){
                                conLineItem.Net_Price__c = q2cLineItem.End_User_Price_per_Kit__c;
                            }
                            if(q2cLineItem.Product__c != null){
                                conLineItem.Product__c = q2cLineItem.Product__c;
                            }                            
                            if(q2cLineItem.Quantity__c  != null){
                                conLineItem.Quantity__c = q2cLineItem.Quantity__c;
                            }
                            cLineItemList.add(conLineItem);
                            System.debug('+++++++++++cLineItemList:'+cLineItemList);
                        }
                        
                        insert cLineItemList;
                        
                    }
                        

                  if(!q2cadditionalSitesList.isEmpty()){
                      system.debug('@@'+!q2cadditionalSitesList.isEmpty());
                             List<Indirect_Contract__c> cMembersList = new List<Indirect_Contract__c>();
                           
                            for(Q2C_Additional_Site__c q2cAddSites  : q2cadditionalSitesList){
                                Indirect_Contract__c conMember = new Indirect_Contract__c ();
                             if(q2cAddSites.Account__c != null){
                            conMember.Contract__c = temp.Id;
                            conmember.Distributor_Customer_ID__c = q2cAddSites.Distributor_Customer_Code__c;
                            conMember.Account__c = q2cAddSites.Account__c;
                             if(q2cAddSites.Legacy_ID__c != null){
                                conMember.Legacy_ID__c = q2cAddSites.Legacy_ID__c;
                                   } 
                                } 
                                else if (q2cAddSites.Account__c == null){
                                conMember.Contract__c = temp.Id;
                                 conmember.Member_Name__c = q2cAddSites.Member_Name__c;
                                 conMember.Member_City__c = q2cAddSites.Member_City__c;
                                 conMember.Member_Street__c = q2cAddSites.Member_Street__c;
                                 conMember.Member_State__c = q2cAddSites.Member_State__c;
                                 conMember.Member_Postal_Code__c = q2cAddSites.Member_Zip_Postal_Code__c;
                                 conMember.Member_Country__c = q2cAddSites.Member_Country__c;
                                 conMember.Member_Phone__c = q2cAddSites.Member_Phone__c;
                                 conMember.Distributor_Customer_ID__c = q2cAddSites.Distributor_Customer_Code__c;
                                 conMember.Abbott_L1_Customer_ID_CMEM__c = q2cAddSites.Abbott_L1_Customer_ID_QMEM__c;
                                 
                                }
                               
                                
                               cMembersList.add(conMember);
                                 
                                
                                
                                System.debug('+++++++++++:cMembersList'+cMembersList);
                             }
                                
                      if(cMembersList.Size()>0){
                          Insert cMembersList;
                      }
                          
                          }
                     }
                 
              else{
                    System.debug('++++++++++++errorMsg:'+sResult.errors);
                    return Label.Error;
              }
          
            }catch(Exception e){
                System.debug('++++++++++++errorMsg:'+e.getMessage());
                return Label.Error;
            }
            return System.JSON.serialize(temp.Id);
        }
        else{
            return Label.Invalid_Q2C;
        }
    }
    @AuraEnabled
    public static List<RecTypes> getRecTypesContract(){
        Map<String,String> mapRecTypes;
        List<RecTypes> listRecTypes;
        
        listRecTypes = new List<RecTypes>();
        mapRecTypes = new Map<String,String>();
        for(Schema.RecordTypeInfo loopRecTypeInfo : Contract.SObjectType.getDescribe().getRecordTypeInfos()){
            if(loopRecTypeInfo.isActive() && loopRecTypeInfo.isAvailable() && !'Master'.equalsIgnoreCase(loopRecTypeInfo.getName())){
                mapRecTypes.put(loopRecTypeInfo.getName(),loopRecTypeInfo.getRecordTypeId());
                listRecTypes.add(new RecTypes(loopRecTypeInfo.getName(),loopRecTypeInfo.getRecordTypeId(),loopRecTypeInfo.isDefaultRecordTypeMapping()));
            }
        }
        return listRecTypes;
    }
    public class RecTypes{
        @AuraEnabled public String label;
        @AuraEnabled public String value;
        @AuraEnabled public Boolean isDefault;
        public RecTypes(String pStrLabel,String pStrValue,Boolean pIsDefault){
            label = pStrLabel;
            value = pStrValue;
            isDefault = pIsDefault;
        }
    }
}