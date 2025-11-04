/** 
    Author: Amit
    Created date: 26 May 2011
    Description: This is a helper class with methods needed to clone a contract and adding product to those contracts.
**/ 
public class CS_CreateContractCloneHelper{
    
    //Method takes Id of contract which is to be cloned and account list fatched on the basis of selected group code
    //this method returns a list of contract needs to be created
    public List<Contract> cloneContractList(String contractId,List<Account> accountList){
        // select the to be cloned contract record
//        Contract con = [Select  c.Status, c.StartDate, c.SpecialTerms,c.Business_Contract_No__c, c.Renewal_Term_months__c, c.Renewal_Notice_Date__c, c.Price_Increase__c, c.Price_Increase_Percent__c, c.Pivotal_Legacy_Contract_Type__c, c.Pivotal_Contract_Id__c, c.Payment__c, c.OwnerId, c.OwnerExpirationNotice, c.Other_Payment__c, c.Name, c.Late_Fee__c,c.Health_System__c, c.Group_Purchasing_Organization__c, c.Group_Contract_Termination_Policy__c, c.Equipment_Location__c, c.EndDate, c.Description, c.Contract_Type__c, c.Contract_Terminated_Reason__c, c.Contract_Terminated_Date__c, c.Contract_Terminated_By__c, c.ContractTerm, c.Compliance_Review__c, c.Compliance_First_Review_Date__c,  c.Admin_Fee__c,c.AccountId,c.BillingStreet, c.BillingState, c.BillingPostalCode, c.BillingCountry, c.BillingCity,c.Shipping__c, c.ShippingStreet, c.ShippingState, c.ShippingPostalCode, c.ShippingCountry, c.ShippingCity, c.Pricing_Type__c,c.experianqas__Updated_Touchpoints__c, c.experianqas__Updated_Touchpoints_Timestamp__c, c.X1st_Price_Increase_Date__c From Contract c where c.Id =: contractId];
        Contract con = [Select  c.Status, c.StartDate, c.SpecialTerms,c.Business_Contract_No__c, c.Renewal_Term_months__c, c.Renewal_Notice_Date__c, c.Price_Increase__c, c.Price_Increase_Percent__c, c.Pivotal_Legacy_Contract_Type__c, c.Pivotal_Contract_Id__c, c.Payment__c, c.OwnerId, c.OwnerExpirationNotice, c.Other_Payment__c, c.Name, c.Late_Fee__c,c.Health_System__c, c.Group_Purchasing_Organization__c, c.Group_Contract_Termination_Policy__c, c.Equipment_Location__c, c.EndDate, c.Description, c.Contract_Type__c, c.Contract_Terminated_Reason__c, c.Contract_Terminated_Date__c, c.Contract_Terminated_By__c, c.ContractTerm, c.Compliance_Review__c, c.Compliance_First_Review_Date__c,  c.Admin_Fee__c,c.AccountId,c.BillingStreet, c.BillingState, c.BillingPostalCode, c.BillingCountry, c.BillingCity,c.Shipping__c, c.ShippingStreet, c.ShippingState, c.ShippingPostalCode, c.ShippingCountry, c.ShippingCity, c.Pricing_Type__c, c.X1st_Price_Increase_Date__c From Contract c where c.Id =: contractId];
        
        List<Contract> cloneList = new List<Contract>();
        Contract newCon;
        //adding contracts to the list
        for(Account acc : accountList){
            newCon = new Contract();
            //newCon.Status=Con.Status;
            newCon.StartDate=Con.StartDate;
            newCon.SpecialTerms=Con.SpecialTerms;
            newCon.Business_Contract_No__c = Con.Business_Contract_No__c;
            newCon.Renewal_Term_months__c=Con.Renewal_Term_months__c;
            newCon.Renewal_Notice_Date__c=Con.Renewal_Notice_Date__c;
            newCon.Price_Increase__c=Con.Price_Increase__c;
            newCon.Price_Increase_Percent__c=Con.Price_Increase_Percent__c;
            newCon.Pivotal_Legacy_Contract_Type__c=Con.Pivotal_Legacy_Contract_Type__c;
            newCon.Pivotal_Contract_Id__c=Con.Pivotal_Contract_Id__c;
            newCon.Payment__c=Con.Payment__c;
            newCon.OwnerExpirationNotice=Con.OwnerExpirationNotice;
            newCon.Other_Payment__c=Con.Other_Payment__c;
            newCon.Name=Con.Name;
            newCon.Late_Fee__c=Con.Late_Fee__c;
            newCon.Health_System__c=Con.Health_System__c;
            newCon.Group_Purchasing_Organization__c=Con.Group_Purchasing_Organization__c;
            newCon.Group_Contract_Termination_Policy__c=Con.Group_Contract_Termination_Policy__c;
            newCon.Equipment_Location__c=Con.Equipment_Location__c;
            //newCon.EndDate=Con.EndDate;
            newCon.Description=Con.Description;
            newCon.Contract_Type__c=Con.Contract_Type__c; 
            newCon.Contract_Terminated_Reason__c=Con.Contract_Terminated_Reason__c; 
            newCon.Contract_Terminated_Date__c=Con.Contract_Terminated_Date__c;
            newCon.Contract_Terminated_By__c=Con.Contract_Terminated_By__c;
            newCon.ContractTerm=Con.ContractTerm; 
            newCon.Compliance_Review__c=Con.Compliance_Review__c; 
            newCon.Compliance_First_Review_Date__c=Con.Compliance_First_Review_Date__c;  
            newCon.Admin_Fee__c=Con.Admin_Fee__c;
            newCon.BillingStreet=Con.BillingStreet;
            newCon.BillingState=Con.BillingState; 
            newCon.BillingPostalCode=Con.BillingPostalCode;
            newCon.BillingCountry=Con.BillingCountry;
            newCon.BillingCity=Con.BillingCity;
            newCon.Shipping__c=Con.Shipping__c; 
            newCon.ShippingStreet=Con.ShippingStreet;
            newCon.ShippingState=Con.ShippingState;
            newCon.ShippingPostalCode=Con.ShippingPostalCode;
            newCon.ShippingCountry=Con.ShippingCountry;
            newCon.ShippingCity=Con.ShippingCity;
            newCon.Pricing_Type__c=Con.Pricing_Type__c;
            //newCon.experianqas__Updated_Touchpoints__c=Con.experianqas__Updated_Touchpoints__c;
            //newCon.experianqas__Updated_Touchpoints_Timestamp__c=Con.experianqas__Updated_Touchpoints_Timestamp__c;
            newCon.X1st_Price_Increase_Date__c=Con.X1st_Price_Increase_Date__c;
            newCon.AccountId = acc.Id;
            newCon.OwnerId = userInfo.getUserId();
            
            cloneList.add(newCon);
        }
        // return the list of contracts needs to be created
        return cloneList;
    }
    
    // this method takes id of the contract which is need to be cloned and list of cloned contracts and gives back
    // the list of products which is need to be added to the cloned contracts
    public List<Contract_Product__c> cloneContractProductList(String contractId,List<Contract> clonedContract){
        //fetching list of product related to contract which is need to be cloned
        List<Contract_Product__c> selectParentContractProductList = new List<Contract_Product__c>([Select c.Product__c, c.Product_Code__c, c.Net_Price__c, c.Name, c.Quantity__c, c.Contract__c, c.Contract_Account__c From Contract_Product__c c where c.Contract__c =: contractId]);
        List<Contract_Product__c> clonedContractProductList = new List<Contract_Product__c>();
        Contract_Product__c newContractProduct;
        //adding product to the list
        for(Contract conObj: clonedContract){
            for(Contract_Product__c cp:selectParentContractProductList){
                newContractProduct = new Contract_Product__c();
                
                newContractProduct.Contract__c = conObj.Id;
                newContractProduct.Product__c=cp.Product__c; 
                newContractProduct.Net_Price__c=cp.Net_Price__c;
                newContractProduct.Quantity__c=cp.Quantity__c; 
                                                            
                clonedContractProductList.add(newContractProduct);
            }
            
        }
        //product list needs to be attached with the cloned contracts
        return clonedContractProductList;
    }
}