public without sharing class DynamicSchdulesBypassCustom {
    
    public static Boolean bypassLogic = false;
    public static Boolean  staticrecid=false; 

    
    @InvocableMethod(label='Check Bypass Logic' description='Returns 1 if bypass logic is enabled, otherwise 0.')
    public static List<Results> shouldBypassDynamicShedule() {
        // Create a list with a single value to return to the Flow
        List<Results> resList = new List<Results>();
        Results res = new Results();
        res.bypassLogicRes=bypassLogic;
        res.staticrecid=staticrecid;
        resList.add(res);
        System.debug('bypassLogic: ' + resList);
        return resList;
    }

    public class Results {
        @InvocableVariable
            public Boolean bypassLogicRes;
            @InvocableVariable
            public Boolean staticrecid;
            
      }
}