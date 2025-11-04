/*
* Class Name: StaticResourceParser_Test
* Description: StaticResourceParser_Test class is a Test class for StaticResourceParser
* Created By: Jed Samaniego
* Created Date: 4/09/2021
*/
@isTest
public class StaticResourceParser_Test{
     @testSetup
     public static void setUpMethod(){

        List<Sandbox_Data_Seed__c> csDataSeed = new List<Sandbox_Data_Seed__c>();
        
        Sandbox_Data_Seed__c ds1 =new Sandbox_Data_Seed__c();
        ds1.Name='Zip_Code_Mapping__c';
        ds1.Order__c = 1;
        ds1.File_Name__c = 'ZipCodeMapping_Object';
        ds1.Object__c = 'Zip_Code_Mapping__c';
        ds1.Synchronous__c = True;
        csDataSeed.add(ds1);
        
        Sandbox_Data_Seed__c ds2 =new Sandbox_Data_Seed__c();
        ds2.Name='Territory_Map__c';
        ds2.Order__c = 2;
        ds2.File_Name__c = 'TerritoryMap_Object';
        ds2.Object__c = 'Territory_Map__c';
        ds2.Synchronous__c = True;
        csDataSeed.add(ds2);
        
        Sandbox_Data_Seed__c ds3 =new Sandbox_Data_Seed__c();
        ds3.Name='Team_Member__c';
        ds3.Order__c = 3;
        ds3.File_Name__c = 'TeamMember_Object';
        ds3.Object__c = 'Team_Member__c';
        ds3.Synchronous__c = True;
        csDataSeed.add(ds3);
        
        Sandbox_Data_Seed__c ds4 =new Sandbox_Data_Seed__c();
        ds4.Name='Account';
        ds4.Order__c = 4;
        ds4.File_Name__c = 'Account_Object';
        ds4.Object__c = 'Account';
        ds4.Synchronous__c = True;
        csDataSeed.add(ds4);
        
        Sandbox_Data_Seed__c ds5 =new Sandbox_Data_Seed__c();
        ds5.Name='Contact';
        ds5.Order__c = 5;
        ds5.File_Name__c = 'Contact_Object';
        ds5.Object__c = 'Contact';
        ds5.Synchronous__c = True;
        csDataSeed.add(ds5);
        
        Sandbox_Data_Seed__c ds6 =new Sandbox_Data_Seed__c();
        ds6.Name='Opportunity';
        ds6.Order__c = 6;
        ds6.File_Name__c = 'Opportunity_Object';
        ds6.Object__c = 'Opportunity';
        ds6.Synchronous__c = True;
        csDataSeed.add(ds6);
        
        Sandbox_Data_Seed__c ds7 =new Sandbox_Data_Seed__c();
        ds7.Name='OpportunityLineItem';
        ds7.Order__c = 7;
        ds7.File_Name__c = 'OpportunityLineItem_Object';
        ds7.Object__c = 'OpportunityLineItem';
        ds7.Synchronous__c = True;
        csDataSeed.add(ds7);
        
        Sandbox_Data_Seed__c ds8 =new Sandbox_Data_Seed__c();
        ds8.Name='Quote_to_Contract__c';
        ds8.Order__c = 8;
        ds8.File_Name__c = 'QuoteToContract_Object';
        ds8.Object__c = 'Quote_to_Contract__c';
        ds8.Synchronous__c = False;
        csDataSeed.add(ds8);
        
        Sandbox_Data_Seed__c ds9 =new Sandbox_Data_Seed__c();
        ds9.Name='Quote_to_Contract_Product__c';
        ds9.Order__c = 9;
        ds9.File_Name__c = 'QuoteToContractProduct_Object';
        ds9.Object__c = 'Quote_to_Contract_Product__c';
        ds9.Synchronous__c = False;
        csDataSeed.add(ds9);
        
        Sandbox_Data_Seed__c ds10 =new Sandbox_Data_Seed__c();
        ds10.Name='SC_Scorecard_Master__c';
        ds10.Order__c = 10;
        ds10.File_Name__c = 'SCScorecardMaster_Object';
        ds10.Object__c = 'SC_Scorecard_Master__c';
        ds10.Synchronous__c = True;
        csDataSeed.add(ds10);
        
        Insert csDataSeed;
        
    }
  
    @isTest static void loadDataTest(){
        test.startTest();
            StaticResourceParser.loadDataFromCSVs();        
        test.stopTest();
    
    }
    
    
}