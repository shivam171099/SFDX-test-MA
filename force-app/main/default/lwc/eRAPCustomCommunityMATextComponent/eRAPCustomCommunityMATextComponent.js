import { LightningElement,wire,track} from 'lwc';
import logo from '@salesforce/resourceUrl/BannerHome';
import USER_OBJECT from '@salesforce/schema/User';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import OfficialWebsiteMainText from '@salesforce/label/c.OfficialWebsiteMainText';
import OfficialWebsiteMainTextToggle from '@salesforce/label/c.OfficialWebsiteMainTextToggle';
import OfficialWebsiteMainSubHeading1 from '@salesforce/label/c.OfficialWebsiteMainSubHeading1';
import OfficialWebsiteMainSubHeading2 from '@salesforce/label/c.OfficialWebsiteMainSubHeading2';
import OfficialWebsiteMainSubParagraph1 from '@salesforce/label/c.OfficialWebsiteMainSubParagraph1';
import OfficialWebsiteMainSubParagraph2 from '@salesforce/label/c.OfficialWebsiteMainSubParagraph2';

export default class ERAPCustomCommunityMATextComponent extends LightningElement {
    BannerHomeImage=logo;
    @track name;
    @track showHeaderContent = false;
    @track OfficialWebsiteMainText = OfficialWebsiteMainText;
    @track OfficialWebsiteMainTextToggle = OfficialWebsiteMainTextToggle;
    @track OfficialWebsiteMainSubHeading1 = OfficialWebsiteMainSubHeading1;
    @track OfficialWebsiteMainSubHeading2 = OfficialWebsiteMainSubHeading2;
    @track OfficialWebsiteMainSubParagraph1 = OfficialWebsiteMainSubParagraph1;
    @track OfficialWebsiteMainSubParagraph2 = OfficialWebsiteMainSubParagraph2;
    @wire(getObjectInfo, { objectApiName: USER_OBJECT })
    userInfo;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [NAME_FIELD]
    }) wireuser({
        error,
        data
    }) {
        if (error) {
           this.error = error ; 
        } else if (data) {
            this.name = data.fields.Name.value;
        }
    }

    toggleHeaderContent() {
        this.showHeaderContent = !this.showHeaderContent;
    }


}