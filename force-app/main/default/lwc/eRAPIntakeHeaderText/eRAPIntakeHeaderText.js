import { LightningElement,track } from 'lwc';
import HeaderMsg from '@salesforce/label/c.HeaderMsg'
export default class ERAPIntakeHeaderText extends LightningElement {

    @track Header = HeaderMsg;
}