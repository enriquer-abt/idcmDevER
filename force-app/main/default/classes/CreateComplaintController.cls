/*
* Class Name: CreateComplaintController
* Description: CreateComplaintController is used to pass URL parameters to create a new Complaint from 
			   Contact detail page.
* Created By: Mayur Jaiswal
* Created Date: Jul 18, 2019
*/
public class CreateComplaintController {
	
    @AuraEnabled
    public static String getContactInfo(String contactId){
        if(contactId != null){
            Contact tempContact = [Select Id,FirstName, LastName, Email, Phone, Account.Name 
                           from Contact where Id =: contactId limit 1];
            User tempUser = [Select Id,FirstName, LastName, CompanyName, Email, Phone
                             from User where Id =: UserInfo.getUserId() limit 1];
            ComplaintParameterWrapper comWrapper = new ComplaintParameterWrapper();
            if(tempContact.FirstName != null){
                comWrapper.conFirstName = tempContact.FirstName;
            }
            if(tempContact.LastName != null){
                comWrapper.conLastName = tempContact.LastName;
            }
            if(tempContact.Email != null){
                comWrapper.conEmail = tempContact.Email;
            }
            if(tempContact.Phone != null){
                comWrapper.conPhone = tempContact.Phone;
            }
            if(tempContact.Account.Name != null){
                comWrapper.conAccountName = tempContact.Account.Name;
            }
            if(tempUser.FirstName != null){
                comWrapper.userFirstName = tempUser.FirstName;
            }
            if(tempUser.LastName != null){
                comWrapper.userLastName = tempUser.LastName;
            }
            if(tempUser.Email != null){
                comWrapper.userEmail = tempUser.Email;
            }
            if(tempUser.Phone != null){
                comWrapper.userPhone = tempUser.Phone;
            }
            if(tempUser.CompanyName != null){
                comWrapper.userCompanyName = tempUser.CompanyName;
            }
            comWrapper.url = Label.Complaint_Link;
            return System.JSON.serialize(comWrapper);
        }
        else{
            return Label.Error;
        }
    }
}