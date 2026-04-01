import { LightningElement, api, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import getAttachmentRecords from '@salesforce/apex/AttachmentsController.getAttachmentRecords';
import successMsg from '@salesforce/label/c.Toast_Message_for_document_edit';
import errorMsg from '@salesforce/label/c.Error_toast_message_for_document_edit';



export default class DocumentDataTable extends LightningElement {

    @api recordId;
    @api CardTitle;
    @api RecordTypeName;
    @api FieldAPIName;
    saveDraftValues = [];

    @track attachmentList;
    @track sortBy;
    @track sortDirection;
    @track wiredAttachmentList = [];


    label = {
        successMsg,
        errorMsg
    };
    items =[]

    @wire(getAttachmentRecords, { recordId: '$recordId', type: '$RecordTypeName',title:'$CardTitle'})
    attchements(result) {
        console.log('attchements');
        this.wiredAttachmentList = result;
        if (result.data) {

            this.attachmentList = JSON.parse(JSON.stringify(result.data));
            let tempDocList = []; 
                
            let arr = Array.isArray(this.attachmentList)? this.attachmentList.dataColList: Object.values(this.attachmentList.dataColList);
            arr.forEach((record)=>{
                let col = Object.assign({}, record);
                if(col.type !== 'url'){
                         this.items = [...this.items,{ label: col.label, fieldName: col.fieldName, type: col.type, editable: col.editable, sortable: true }]
                }else {
                         this.items = [...this.items,{ label: col.label, fieldName: col.fieldName, type: col.type, editable: col.editable, sortable: true,typeAttributes: {label: { fieldName: 'docName' }, target: '_parent',  tooltip: { fieldName: 'docName' }} }]
                }

            })
             this.columns = this.items;
            let dataArr = Array.isArray(this.attachmentList)? this.attachmentList.dataList: Object.values(this.attachmentList.dataList);
            dataArr.forEach((record) => {
                 let tempDonRec = Object.assign({}, record.values);
                tempDonRec.docName = tempDonRec.Title;
                tempDonRec.Title = '/' + tempDonRec.ContentDocumentId;
                tempDonRec.EOHLC_Doc_Name__c = (tempDonRec.EOHLC_Doc_Name__c && tempDonRec.EOHLC_Doc_Name__c.trim() !== '') ? tempDonRec.EOHLC_Doc_Name__c : tempDonRec.docName;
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
        fieldname = fieldname === 'Title' ? 'docName' : fieldname;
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
        this.items = []
        await refreshApex(this.wiredAttachmentList);
    }
}