import { FlexCardMixin } from "omnistudio/flexCardMixin";
    import { CurrentPageReference } from 'lightning/navigation';
    import {interpolateWithRegex, interpolateKeyValue, loadCssFromStaticResource } from "omnistudio/flexCardUtility";
    
          import { LightningElement, api, track, wire } from "lwc";
          import pubsub from "omnistudio/pubsub";
          import { getRecord } from "lightning/uiRecordApi";
          import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
          import data from "./definition";
          
          import styleDef from "./styleDefinition";
              
          export default class cfEA_tenant_app_statusSupport_24_DeloitteConsulting extends FlexCardMixin(OmniscriptBaseMixin(LightningElement)){
              currentPageReference;        
              @wire(CurrentPageReference)
              setCurrentPageReference(currentPageReference) {
                this.currentPageReference = currentPageReference;
              }
              @api debug;
              @api recordId;
              @api objectApiName;
              @track _omniSupportKey = 'cfEA_tenant_app_statusSupport_24_DeloitteConsulting';
                  @api get omniSupportKey() {
                    return this._omniSupportKey;
                  }
                  set omniSupportKey(parentRecordKey) {
                    this._omniSupportKey = this._omniSupportKey  + '_' + parentRecordKey;
                  }
              @track record;
              
              @track Label={Flex_Case_Number:"Flex_Case_Number",
        EA_Add_Remove_Family_Members:"EA_Add_Remove_Family_Members",
        Flex_Edit:"Flex_Edit",
        Flex_Withdraw:"Flex_Withdraw",
        EA_Appeal:"EA_Appeal",
        CaseSummary:"CaseSummary",
        EA_AddReasonableAccommodationRequestButtonFlexCard:"EA_AddReasonableAccommodationRequestButtonFlexCard",
        EA_Upload_Reasonable_Accommodation_Docs:"EA_Upload_Reasonable_Accommodation_Docs",
        RequestReconsideration:"RequestReconsideration",
        EA_RequestInspection:"EA_RequestInspection",
        EA_RequestTransfer:"EA_RequestTransfer",
        Flex_Case_Type:"Flex_Case_Type",
        EA_Flex_ApplicantName:"EA_Flex_ApplicantName",
        Flex_Appeal_Number:"Flex_Appeal_Number",
        EA_OriginalApplicationNumber:"EA_OriginalApplicationNumber"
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