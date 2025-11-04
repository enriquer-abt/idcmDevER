@isTest
public class CS_CreateContractCloneHelperTest{
    
    private static testmethod void getContactDetailsTest(){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        tcsObj.Disable_All_Triggers__c = true;
        update tcsObj;
        CS_Account_Assignment__c c3=new CS_Account_Assignment__c();
        c3.Name='ACCOUNT_ASSIGNMENT_ON_OFF';
        c3.Type__c = 'TR';
        c3.Zip_Map_Field__c = 'ID_Technical_Consultant__c';
        c3.Assign__c = true;
        c3.Team_Role_Name__c = 'ID - Technical Consultant';
        c3.Value__c='On';
        insert c3;
        CS_Account_Assignment__c c= new CS_Account_Assignment__c();
        c.Name='ACCOUNT_ASSIGNMENT_ON_OFF_TESTING';
        c.Type__c = 'TR';
        c.Zip_Map_Field__c = 'ID_SBE__c';
        c.Assign__c = true;
        c.Team_Role_Name__c = 'ID - Molecular SBE';
        c.Value__c='On';
        insert c;
        CS_Account_Assignment__c c1= new CS_Account_Assignment__c();
        c1.Name='ACCT_ASSIGNMENT_RECORD_TYPES';
        c1.Type__c = 'MAP';
        c1.Zip_Map_Field__c = 'ID_TC_Territory__c';
        c1.Value__c='012180000000cVx';
        insert c1;
        
        CS_Account_Assignment__c c2=new CS_Account_Assignment__c();
        c2.Name='ACCT_ASSIGNMENT_ACCT_TYPE_EXC';
        c2.Zip_Map_Field__c = 'ID_SSM_Territory__c';
        c2.Type__c = 'MAP';
        c2.Value__c='';
        insert c2;
        
        //inserting Territory Map USA record 
        Zip_Code_Mapping__c zip_code_mapping = new Zip_Code_Mapping__c();
        zip_code_mapping.Name='ZIP-99999';
        zip_code_mapping.Zip_Code__c='99999';
           zip_code_mapping.State__c='CO';
       zip_code_mapping.City__c='Westminster';
            zip_code_mapping.Time_Zone__c='Mountain';
        insert zip_code_mapping;
        
        Id accRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        
        Account acc= new Account();
        acc.RecordTypeId= accRecordType;
        acc.Name='Testing';
        acc.Account_Type__c='GPO';
        acc.BillingPostalCode='12345';
        acc.ShippingPostalCode='12345';
        acc.BillingCountry = 'Canada';
        insert acc;
        
        Contract contractObj = new Contract();
        contractObj.AccountId = acc.Id;
        contractObj.Status = 'Draft';
        contractObj.Auto_renewal__c = 'No';
        insert contractObj;
        
        CS_CreateContractCloneHelper contractClone = new CS_CreateContractCloneHelper();
        List<Contract> conList =  contractClone.cloneContractList(contractObj.Id, new List<Account>{acc});
        
        List<Contract_Product__c> contractProd = contractClone.cloneContractProductList(contractObj.Id,conList);
        
        PageReference pageRef = Page.CS_CloneContractProduct;
        pageRef.getParameters().put('cid', contractObj.Id);
        pageRef.getParameters().put('newid', conList[0].Id);
        Test.setCurrentPage(pageRef);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(contractObj);
        
        CS_CloneContractProduct_Controller  conProdController = new CS_CloneContractProduct_Controller(sc);
        conProdController.redirectToContract();

    }
    
}