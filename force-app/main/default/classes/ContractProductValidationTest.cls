/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 05-15-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class ContractProductValidationTest {
    @testSetup
    public static void setUpMethod(){
        UserRole eurSalesSupportRole = [SELECT Id, Name, DeveloperName FROM UserRole  WHERE DeveloperName = 'EUR_CM_Supervisor_Sales_Support_Central_Europe' LIMIT 1];
        String eurSalesSupportRoleId = eurSalesSupportRole.Id;
  
        User user1 = SC_DataFactory.createTestUser();
        insert user1;
        user1.UserRoleId= eurSalesSupportRoleId ;
        update user1;
        User eurSalesSupportUser = [SELECT Id, Name, isActive, UserRole.Id FROM User WHERE isActive = True And UserRole.Id = :eurSalesSupportRoleId  LIMIT 1];
         
        String regularEURRoleId = [SELECT Id, Name, DeveloperName FROM UserRole  WHERE DeveloperName = 'EUR_ID_Account_Exec_UK_ROI'].Id;
        User user2 = SC_DataFactory.createTestUser();
        insert user2;
        user2.UserRoleId= regularEURRoleId ;
        update user2;
        User regularEURUser = [SELECT Id, UserRole.Id FROM User WHERE UserRole.Id = :regularEURRoleId and id= :user2.id LIMIT 1];
        
        System.runAs(eurSalesSupportUser){
            Account acc= new Account();
            acc.Name='Testing';
            acc.Account_Type__c='GPO';
            acc.BillingPostalCode='12345';
            acc.ShippingPostalCode='12345';
            acc.BillingCountry = 'Zimbabwe';
            acc.Geography__c = 'RME';
            acc.Reassign_Account_Team__c = true;
            acc.Sales_Organization__c = 'North Africa';
            insert acc;
            
            Contract draftContract = new Contract(AccountId = acc.Id, Status = 'Draft', Auto_renewal__c = 'No'); 
            insert draftContract;
            
            Contract activatedContract = new Contract(AccountId = acc.Id, Status = 'Draft', Auto_renewal__c = 'No'); 
            insert activatedContract;
            activatedContract.Status = 'Activated';
            update activatedContract;
            
            Product2 product = new Product2(Name = 'ID Now COVID KIT', isActive = true);
            Contract_Product__c contractProductActivated = new Contract_Product__c(Contract__c = activatedContract.Id, Product__c = product.Id, Net_Price__c = 40);
            insert contractProductActivated;
            
            Contract_Product__c contractProductDraft = new Contract_Product__c(Contract__c = draftContract.Id, Product__c = product.Id, Net_Price__c = 40);
            insert contractProductDraft;
        }
        
        System.runAs(regularEURUser){
            Account accEUR= new Account();
            accEUR.Name='EUR Testing';
            accEUR.Account_Type__c='GPO';
            accEUR.BillingPostalCode='32312';
            accEUR.ShippingPostalCode='32312';
            accEUR.BillingCountry = 'Kenya';
            accEUR.Geography__c = 'RME';
            accEUR.Reassign_Account_Team__c = true;
            accEUR.Sales_Organization__c = 'North Africa';
            insert accEUR;
            
            Contract draftEURContract = new Contract(AccountId = accEUR.Id, Status = 'Draft', Auto_renewal__c = 'No', OwnerId = regularEURUser.Id); 
            insert draftEURContract;
            
            Contract activatedEURContract = new Contract(AccountId = accEUR.Id, Status = 'Draft', Auto_renewal__c = 'No'); 
            insert activatedEURContract;
            activatedEURContract.Status = 'Activated';
            update activatedEURContract;
            
            Product2 productEUR = new Product2(Name = 'ID Now COVID KIT', isActive = true);
            Contract_Product__c contractProductActivatedEUR = new Contract_Product__c(Contract__c = activatedEURContract.Id, Product__c = productEUR.Id, Net_Price__c = 40);
            insert contractProductActivatedEUR;
            
            Contract_Product__c contractProductDraftEUR = new Contract_Product__c(Contract__c = draftEURContract.Id, Product__c = productEUR.Id, Net_Price__c = 40);
            insert contractProductDraftEUR;
        }
        
        
    }
     
    static testMethod void validateBlockDelete(){
    
        Test.startTest();
    
        String eurSalesSupportRoleId = [SELECT Id, Name, DeveloperName FROM UserRole  WHERE DeveloperName = 'EUR_CM_Supervisor_Sales_Support_Central_Europe'].Id;
        User eurSalesSupportUser = [SELECT Id, Name, isActive, UserRole.Id FROM User WHERE isActive = True And UserRole.Id = :eurSalesSupportRoleId LIMIT 1];
        String exceptionType = '';
        String exceptionMessage = '';
        system.runAs(eurSalesSupportUser){
        
            System.debug('eurSalesSupportUser is: ' + eurSalesSupportUser.Name);
            Contract_Product__c retrievedCP = [SELECT Id, Contract__r.Status FROM Contract_Product__c WHERE Contract__r.Status = 'Activated' LIMIT 1];
            System.debug('retrievedCP: ' + retrievedCP);
            try{
                delete retrievedCP;
            }
            catch(Exception e){
                exceptionType = e.getTypeName();
                exceptionMessage = e.getMessage();
                System.debug('exceptionMessage: ' + exceptionMessage); 
                //System.assertEquals(exceptionMessage.contains('Your profile is an EUR Sales Support profile. When the contract is in Activated Status, editing Contract Products is not allowed.'), true);      
            }
        }
       
       Test.stopTest();
    }
    
    static testMethod void validateEdit(){
        Test.startTest();
        Map<Id,Contract> contractMap = new Map<Id,Contract>();
        Map<Id,Id> cpMap = new Map<Id,Id>();
        
        UserRole eurSalesSupportRole = [SELECT Id, Name, DeveloperName FROM UserRole  WHERE DeveloperName = 'EUR_CM_Supervisor_Sales_Support_Central_Europe' LIMIT 1];
        String eurSalesSupportRoleId = eurSalesSupportRole.Id;
        User eurSalesSupportUser = [SELECT Id, Name, isActive, UserRole.Id FROM User WHERE isActive = True And UserRole.Id = :eurSalesSupportRoleId  LIMIT 1];
        
        String regularEURRoleId = [SELECT Id, Name, DeveloperName FROM UserRole  WHERE DeveloperName = 'EUR_ID_Account_Exec_UK_ROI' ].Id;
        User regularEURUser = [SELECT Id, UserRole.Id FROM User WHERE UserRole.Id = :regularEURRoleId  AND email='testuser000@abbott.com' LIMIT 1];
        
        System.runAs(eurSalesSupportUser){
            System.debug('running validateEdit');
            Account accEUR= new Account();
            accEUR.Name='EUR Test Two';
            accEUR.Account_Type__c='GPO';
            accEUR.BillingPostalCode='111235';
            accEUR.ShippingPostalCode='32312';
            accEUR.BillingCountry = 'Kenya';
            accEUR.Geography__c = 'RME';
            accEUR.Reassign_Account_Team__c = true;
            accEUR.Sales_Organization__c = 'North Africa';
            insert accEUR;
            
            Contract activeEURContract = new Contract(AccountId = accEUR.Id, Status = 'Draft', Auto_renewal__c = 'No'); 
            insert activeEURContract;
            activeEURContract.Status = 'Activated';
            update activeEURContract;
            contractMap.put(activeEURContract.Id, activeEURContract);
            
            Product2 productEUR = new Product2(Name = 'ID Now COVID KIT', isActive = true);
            Contract_Product__c contractProductActiveEUR = new Contract_Product__c(Contract__c = activeEURContract.Id, Product__c = productEUR.Id, Net_Price__c = 40);
            insert contractProductActiveEUR;
            
            Contract_Product__c retrievedCP = [SELECT Id, Contract__r.Status FROM Contract_Product__c WHERE Contract__r.Status = 'Draft' AND Contract__r.OwnerId =: regularEURUser.Id LIMIT 1];
            retrievedCP.Line_Item_Type__c = 'Reagent';
            update retrievedCP;
        } 
        
        Test.stopTest();
    }   
}