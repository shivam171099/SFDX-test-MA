/**
 * An apex page controller that exposes the site login functionality
 */
global with sharing class SiteLoginController {
    global String username {get; set;}
    global String password {get; set;}

     /* Logs the user in and redirects based on url - Added as part of review now fix:Sunitha*/
    global PageReference login() {
        String startUrl = System.currentPageReference().getParameters().get('startURL');
        return Site.login(username, password, startUrl);
    }
    /*Constructor for SiteLoginController - Added as part of review now fix:Sunitha*/
   	global SiteLoginController () {}
}