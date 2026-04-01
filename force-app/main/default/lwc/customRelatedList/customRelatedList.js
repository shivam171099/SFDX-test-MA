import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import getRelatedContacts from '@salesforce/apex/ERAPApplicationController.getRelatedContacts';
const columns = [{
    label: 'Name',
    fieldName: 'conLink',
    type: 'url',
    typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
},
{
    label: 'Email',
    fieldName: 'Email',
    type: 'email',
    clipText: true
},
{
    label: 'Phone',
    fieldName: 'Phone',
    type: 'phone'
}
];
export default class CustomRelatedList extends NavigationMixin(LightningElement) {
    @api recordId;
    data = [];
    columns = columns;
    @wire(getRelatedContacts, { contactId: '$recordId' })
    relatedContacts({ data, error }) {
        if (data) {
            data = JSON.parse(JSON.stringify(data));
            data.forEach(res => {
                res.conLink = '/' + res.Id;
            });
            this.data = data;
            this.error = undefined;
            if (error) {

            }
        }
    }
}