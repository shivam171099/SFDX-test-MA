import { LightningElement, track,api,wire } from 'lwc';
import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
import { CloseActionScreenEvent } from 'lightning/actions';
import {CurrentPageReference} from 'lightning/navigation';

export default class CallStaffPortalConsentLandlord extends OmniscriptBaseMixin(LightningElement) {


    @api recordId;
    @track caseId;
    @track jsonstring='';


    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
            this.caseId=currentPageReference.state.recordId;
            var caserecordid=this.caseId;
            this.jsonstring='\{"ContextId":"'+caserecordid+'","otherParam":"FAQ"}';
           
            this.dispatchEvent(new CloseActionScreenEvent());
        }
      
    }
}