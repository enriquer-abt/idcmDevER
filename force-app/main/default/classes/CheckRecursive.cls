/*
* Class Name        : CheckRecursive 
* Description       : Class to stop recursive trigger
* Created By        : Narendra Singh 
* Created Date      : June 25, 2019
* History Version   : Created
*/
public class CheckRecursive {
    
    public static boolean opportunityUpdate = True;
    
    public static boolean HandlerMethod(){
        
        if(opportunityUpdate){
            opportunityUpdate = False;
            return true;
        }else{
            return opportunityUpdate ;
            
        }
        
    }
}