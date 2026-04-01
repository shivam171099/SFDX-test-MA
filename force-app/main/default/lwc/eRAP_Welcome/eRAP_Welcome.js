import { LightningElement,track} from 'lwc';
import Old_Central_App_Portal_Link from '@salesforce/label/c.Old_Central_App_Portal_Link';
import InvalidApplicationNumber from '@salesforce/label/c.ERR09_Welcome';
import applyhousinghelpsite from '@salesforce/label/c.applyhousinghelpsite';
import { NavigationMixin } from 'lightning/navigation';
export default class ERAP_Welcome extends NavigationMixin(LightningElement)  {
    @track showApplicationNumber=false;
	@track isMEAppNumber=false;
   
    @track label={Old_Central_App_Portal_Link,InvalidApplicationNumber,applyhousinghelpsite};
  
    appCheckoptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }
    ];
	appNumberoptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }
    ];
    
    handleChange(event) {
        const selectedOption = event.detail.value;
        // Fixed Review Now Violation : Mahesh
        if(selectedOption=== 'Yes'){
        this.showApplicationNumber=true;
        }
        else{
        this.showApplicationNumber=false;

        }
    }


	handleAppNumber(event) {
		const selectedOption = event.detail.value;
         this.isMEAppNumber=selectedOption;
	}

	handleSubmit(event) {
        const isInputsCorrect = [...this.template.querySelectorAll('.validate')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
            }, true);
        if (isInputsCorrect) {
           // Fixed Review Now Violation : Mahesh
        if (this.isMEAppNumber=== 'Yes'){
               
            this[NavigationMixin.Navigate]({
                "type": "standard__webPage",
                "attributes": {
                    "url":Old_Central_App_Portal_Link
                
                }
            });
            

        }
        else {
            this[NavigationMixin.Navigate]({
                "type": "standard__webPage",
                "attributes": {
                    "url":"/s/login"
                
                }
            });
            
        }
    }
  
    }

    
}