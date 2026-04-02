//Created this LWC as part of Jira Story 5373 for header name 
import { LightningElement } from 'lwc';
export default class CsrReportHeader extends LightningElement {
    headerTxt = 'Closed Screenings';

    connectedCallback() {
        let url = location.href;
        if(url && url.search('csr') != -1) {
            this.headerTxt = 'CSR Reservations';
        }
    }
}