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
        //'EA_Terminated_Aid_Pending',
        'EA_FamilyExited',
        //'EA_TerminatedExited',
        'EA_FamilyDiverted',
        'EA_ApplicationDenied',
        'ApplicationTimedout',
        'EA_Application_Withdrawn',
        'ID_me_Timeout',
        'EA_Contact_list',
        'EA_Reservation_Made',
        'EA_Submitted',
        'EA_Appeal_Filed',
        'EA_Appeal_Pending_Scheduling',
        'EA_Appeal_Hearing_Scheduled',
        'EA_Appeal_Did_Not_Attend',
        'EA_Appeal_Dismissed',
         'Expired_Status',
         'EA_OnLeave',
         'EA_ReturnRecommendedOutcome',
         'EA_TESIReturnApproved',
         'EA_TESIReturnDenied',
         'EA_TESIRequestDenied',
         'EA_Abandoned',
         'Application_Terminated',
         'EA_Approved_Granted_EOHLC_action_overturned',
         'EA_Approved_Granted_Denied_in_part',
         'EA_Denied_EOHLC_action_upheld',
         'EA_Dismissed_Other',
         'EA_DNA_Dismissed',
         'EA_Dismissed_not_applicable_reason',
         'EA_Remanded_Dismissed',
         'EA_Rescinded_Dismissed',
         'EA_Moot_Dismissed',
         'EA_Untimely_Dismissed',
         'EA_Withdrawl_Dismissed',
         'EA_denied_previous_Noncompliance_pending_decision',
         'EA_DNA_Dismissed_previous_Noncompliance_pending_decision',
         'EA_Remanded',
         'EA_Remanded_ADA',
         'EA_Stayed',
         'EA_HOHChange',
         'EA_Transfer_Decision',
         'EA_Inactive',
         'EA_NOFA', // added as part of DHC-5120
         'HB_Termination_Complete' // added as part of DHC-5043 
        ];
    statusPath = [];
    value = 40;
    isRecursive = false;
    curStep = "step1";
    @api userLang;
    @api status;
    @api rectype;
    @api ninetyDaysCheck;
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
            if (this.rectype === "Appeal" || this.rectype === "Letter Of Intent") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
              /* if(this.status === this.labels.Approved && this.ninetyDaysCheck === true){
                    console.log('if condition----');
                    this.statusPath[3]["label"] = this.labels.Expired_Status;
                    this.statusPath[3]["stageProgress"] = "Current Stage:";
                }else*/ if (this.status === this.labels.Approved  || this.status === this.labels.Expired_Status  ||  this.status === this.labels.Denied || this.status === this.labels.Cancelled || this.status === this.labels.Rejected || this.status === this.labels.Duplicate || this.status === this.labels.Withdrawn || this.status === this.labels.ApplicationTimedout || this.status === this.labels.ID_me_Timeout|| this.status === this.labels.EA_Application_Withdrawn) {
                    this.statusPath[3]["label"] = this.status;
                    this.statusPath[3]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
            else if (this.rectype === "RAFT Application" || this.rectype === "HomeBASE Application" || this.rectype === "Landlord Application") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Ready_for_Payment, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Paid, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status === this.labels.Approved  || this.status === this.labels.Denied || this.status === this.labels.Withdrawn || this.status === this.labels.Cancelled || this.status === this.labels.Duplicate || this.status === this.labels.ApplicationTimedout || this.status === this.labels.ID_me_Timeout || this.status === this.labels.HB_Termination_Complete) {  // added Termination status for HB as part of DHC-5043
                    this.statusPath[5]["label"] = this.status;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
            else if (this.rectype === "EA Family Shelter") {
               
               
                this.statusPath = [
                   
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Contact_list, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Placement_Offered, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Complete, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                ];
               
                if (this.status === this.labels.EA_FamilyExited || this.status === this.labels.EA_HOHChange ||this.status === this.labels.EA_ApplicationDenied || this.status === this.labels.EA_FamilyDiverted || /*this.status === this.labels.EA_TerminatedExited || this.status === this.labels.EA_Terminated_Aid_Pending || this.status === this.labels.EA_Termination_Issued ||*/ this.status === this.labels.EA_Family_Placed || this.status === this.labels.EA_Application_Timeout || this.status === this.labels.EA_Application_Withdrawn) {
                    this.statusPath[5]["label"] = this.status;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }else if(this.status === this.labels.EA_Termination_Issued){
                    this.statusPath[5]["label"] = this.labels.Application_Terminated;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }
          
                this.setMainStatus(statuss, stage);
            }
            /** Added as part of DHC-4100 Appeals */
            /** Modified as a part of DHC-4430 */
            else if (this.rectype === "EA Appeal") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Appeal_Filed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Appeal_Pending_Scheduling, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_Appeal_Hearing_Scheduled, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_NOFA, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }, // added as part of DHC-5120
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status === this.labels.EA_Approved_Granted_EOHLC_action_overturned || this.status === this.labels.EA_Approved_Granted_Denied_in_part || this.status === this.labels.EA_Denied_EOHLC_action_upheld || this.status === this.labels.EA_Dismissed_Other || this.status == this.labels.EA_DNA_Dismissed || this.status == this.labels.EA_Dismissed_not_applicable_reason || this.status == this.labels.EA_Remanded_Dismissed || this.status == this.labels.EA_Rescinded_Dismissed || this.status == this.labels.EA_Moot_Dismissed || this.status == this.labels.EA_Untimely_Dismissed || this.status == this.labels.EA_Withdrawl_Dismissed || this.status == this.labels.EA_Remanded || this.status == this.labels.EA_DNA_Dismissed_previous_Noncompliance_pending_decision || this.status == this.labels.EA_denied_previous_Noncompliance_pending_decision || this.status == this.labels.EA_Remanded_ADA || this.status == this.labels.EA_Stayed || this.status == this.labels.EA_Transfer_Decision || this.status == this.labels.EA_Inactive) {
                    this.statusPath[5]["label"] = this.status;
                    this.statusPath[5]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
             /** Added as part of DHC-4100 Appeals end*/
             /** Modified as a part of DHC-4430 end*/

             /**  Added as part of DHC-4120: TESI **/
             else if (this.rectype === "TESI") {
                this.statusPath = [
                    { "label": this.labels.Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_OnLeave, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.EA_ReturnRecommendedOutcome, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }
                ];
                if (this.status === this.labels.EA_TESIRequestDenied || this.status === this.labels.EA_TESIReturnApproved || this.status === this.labels.EA_TESIReturnDenied || this.status === this.labels.EA_Abandoned) {
                    this.statusPath[4]["label"] = this.status;
                    this.statusPath[4]["stageProgress"] = "Current Stage:";
                }
                this.setMainStatus(statuss, stage);
            }
            /**  Added as part of DHC-4120: TESI end**/
            else if (this.rectype !== "Letter Of Intent") {
                this.statusPath = [
                    { "label": this.labels.Not_Submitted, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Under_Review, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Paid, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" },
                    { "label": this.labels.Closed, "curstage": false, "style": "slds-path__item slds-is-incomplete slds-text-body_regular", "stageProgress": "Not Completed Stage:" }];
                if (this.status === this.labels.Approved || this.status === this.labels.Denied || this.status === this.labels.Withdrawn || this.status === this.labels.Cancelled || this.status === this.labels.Duplicate || this.status === this.labels.ApplicationTimedout || this.status === this.labels.ID_me_Timeout) {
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
            if (this.status === this.labels.EA_FamilyDiverted|| this.status === this.labels.EA_HOHChange  ||this.status === this.labels.Expired_Status  || this.status === this.labels.EA_Application_Timeout ||this.status === this.labels.EA_Application_Withdrawn ||this.status === this.labels.EA_ApplicationDenied ||this.status === this.labels.Cancelled || this.status === this.labels.Withdrawn || this.status === this.labels.Denied || this.status === this.labels.HB_Termination_Complete || (this.status === this.labels.Closed && (this.rectype === "EA Family Shelter" ||this.rectype === "RAFT Application" || this.rectype === "HomeBASE Application" || this.rectype === "Landlord Application"))
                || this.status === this.labels.Duplicate || this.status === this.labels.Rejected || this.status === this.labels.ApplicationTimedout || this.status === this.labels.ID_me_Timeout || this.status === this.labels.EA_TESIRequestDenied || this.status === this.labels.EA_TESIReturnDenied || this.status === this.labels.EA_Abandoned) { // added Termination status for HB as part of DHC-5043
                if (this.statusPath[i]["label"] === this.status) {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-current slds-is-active slds-text-body_regular";
                    this.statusPath[i]["stageProgress"] = "Current Stage:";
                } else {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-incomplete slds-text-body_regular";
                }
            }
            //Newly added code as part
            else if(this.status === this.labels.EA_Family_Placed||this.status === this.labels.EA_FamilyExited||this.status === this.labels.EA_Termination_Issued /*||this.status === this.labels.EA_Terminated_Aid_Pending||this.status === this.labels.EA_TerminatedExited*/ || this.status === this.labels.EA_TESIReturnApproved){
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }//ended
           /* else if(this.ninetyDaysCheck === true){
                 if (this.statusPath[i]["label"] === this.labels.Expired_Status) {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-current slds-is-active slds-text-body_regular";
                    this.statusPath[i]["stageProgress"] = "Current Stage:";
                } else {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-incomplete slds-text-body_regular";
                }
            }*/
            // Newly added code as part of DHC-4100
            // Added as a part of DHC-4430
            else if(this.rectype === "EA Appeal" && (this.status === this.labels.EA_Approved_Granted_EOHLC_action_overturned)){
                 this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                 this.statusPath[i]["stageProgress"] = "Current Stage:";
            }
              else if(this.rectype === "EA Appeal" && (this.status === this.labels.EA_Approved_Granted_Denied_in_part || this.status === this.labels.EA_Denied_EOHLC_action_upheld || this.status === this.labels.EA_Dismissed_Other || this.status === this.labels.EA_DNA_Dismissed || this.status === this.labels.EA_Dismissed_not_applicable_reason || this.status === this.labels.EA_Remanded_Dismissed || this.status === this.labels.EA_Rescinded_Dismissed || this.status === this.labels.EA_Moot_Dismissed || this.status === this.labels.EA_Untimely_Dismissed || this.status === this.labels.EA_Withdrawl_Dismissed || this.status === this.labels.EA_Remanded || this.status === this.labels.EA_DNA_Dismissed_previous_Noncompliance_pending_decision || this.status === this.labels.EA_denied_previous_Noncompliance_pending_decision || this.status === this.labels.EA_Remanded_ADA || this.status === this.labels.EA_Stayed || this.status === this.labels.EA_Transfer_Decision || this.status === this.labels.EA_Inactive)){
                if(this.statusPath[i]["label"] === this.status) {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-current slds-is-active slds-text-body_regular";
                    this.statusPath[i]["stageProgress"] = "Current Stage:";
                }
                else {
                    this.statusPath[i]["style"] = "slds-path__item slds-is-incomplete slds-text-body_regular";
                }
                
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
            else if(this.status === this.labels.EA_Family_Placed||this.status === this.labels.EA_FamilyExited||this.status === this.labels.EA_Termination_Issued /*||this.status === this.labels.EA_Terminated_Aid_Pending||this.status === this.labels.EA_TerminatedExited*/ || this.status === this.labels.EA_TESIReturnApproved){
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }//ended
            else {
                this.statusPath[i]["style"] = "slds-path__item slds-is-complete slds-text-body_regular";
                this.statusPath[i]["stageProgress"] = "Completed Stage:";
            }
            statuss.push(this.statusPath[i]);
            if ( this.statusPath[i]["label"] === this.labels.Withdrawn || this.statusPath[i]["label"] === this.labels.Cancelled || this.statusPath[i]["label"] === this.labels.Duplicate) {
                break;
            }
        }
        this.allStatus = statuss;
        console.log(this.allStatus);
        if (this.appealStatus === "Error") {
            this.allStatus = [{ "label": "Error", "curstage": true }];
        }
    }
}