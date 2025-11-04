public class ComplaintParameterWrapper {
	
    public String conFirstName{get;set;}
    public String conLastName{get;set;}
    public String conEmail{get;set;}
    public String conPhone{get;set;}
    public String conAccountName{get;set;}
    public String userFirstName{get;set;}
    public String userLastName{get;set;}
    public String userCompanyName{get;set;}
    public String userPhone{get;set;}
    public String userEmail{get;set;}
    public String userCountry{get;set;}
    public String url{get;set;}
   
    public List<String> countryLst{get;set;}
    public Map<String, String> cMap{get;set;}
    public ComplaintParameterWrapper(){
        this.conFirstName = '';
        this.conLastName = '';
        this.conEmail = '';
        this.conPhone = '';
        this.conAccountName = '';
        this.userFirstName = '';
        this.userLastName = '';
        this.userCompanyName = '';
        this.userPhone = '';
        this.userEmail = '';
        this.countryLst = new List<String>();
        this.cMap = new Map<String, String>();
    }
}