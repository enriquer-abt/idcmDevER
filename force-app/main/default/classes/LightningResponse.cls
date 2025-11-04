/**
* Name : LightningResponse 
* Description: This class will be used to store the response to be passed to the lightning components
* 
* @AUTHOR      :  Amarender Pasham
* @DATE          :      18th July 2019 
*/
public class LightningResponse {
    
    @AuraEnabled public Boolean bIsSuccess{get; set;}
    @AuraEnabled public Map<String, Object> mapResponse{get; set;}
    
    /**
     * @author: Amarender Pasham   
     * @desc No Argument constructor. Initilizes the reponse map
     * */
    public LightningResponse() {
        mapResponse = new Map<String, Object>();
    }
    
    /**
     * @author: Amarender Pasham
     * @method: put
     * @desc Updates the mpa with key, value pair     
     * @param sKey, objValue
     * @return void
     * */    
    public void put(String sKey, Object objValue) {
        mapResponse.put(sKey, objValue);
    }
     
}