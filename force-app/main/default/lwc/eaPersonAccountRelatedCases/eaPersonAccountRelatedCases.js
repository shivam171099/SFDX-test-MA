import { LightningElement, api, wire } from 'lwc';
import getPersonAccountRelatedCases from '@salesforce/apex/ERAPApplicationController.getPersonAccountRelatedCases';

export default class EaPersonAccountRelatedCases extends LightningElement {
    @api recordId;
    cases = [];
    error;
    isLoading = true;
    hasPersonAccount = true;

    columns = [
        { label: 'Case#', fieldName: 'caseUrl', type: 'url', typeAttributes: { label: { fieldName: 'CaseNumber' }, target: '_self' } },
        { label: 'Creation Date', fieldName: 'CreatedDate', type: 'date', typeAttributes: { month: 'numeric', day: 'numeric', year: 'numeric' } },
        { label: 'Status', fieldName: 'Status', type: 'text' },
        { label: 'Case Sub-status', fieldName: 'EA_Case_Sub_Status__c', type: 'text' },
        { label: 'Case Record Type', fieldName: 'Record_Type_Name__c', type: 'text' }
    ];

    @wire(getPersonAccountRelatedCases, { caseId: '$recordId' })
    wiredCases({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.hasPersonAccount = data.length > 0;
            this.cases = data.map(c => ({ ...c, caseUrl: `/lightning/r/Case/${c.Id}/view` }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.cases = [];
            this.hasPersonAccount = true;
        }
    }

    get showNoPersonAccount() {
        return !this.isLoading && !this.hasPersonAccount;
    }

    get showTable() {
        return !this.isLoading && !this.error && this.cases.length > 0;
    }
}