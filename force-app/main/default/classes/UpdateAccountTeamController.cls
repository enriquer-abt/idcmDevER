/*
* Class Name: UpdateAccountTeamController
* Description: UpdateAccountTeamController is used to update Account Team for given Account in Lightning org.
* Created By: Mayur Jaiswal
* Created Date: May 8, 2019
*/
public class UpdateAccountTeamController {
    
    /*******************************************************************************************************
    * @description : method to query account
    * @param       : accountId as string
    * @return      : string
    * 
    */
    @AuraEnabled
    public static String getAccountName(String accountId) {
        Account acc = [Select Name, Reassign_Account_Team__c FROM Account WHERE Id =: accountId];
        return System.JSON.serialize(acc);
    }
    
    /*******************************************************************************************************
    * @description : Method to update account team
    * @param       : account record as string
    * @return      : string
    * 
    */
    @AuraEnabled
    public static String updateAccountTeam(String acc){
        Account account = (Account)System.JSON.deserialize(acc, Account.class);
        try{
            account.Reassign_Account_Team__c = true;
            update account;
            return 'Success';
        } catch(Exception e){
            return 'Account team can not be updated, please contact your System Administrator!';
        }
        
    }
}