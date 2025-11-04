@isTest
public class ContractAutoRenewalBatchTest {
    @testSetup static void setup(){
        TriggerCustomSetting__c tcsObj = TestDataFactory.createTriggerCustomSetting();
        tcsObj.Disable_All_Triggers__c = true;
        update tcsObj;
       //Custom settings records needed to create an Account. 
       insert new CS_Account_Assignment__c(Name = 'ACCOUNT_ASSIGNMENT_ON_OFF', Value__c = 'Off');
       insert new CS_Account_Assignment__c(Name = 'ACCOUNT_ASSIGNMENT_ON_OFF_TESTING', Value__c = 'Off');
           insert new CS_Account_Assignment__c(Name = 'ACCT_ASSIGNMENT_RECORD_TYPES', Value__c = '012180000000cVx');
       insert new CS_Account_Assignment__c(Name = 'ACCT_ASSIGNMENT_ACCT_TYPE_EXC', Value__c = '');

       Account acc = new Account(Name= 'Test Account', BillingPostalCode = '12345', Lock_Account_Team__c = true,BillingCountry = 'Canada');
       insert acc;
        
       Contract cont = new Contract();
       cont.AccountId = acc.Id;
       cont.StartDate = System.today().addYears(-1).addDays(1);
       cont.EndDate = Date.today().addDays(30);
       cont.ContractTerm = 12;
       cont.Auto_renewal__c = 'Yes';
       cont.Non_Renewal_Notice_Period__c = '30 Days';
       
       cont.Renewal_Term__c = '4';
       cont.Auto_Non_Renewal_Notice_Received__c = false;
       insert cont;
       cont.Number_Of_Time_Renewed__c = 0;
       update cont;
       System.debug('Contract: '+cont);
       
       Contract contRec = [Select id, enddate from Contract where id =: cont.id];
       
       Indirect_Contract__c contMem = new Indirect_Contract__c();
       contMem.Account__c = acc.Id;
       contMem.Contract__c = cont.id;
       contMem.End_Date__c = contRec.enddate;
       
       insert contMem;
       
             
       Contract_Product__c contProd = new Contract_Product__c();
       contProd.Contract__c = cont.id;
       contProd.End_Date__c = contRec.enddate;
       
       insert contProd;
       
       Product2 p = new Product2(Name = 'test product', isActive = true);
       insert p;
       SBQQ__Subscription__c s = new SBQQ__Subscription__c(SBQQ__Product__c = p.Id, SBQQ__Contract__c = cont.Id, SBQQ__Quantity__c = 1, SBQQ__SubscriptionEndDate__c = Date.today().addDays(30), SBQQ__Account__c = acc.Id);
       insert s;   
    }
    
    @isTest static void testMethodContractRenewal(){

        String CRON_EXP = '0 0 23 * * ?';
        ContractAutoRenewalSchedular cars = new ContractAutoRenewalSchedular();
        test.startTest();
        String jobId = System.schedule('ScheduledApexTest',CRON_EXP, cars);
        test.stopTest();
        
    }
}