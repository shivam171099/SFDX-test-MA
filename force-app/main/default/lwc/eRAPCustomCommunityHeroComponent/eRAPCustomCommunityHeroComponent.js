import { LightningElement,wire,track} from 'lwc';
import logo from '@salesforce/resourceUrl/BannerHome';
import newLogo from '@salesforce/resourceUrl/EOHLCLogo';
import USER_OBJECT from '@salesforce/schema/User';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
import USER_TYPE from '@salesforce/schema/User.User_Type__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import LandingPageBannerText from '@salesforce/label/c.LandingPageBannerText';
import LandingPageAssesorBannerText from '@salesforce/label/c.LandingPageAssesorBannerText';
import LandingPageGreetingText from '@salesforce/label/c.LandingPageGreetingText';
import LandingPageBannerNewHeading from '@salesforce/label/c.LandingPageBannerNewHeading';
import LandingPageBannerNewText1 from '@salesforce/label/c.LandingPageBannerNewText1';
import LandingPageBannerNewText2 from '@salesforce/label/c.LandingPageBannerNewText2';
export default class ERAPCustomCommunityHeroComponent extends LightningElement {
    BannerHomeImage=logo;
    landingPageLogo = newLogo;
    @track name;
    @track type;
    @track LandingPageBannerText = LandingPageBannerText;
    @track LandingPageAssesorBannerText = LandingPageAssesorBannerText;
    @track LandingPageGreetingText = LandingPageGreetingText;
    @track LandingPageBannerNewHeading = LandingPageBannerNewHeading;
    @track LandingPageBannerNewText1 = LandingPageBannerNewText1;
    @track LandingPageBannerNewText2 = LandingPageBannerNewText2;
    @track showHeaderContent = false;
    @wire(getObjectInfo, { objectApiName: USER_OBJECT })
    userInfo;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [NAME_FIELD, USER_TYPE]
    }) wireuser({
        error,
        data
    }) {
        if (error) {
           this.error = error ; 
        } else if (data) {
            this.name = data.fields.Name.value;
            this.type = data.fields.User_Type__c.value;
        }
    }

    toggleHeaderContent() {
        this.showHeaderContent = !this.showHeaderContent;
    }

    get getBannerText() {
        return this.type === 'Assessor' ? this.LandingPageAssesorBannerText : this.LandingPageBannerText
    }
}