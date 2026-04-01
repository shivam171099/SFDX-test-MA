import { LightningElement,api,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createFollowUpVisit from '@salesforce/apex/FollowUpVisitController.createFollowUpwithParentAnswers';
import checkFailedInspections from '@salesforce/apex/FollowUpVisitController.checkFailedInspections';
import validateFollowUpYes from '@salesforce/apex/FollowUpVisitController.validateFollowUpYes';
export default class InspectionFollowUpForm extends LightningElement {
    @api recordId; // Parent Visit Id
    @track followUpNeeded = '';
    @track followUpDate; // DateTime type
   // @track hourViolation =false


    get followUpOptions() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' }
        ];
    }

    get isDateDisabled(){
        return this.followUpNeeded!=='Yes';
    }

    get todayDateTime(){
        const now = new Date();
        const year = now.getFullYear();
        const month = String(now.getMonth() + 1).padStart(2, '0');
        const day = String(now.getDate()).padStart(2, '0');
        const hours = String(now.getHours()).padStart(2, '0');
        const minutes = String(now.getMinutes()).padStart(2, '0');
        return `${year}-${month}-${day}T${hours}:${minutes}`;
    }

    handlePicklistChange(event) {
        this.followUpNeeded = event.detail.value;
        if(this.followUpNeeded==='No'){
            this.followUpDate=null;
        }
    }

    handleDateChange(event) {
        this.followUpDate = event.target.value;
    }

    /* handleViolationChange(event) {
        this.hourViolation = event.target.checked; 
    }*/

    handleCancel() {
        this.followUpNeeded = '';
        this.followUpDate = null;
        //this.hourViolation=null;
    }

    handleSave() {
        if (!this.followUpNeeded) {
            this.showToast('Error', 'Please fill follow up fields.', 'error');
            return;
        }
        if (this.followUpNeeded==='Yes' && !this.followUpDate) {
            this.showToast('Error', 'Please select a follow-up date', 'error');
            return;
        }
        
        // Check if "No" is selected and validate failed inspections
        if (this.followUpNeeded === 'No') {
            checkFailedInspections({ parentVisitId: this.recordId })
                .then(hasFailedInspections => {
                    if (hasFailedInspections) {
                        this.showToast('Error', 'A follow-up is required because at least one inspection item did not pass.', 'error');
                        return;
                    } else {
                        // No failed inspections, proceed with save
                        this.proceedWithSave();
                    }
                })
                .catch(error => {
                    console.error('Error checking failed inspections:', error);
                    this.showToast('Error', 'Unable to validate inspection results. Please try again.', 'error');
                });
        } else {
            // "Yes" is selected - validate before saving
            validateFollowUpYes({ parentVisitId: this.recordId })
                .then(errorMessage => {
                    if (errorMessage) {
                        this.showToast('Error', errorMessage, 'error');
                        return;
                    }
                    this.proceedWithSave();
                })
                .catch(error => {
                    console.error('Error validating follow-up:', error);
                    this.showToast('Error', 'Unable to validate. Please try again.', 'error');
                });
        }
    }

    proceedWithSave() {
        createFollowUpVisit({
            parentVisitId: this.recordId,
            followUpNeeded: this.followUpNeeded,
            followUpDate: this.followUpDate,
            //violation:this.hourViolation
        })
        .then(() => {
            this.showToast('Success', 'Your response has been successfully recorded!', 'success');
            this.handleCancel();
        })
        .catch(error => {
            console.error(error);
            this.showToast('Error', error.body ? error.body.message : error.message, 'error');
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

}