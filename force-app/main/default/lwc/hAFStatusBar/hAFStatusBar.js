import { LightningElement, api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { fetchCustomLabels } from "omnistudio/flexCardUtility";
 
 
 
export default class HAFStatusBar extends LightningElement {
    condition1 = false;
    condition2 = false;
    condition3 = false;
    allStatus = [];
    @track labels = [
        'Not_Submitted',
        'Submitted',
        'Pending',
        'Under_Review',
        'Waitlist',
        'Paid',
        'Closed',
        'Ready_for_Payment',
        'Approved',
        'Placement_Offered',
        'Cancelled',
        'Denied',
        'Duplicate',
        'Rejected',
        'Withdrawn',
        'Complete',
        'EA_Application_Timeout',
        'EA_Family_Placed',
        'EA_Termination_Issued',
        'EA_Terminated_Aid_Pending',
        'EA_FamilyExited',
        'EA_TerminatedExited',
        'EA_FamilyDiverted',
        'EA_ApplicationDenied',
        'ApplicationTimedout',
        'EA_Application_Withdrawn',
        'ID_me_Timeout',
        'EA_Contact_list',
        'EA_Reservation_Made',
        'EA_Submitted'];
    statusPath = [];
    value = 40;
    isRecursive = false;
    curStep = "step1";
    @api userLang;
    @api status;
    @api rectype;
    currentPageReference = null;
    urlStateParameters = null;
    recId = null;
 
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.setParametersBasedOnUrl();
        }
    }
    setParametersBasedOnUrl() {
        this.recId = this.urlStateParameters.cid || null;
    }
 
    renderedCallback() {
        if (this.status && !this.isRecursive) {
            this.validate();
        }
    }
 
    validate() {
        this.isRecursive = true;
        this.curStep = this.status;
        let statuss = [];
        let stage = true;
        fetchCustomLabels(this.labels, this.userLang).then(labels => {
            this.labels = labels;
            if (this.rectype == "Appeal" || this.rectype == "Letter Of Intent" || this.rectype == "EA Appeal") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status == this.labels.Approved || this.status == this.labels.Denied || this.status == this.labels.Cancelled || this.status == this.labels.Rejected || this.status == this.labels.Duplicate || this.status == this.labels.Withdrawn || this.status == this.labels.ApplicationTimedout || this.status == this.labels.ID_me_Timeout|| this.status == this.labels.EA_Application_Withdrawn) {
                    this.statusPath[3]["label"] = this.status;
                    this.statusPath[3]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
            else if (this.rectype == "RAFT Application" || this.rectype == "HomeBASE Application" || this.rectype == "Landlord Application") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Ready_for_Payment, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Paid, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status == this.labels.Approved || this.status == this.labels.Denied || this.status == this.labels.Withdrawn || this.status == this.labels.Cancelled || this.status == this.labels.Duplicate || this.status == this.labels.ApplicationTimedout || this.status == this.labels.ID_me_Timeout) {
                    this.statusPath[5]["label"] = this.status;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
            else if (this.rectype == "EA Family Shelter") {
               
               
                this.statusPath = [
                   
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Contact_list, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Placement_Offered, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Complete, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                ];
               
                if (this.status == this.labels.EA_FamilyExited ||this.status == this.labels.EA_ApplicationDenied || this.status == this.labels.EA_FamilyDiverted || this.status == this.labels.EA_TerminatedExited || this.status == this.labels.EA_Terminated_Aid_Pending || this.status == this.labels.EA_Termination_Issued || this.status == this.labels.EA_Family_Placed || this.status == this.labels.EA_Application_Timeout || this.status == this.labels.EA_Application_Withdrawn) {
                    this.statusPath[5]["label"] = this.status;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }
          
                this.setMainStatus(statuss, stage);
            }
            else if (this.rectype != "Letter Of Intent") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Paid, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status == this.labels.Approved || this.status == this.labels.Denied || this.status == this.labels.Withdrawn || this.status == this.labels.Cancelled || this.status == this.labels.Duplicate || this.status == this.labels.ApplicationTimedout || this.status == this.labels.ID_me_Timeout) {
                    this.statusPath[3]["label"] = this.status;
                    this.statusPath[3]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
        });
    }
    setMainStatus(statuss, stage) {
        let isAfterCur = false;
        this.curStep = this.status;
        for (let i = 0; i < this.statusPath.length; i++) {
            if (this.status == this.labels.EA_FamilyDiverted||this.status == this.labels.EA_Application_Timeout ||this.status == this.labels.EA_Application_Withdrawn ||this.status == this.labels.EA_ApplicationDenied ||this.status == this.labels.Cancelled || this.status == this.labels.Withdrawn || this.status == this.labels.Denied || (this.status == this.labels.Closed && (this.rectype == "EA Family Shelter" ||this.rectype == "RAFT Application" || this.rectype == "HomeBASE Application" || this.rectype == "Landlord Application"))
                || this.status == this.labels.Duplicate || this.status == this.labels.Rejected || this.status == this.labels.ApplicationTimedout || this.status == this.labels.ID_me_Timeout) {
                if (this.statusPath[i]["label"] === this.status) {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-current slds-is-active slds-text-body_regular";
                    this.statusPath[i]["stageProgress"] = "Current Stage:";
                } else {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-incomplete slds-text-body_regular";
                }
            }
            //Newly added code
            else if(this.status==this.labels.EA_Family_Placed||this.status==this.labels.EA_FamilyExited||this.status==this.labels.EA_Termination_Issued||this.status==this.labels.EA_Terminated_Aid_Pending||this.status==this.labels.EA_TerminatedExited){
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }//ended
            else if (this.statusPath[i]["label"] === this.status) {
                isAfterCur = true;
                this.statusPath[i]["style"] = "slds-path__item slds-is-current slds-is-active slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Current Stage:";
            }
            else if (isAfterCur) {
                this.statusPath[i]["style"] = "slds-path__item slds-is-incomplete slds-text-body_regular";
            }
            //Newly added code
            else if(this.status==this.labels.EA_Family_Placed||this.status==this.labels.EA_FamilyExited||this.status==this.labels.EA_Termination_Issued||this.status==this.labels.EA_Terminated_Aid_Pending||this.status==this.labels.EA_TerminatedExited){
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }//ended
            else {
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }
            statuss.push(this.statusPath[i]);
            if ( this.statusPath[i]["label"] == this.labels.Withdrawn || this.statusPath[i]["label"] == this.labels.Cancelled || this.statusPath[i]["label"] == this.labels.Duplicate) {
                break;
            }
        }
        this.allStatus = statuss;
        console.log(this.allStatus);
        if (this.appealStatus == "Error") {
            this.allStatus = [{ "label": "Error", "curstage": true }];
        }
    }
}