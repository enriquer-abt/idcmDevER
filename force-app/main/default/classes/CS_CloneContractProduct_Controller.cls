/** 
    Author: Brijesh
    Created date: 27 May 2011
    Description:This is the controller class for page CS_CloneContractProduct_Controller and needed to clone contract and adding its associated product to those contracts
**/ 
public with sharing class CS_CloneContractProduct_Controller {
    public Contract contrObj;  
    public List<Contract> contrList = new List<Contract>();
    private String cid;
    private String newid;
    public CS_CloneContractProduct_Controller(ApexPages.StandardController controller) {
         contrObj = (Contract)controller.getRecord();
         // getting the id of contract which is going to be cloned
         cid = System.currentPageReference().getParameters().get('cid');
         // getting the id of contract after clone
         newid = System.currentPageReference().getParameters().get('newid');
     }
   public pageReference redirectToContract(){
         // list of contract after clone
         List<Contract> clonedContract = new List<Contract>([Select Id,Name from Contract where Id =: newid]);
         //creating CS_CreateContractCloneHelper class object
         CS_CreateContractCloneHelper cloneHelper = new CS_CreateContractCloneHelper();
         List<Contract_Product__c> saveProductList = new List<Contract_Product__c>();
         // call the cloneContractProductList function of CS_CreateContractCloneHelper class  which returns the list of products which is need to be added to the cloned contracts
         // passing the Id of contract which is going to be cloned and set of Id of contracts after clone
         for(Contract_Product__c cp:cloneHelper.cloneContractProductList(cid, clonedContract)){
            //adding product to the list
            saveProductList.add(cp);
         }
         if(saveProductList.size()>0){
           // insert all the products
            insert saveProductList;
         }
         // return to the detail page of cloned contract 
         return new pageReference('/'+newid);
   }
}