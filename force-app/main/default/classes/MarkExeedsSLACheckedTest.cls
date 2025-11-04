/*
* Class Name: MarkExeedsSLACheckedTest
* Description: MarkExeedsSLACheckedTest  is a tester class for the MarkExeedsSLAChecked class 
* Created By: Deloitte
 *Modified By : Geetha Katta
* Modified Date : 1/12/2021
* User Story Number/s : 
* Modification: setup testdata on testsetup methods as running user to avoid mixeddml operation with introduction of chattergroup automation processbuilder on user.
*/
@isTest 
public class MarkExeedsSLACheckedTest 
{
    static testMethod void testMethod1() 
    {
        User us = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
       system.runAs(us){
        User u = SC_DataFactory.createTestUser();
        insert u;
        
        User u1 = SC_DataFactory.createTestUser();
        u1.Email = 's@abbott.com';
        insert u1;
        
        Case caseObj= new Case();
        caseObj.Exceeds_SLA__c = false;
        caseObj.Status = 'Intake';
        caseObj.OwnerId = u.Id;
        insert caseObj;

        caseObj.OwnerId = u1.Id;
        update caseObj;
           
       }
        
        Test.startTest();

            MarkExeedsSLACheckedafter24hoursBatch obj = new MarkExeedsSLACheckedafter24hoursBatch();
            DataBase.executeBatch(obj); 
            
        Test.stopTest();
    }
    
    static testMethod void testMethod2() 
    {
        //user u = new user();
        //insert u;
        
        Case caseObj= new Case();
        caseObj.Exceeds_SLA__c = false;
        caseObj.Status = 'Intake';
        //caseObj.OwnerId = u.Id;
        insert caseObj;     
        
        caseObj.status = 'Closed';
        caseObj.Exceeds_SLA__c = true;
        update caseObj;
        
        Test.startTest();
            CaseHistory[] caseHist = MarkExeedsSLACheckedTest.retrieveCaseHistory(caseObj.Id);
            MarkExeedsSLACheckedafter24hoursBatch obj = new MarkExeedsSLACheckedafter24hoursBatch();
            DataBase.executeBatch(obj); 
            
        Test.stopTest();
    }
    
    public static CaseHistory[] retrieveCaseHistory(Id caseId){
     List<CaseHistory> caseHistoryObj;
     if(Test.isRunningTest()){  //if TEST, create dummy AccountHistory
         caseHistoryObj = new List<CaseHistory>{}; //OldValue, NewValue not writeable
         caseHistoryObj.add(new CaseHistory(CaseId=caseId, Field='Type'));
     }
     else 
         caseHistoryObj=  [Select caseId, Field, OldValue, NewValue from CaseHistory where CaseId = :caseId];


     return caseHistoryObj;
    }
}