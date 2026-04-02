/**
 * An apex page controller that exposes the site forgot password functionality
 */
public with sharing class ForgotPasswordController {
    public String username {get; set;}   
    /*Constructor for ForgotPasswordController - Added as part of review now fix:Sunitha*/   
    public ForgotPasswordController() {}
    
	/*Returns a PageReference to navigate the user after forgotPassword- Added as part of review now fix:Sunitha*/
  	public PageReference forgotPassword() {
  		boolean success = Site.forgotPassword(username);
  		PageReference pr = Page.ForgotPasswordConfirm;
  		pr.setRedirect(true);
  		
  		if (success) {  			
  			return pr;
  		}
  		return null;
  	}
}