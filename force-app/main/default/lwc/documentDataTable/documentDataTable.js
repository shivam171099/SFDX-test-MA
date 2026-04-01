import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import getAttachmentRecords from '@salesforce/apex/AttachmentsController.getAttachmentRecords';
import successMsg from '@salesforce/label/c.Toast_Message_for_document_edit';
import errorMsg from '@salesforce/label/c.Error_toast_message_for_document_edit';

// datatable columns with row actions. Set sortable = true
const columns = [
    //{ label: 'Title', fieldName: 'Title', sortable: "true" },
    { label: 'Title', fieldName: 'docName', sortable: "true",
    type: 'url',
    typeAttributes: {label: { fieldName: 'Title' }, target: '_parent'} },
    { label: 'CreatedBy', fieldName: 'CreatedByName__c', type: 'text', sortable: "true" },
    { label: 'LastModifiedDate', fieldName: 'LastModifiedDate', type: 'date-local', sortable: "true" },
    { label: 'Verified', fieldName: 'Verified__c', type: 'boolean', editable: true, sortable: "true" }];

export default class DocumentDataTableWithUploadFile extends LightningElement {

    @api recordId;
    @api CardTitle;
    @api FieldAPIName;
    saveDraftValues = [];

    @track attachmentList;
    @track columns = columns;
    @track sortBy;
    @track sortDirection;
    @track wiredAttachmentList = [];

    label = {
        successMsg,
        errorMsg
    };

    @wire(getAttachmentRecords, { recordId: '$recordId', FieldAPIName: '$FieldAPIName' })
    attchements(result) {
        this.wiredAttachmentList = result;
        if (result.data) {

            this.attachmentList = result.data;
            let tempDocList = []; 
            this.attachmentList.forEach((record) => {
                let tempDonRec = Object.assign({}, record);  
                tempDonRec.docName = '/' + tempDonRec.ContentDocumentId;
                tempDocList.push(tempDonRec);
                
            });
            
            this.attachmentList = tempDocList;
            this.error = undefined;
        } else if (result.error) {
            this.error = result.error;
            this.attachmentList = [];
        }
    }

    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.attachmentList));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1 : -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.attachmentList = parseData;
    }


    handleSave(event) {
        this.saveDraftValues = event.detail.draftValues;
        const recordInputs = this.saveDraftValues.slice().map(draft => {
            const fields = Object.assign({}, draft);
            return { fields };
        });

        // Updateing the records using the UiRecordAPi
        const promises = recordInputs.map(recordInput => updateRecord(recordInput));
        Promise.all(promises).then(Response => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: successMsg,
                    variant: 'success'
                })
            );
            this.saveDraftValues = [];
            return this.refresh();
        }).catch(error => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: errorMsg,
                    message: error,
                    variant: 'error'
                })
            );
        })
            .finally(() => {
                this.saveDraftValues = [];
            });
    }

    //This function is used to refresh the table once data updated
    async refresh() {
        await refreshApex(this.wiredAttachmentList);
    }
}