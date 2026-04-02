/**
 * An apex class that updates portal user details.
   Guest users are never able to access this page.
 */
public with sharing class MyProfilePageController {

    private User user;
    private boolean isEdit = false;

    //returns user
    public User getUser() {
        return user;
    }

    /*
     * get running user info
     * If user is guest user then throws exception
	*/
    public MyProfilePageController() {
        user = [SELECT id, email, username, usertype, communitynickname, timezonesidkey, languagelocalekey, firstname, lastname, phone, title,
                street, city, country, postalcode, state, localesidkey, mobilephone, extension, fax, contact.email
                FROM User
                WHERE id = :UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        // guest users should never be able to access this page
        if (user.usertype == 'GUEST') {
            throw new NoAccessException();
        }
    }

    // retuns isEdit true or flase
    public Boolean getIsEdit() {
        return isEdit;
    }

    //assign isEdit to true
    public void edit() {
        isEdit=true;
    }

	//Save the user record and makes isEdit to false
    public void save() {
        try {
            if(Schema.sObjectType.user.isUpdateable()){
                update user;
            	isEdit=false;
            }
        } catch(DmlException e) {
            ApexPages.addMessages(e);
        }
    }

    //Navigates changepassword VF Page
    public PageReference changePassword() {
        return Page.ChangePassword;
    }

    //Invokes when clicked in Cancel and makes isEdit to false
    public void cancel() {
        isEdit=false;
        user = [SELECT id, email, username, communitynickname, timezonesidkey, languagelocalekey, firstname, lastname, phone, title,
                street, city, country, postalcode, state, localesidkey, mobilephone, extension, fax, contact.email
                FROM User
                WHERE id = :UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
    }    
}