import { FlexCardMixin } from "omnistudio/flexCardMixin";
    import { CurrentPageReference } from 'lightning/navigation';
    import {interpolateWithRegex, interpolateKeyValue, loadCssFromStaticResource } from "omnistudio/flexCardUtility";
    
          import { LightningElement, api, track, wire } from "lwc";
          import pubsub from "omnistudio/pubsub";
          import { getRecord } from "lightning/uiRecordApi";
          import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
          import data from "./definition";
          
          import styleDef from "./styleDefinition";
              
          export default class cfEA_tenant_app_statusSupport extends FlexCardMixin(OmniscriptBaseMixin(LightningElement)){
              currentPageReference;        
              @wire(CurrentPageReference)
              setCurrentPageReference(currentPageReference) {
                this.currentPageReference = currentPageReference;
              }
              @api debug;
              @api recordId;
              @api objectApiName;
              @track _omniSupportKey = 'cfEA_tenant_app_statusSupport';
                  @api get omniSupportKey() {
                    return this._omniSupportKey;
                  }
                  set omniSupportKey(parentRecordKey) {
                    this._omniSupportKey = this._omniSupportKey  + '_' + parentRecordKey;
                  }
              @track record;
              
              @track Label={EA_FlexCaseNumber:"EA Case #:",
        EA_ExpectedTESIReturnDate:"Expected TESI Return Date",
        EA_TESIReturn:"TESI Return",
        EA_TESIExtension:"TESI Extension",
        EA_TESI_Number:"TESI Number",
        EA_AppealDocketNumber:"Docket Number",
        EA_OriginalApplicationNumber:"Original Application Number",
        Flex_Appeal_Number:"Appeal Number",
        EA_Flex_ApplicantName:"Applicant Name",
        Flex_Case_Type:"Case Type",
        EA_RequestHardshipReconsideration:"Request Hardship Reconsideration",
        EA_Hardshipwaiverrequest:"Request Hardship Waiver",
        EA_TESIButton:"Request TESI",
        EA_RequestTransfer:"Request Transfer",
        RequestReconsideration:"Request Reconsideration for Reasonable Accommodation",
        EA_RequestInspection:"Submit Complaint",
        EA_Upload_Reasonable_Accommodation_Docs:"Upload Reasonable Accommodation Docs",
        EA_AddReasonableAccommodationRequestButtonFlexCard:"Add Reasonable Accommodation Request",
        CaseSummary:"Case Summary",
        EA_Appeal:"Appeal",
        Flex_Withdraw:"Withdraw",
        Flex_Edit:"Edit",
        EA_Add_Remove_Family_Members:"Add / Remove Family Members",
        Flex_Case_Number:"Case Number"
        };
              pubsubEvent = [];
              customEvent = [];
              
              connectedCallback() {
                super.connectedCallback();
                this.setThemeClass(data);
                this.setStyleDefinition(styleDef);
                data.Session = {} //reinitialize on reload
                
                      loadCssFromStaticResource(this, "ResumePageCustomCss", "/assets/styles/salesforce-lightning-design-system-vf.min.css").then(() => {
                      this.setDefinition(data);
                      this.isProcessing = false;
                      this.registerEvents();
                      }).catch(() => {
                      this.setDefinition(data);
                      this.registerEvents();
                    });
                
                this.customLabels = this.Label;
                      
                          this.fetchUpdatedCustomLabels();
                      
                
                
                
              }
              
              disconnectedCallback(){
                super.disconnectedCallback();
                    this.omniSaveState(this.records,this.omniSupportKey,true);
                    

                  this.unregisterEvents();
              }

              registerEvents() {
                
              }

              unregisterEvents(){
                
              }
            
              renderedCallback() {
                super.renderedCallback();
                
              }
          }