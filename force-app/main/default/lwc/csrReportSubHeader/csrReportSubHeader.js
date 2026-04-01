//Created this LWC as part of Jira Story 5373 for sub header name 
import { LightningElement } from 'lwc';
export default class CsrReportSubHeader extends LightningElement {
    headerTxt = 'All Complete Screenings';

    connectedCallback() {
        let url = location.href;
        if(url && url.search('csr') != -1) {
            this.headerTxt = 'CSR Reservations';
        }
    }
}