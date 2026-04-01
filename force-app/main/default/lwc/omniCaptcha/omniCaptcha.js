import { LightningElement, api } from 'lwc';
  import { OmniscriptBaseMixin } from 'omnistudio/omniscriptBaseMixin';
  import { getNamespaceDotNotation } from "omnistudio/omniscriptInternalUtils";

  
  export default class OmniInvisibleRecaptcha extends OmniscriptBaseMixin(LightningElement) {
  
      @api debug;
      @api omniScriptApi;
      _ns = getNamespaceDotNotation();
      @api isHuman;
      isRendered;
      
  
      connectedCallback() {
        //   if (this.debug) console.log('Current OS JSON: '+JSON.stringify(this.omniJsonData));
          this.handleVerify = this.handleVerify.bind(this);
          this.handleExpired = this.handleExpired.bind(this);
          document.addEventListener("grecaptchaVerified", this.handleVerify);
          document.addEventListener("grecaptchaExpired", this.handleExpired);

          document.addEventListener( 'omniaggregate',this.omniUpdateHandler.bind(this));
         
      }
      
      handleExpired(e) {
          this.isHuman = false;
          this.omniUpdateDataJson({"isHuman":this.isHuman});
      }

      
      omniUpdateHandler(event) {
        if(event.detail) {
            this.omniDataJSON = event.detail;
            
        }
      }
      
     handleVerify(e){
        //   if (this.debug) console.log('Current event data: '+ JSON.stringify(e.detail));

          document.addEventListener( 'omniaggregate', this.omniUpdateHandler.bind(this));
          
          const options = {};
          const params = {
              input: JSON.stringify(e.detail),
              sClassName: `${this._ns}IntegrationProcedureService`,
              // sClassName: 'IntegrationProcedureService',
              sMethodName: "verify_captcha",
              options: JSON.stringify(options)
          };

          if (this.debug) console.log('IP Params: '+ JSON.stringify(params));
          // let responseKey = e.detail.response;

          this.omniRemoteCall(params, true).then(async response => {
            console.log('response',response);
            if(response!=null){
                window.console.log(response.result, 'response');
                this.isHuman = response.result.IPResult.success;
                 console.log('isHuman',this.isHuman );
                if(this.isHuman) {
                  this.omniUpdateDataJson({"isHuman":this.isHuman, "responseKey": e.detail.response});
                  const apiVersion = this.omniGetApiVersion();
                  console.log(apiVersion, '1Current OS JSON: '+JSON.stringify(this.omniJsonData));

                  this.omniNextStep();
                 

                }else{
                  this.omniUpdateDataJson({"isHuman":this.isHuman});
                  this.omniUpdateDataJson({"error-code":response.result.IPResult['error-codes']});
                  this.omniUpdateDataJson({"error":response.result.IPResult['error']});
                }
            }else {
                this.omniUpdateDataJson({"isHuman":this.isHuman});
                this.omniUpdateDataJson({"error-code":"Check secret key"});
            }

          }).catch(error => {
                  window.console.log(error, 'error');
              });
      }
  
      disconnectedCallback() {
          document.dispatchEvent(new CustomEvent("grecaptchaReset", {}));
          document.removeEventListener("grecaptchaVerified", this.handleVerify);
      }
  
      renderedCallback() {
          let divElement = this.template.querySelector('div.recaptchaInvisible');
          let payload = {element: divElement, badge: 'bottomright'};
          document.dispatchEvent(new CustomEvent("grecaptchaRender", {"detail": payload}));
          this.isHuman = false;
          this.omniUpdateDataJson({"isHuman":this.isHuman});
      }
  
  
  }