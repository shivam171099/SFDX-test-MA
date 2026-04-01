import { api, wire, LightningElement } from 'lwc';
import calculateBenefit from '@salesforce/apex/ProcessPayment.calculateBenefit';

export default class ContactBenefitCalculation extends LightningElement {
    @api recordId;
    message = '';
    @wire(calculateBenefit, { caseId: '$recordId' })
    benefitAvailable({ error, data }) {

        if (data !== null) {
            if (data == true) {
                this.message = 'Review past cases/ payments on tenant Contact Card and duplicate contact cards to determine available funds';
            }
            else if(data == false){
                this.message = 'Total Benefit Cap reached in last 12 months, no funding available';
            }
        }
        else if (error) {
            this.message = 'Error occured while calculating benefits';
        }
    }
}