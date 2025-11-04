/*
* Class Name: SC_Utility
* Description: SC_Utility is a utility class to reuse code snippets in multiple classes
* Created By: Mayur Jaiswal (Initial Version)
            : Akash Tripathi (added new methods)
*/

public class SC_Utility {
    
    //This method returns Error Messages
    public static void createErrorMessage(ApexPages.Severity sv, String message){
        ApexPages.Message errorMsg = New ApexPages.Message(sv, string.escapeSingleQuotes(message.escapeJava()));
        ApexPages.addMessage(errorMsg);
    }
    
    //This method returns current user profile name
    public static String currentUserProfile(){
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        return profileName;
    }
    
     /*-----
    Author: Harish
    Description: Utility method to get all the fields of an object excluding formula fields.
    Inputs: String ;
    Test Class: AssetTriggerHandler_Test, AssetLocationTriggerHandler_Test
    -----*/
    public static List<String> getSObjectFields(String objectName) {
        List<String> fieldAPINames = new List<String>();
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Schema.SObjectType assetSchema = schemaMap.get(objectName);
        Map<String, Schema.SObjectField> fieldMap = assetSchema.getDescribe().fields.getMap();
        for (String fieldName: fieldMap.keySet()) {
            String checkForFormulaField = fieldMap.get(fieldName).getDescribe().getCalculatedFormula();
            if(checkForFormulaField == null) {
                fieldAPINames.add(fieldName);
            }
        }
        return fieldAPINames;
    }
    
}