/**
 * An apex page controller that takes the user to the right start page based on credentials or lack thereof
 */
public with sharing class CommunitiesLandingController {
    
    // Code we will invoke on page load.
    public PageReference forwardToStartPage() {
        return Network.communitiesLanding();
    }
    /*Constructor for CommunitiesLandingController  -Added as part of review now fix:Sunitha*/
    public CommunitiesLandingController() {}
}