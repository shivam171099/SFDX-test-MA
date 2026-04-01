import { LightningElement,wire,track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import UserType from '@salesforce/schema/User.User_Type__c';
import TenantTrackStatusBannerText from '@salesforce/label/c.TenantTrackStatusBannerText';
import LandlordTrackStatusBannerText from '@salesforce/label/c.LandlordTrackStatusBannerText';
import LandlordTrackStatusBannerLinkText from '@salesforce/label/c.LandlordTrackStatusBannerLinkText';

export default class ERAPApplicationTextBannerForTenant extends LightningElement {
   

  

     userRole;
    // userId=USER_ID;
    @track tenant =false;
    @track landlord=false;
    @track TenantTrackStatusBannerText = TenantTrackStatusBannerText;
    @track LandlordTrackStatusBannerText = LandlordTrackStatusBannerText;
    @track LandlordTrackStatusBannerLinkText = LandlordTrackStatusBannerLinkText;


     userId = USER_ID;
    

    @wire(getRecord, {
        recordId: "$userId",
        fields: [UserType]
    }) userDataRecord({
        error,
        data
    }) {
        if (error) {
           this.error = error ; 
        } else if (data) {
           
           
            this.userRole = data.fields.User_Type__c.value;
            // Sunitha : modified as part of Review now rule name : "===" should be used instead of "==" 
            if( this.userRole==='Tenant' || this.userRole==='Tenant Advocate' || this.userRole==='EA Shelter Provider/EA Diversion Worker' ){
                this.tenant=true;
            }
            // Sunitha : modified as part of Review now rule name : "===" should be used instead of "==" 
            if(this.userRole==="Property Manager" || this.userRole==="Landlord/Owner"){
               
             this.landlord=true;
            }
        }
    }

}