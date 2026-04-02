import { LightningElement, api, wire, track } from 'lwc';
import { getListInfoByName, getListRecordsByName } from 'lightning/uiListsApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class CustomListView extends LightningElement {
    @api objectApiName;
    @api listViewApiNames;
    @track optionalFields = [];

    columns = [];
    records = [];
    objectInfo;
    listViewInfoData;
    isObjectInfoReady = false;
    listViewOptions = [];
    listViewApiName;

    connectedCallback() {
        this.generateListViewOptions();
    }

    generateListViewOptions() {
        if (this.listViewApiNames) {
            const listViewArray = this.listViewApiNames.split(';');
            this.listViewOptions = listViewArray.map(listView => ({
                label: listView.replaceAll('_', ' '),
                value: listView
            }));
            if (listViewArray.length > 0) {
                this.listViewApiName = listViewArray[0];
            }
        }
    }

    handleListViewChange(event) {
        this.listViewApiName = event.detail.value;
    }

    @wire(getObjectInfo, { objectApiName: '$objectApiName' })
    wiredObjectInfo({ error, data }) {
        if (data) {
            this.objectInfo = data;
            console.log(this.objectInfo, "<=====");
            this.isObjectInfoReady = true;
            this.processListViewInfo();
        } else if (error) {
            console.error('Error fetching object info:', error);
        }
    }

    @wire(getListInfoByName, { objectApiName: '$objectApiName', listViewApiName: '$listViewApiName' })
    listViewInfo({ error, data }) {
        if (data) {
            this.listViewInfoData = data;
            if (this.isObjectInfoReady) {
                this.processListViewInfo();
            }
        } else if (error) {
            console.error('Error fetching list view info:', error);
        }
    }

    processListViewInfo() {
        if (!this.objectInfo || !this.listViewInfoData) {
            return;
        }

        this.optionalFields = this.listViewInfoData.displayColumns.map(column => {
            return `${this.objectApiName}.${column.fieldApiName}`;
        });
        this.columns = this.listViewInfoData.displayColumns.map(column => {
            const fieldApiName = column.fieldApiName;
            const isLookup = column.lookupId;
            const isNameField = fieldApiName === 'Name';

            let columnType = 'text';

            if (this.objectInfo.fields[fieldApiName]) {
                columnType = this.objectInfo.fields[fieldApiName].dataType.toLowerCase();
            }

            if (isNameField) {
                return {
                    label: column.label,
                    fieldName: 'NameUrl',
                    type: 'url',
                    typeAttributes: {
                        label: { fieldName: 'Name' },
                        target: '_self'
                    }
                };
            } else if (isLookup) {
                let lookupFieldPrefix = fieldApiName.replace('.','');
                return {
                    label: column.label,
                    fieldName: `${lookupFieldPrefix}Url`,
                    type: 'url',
                    typeAttributes: {
                        label: { fieldName: `${lookupFieldPrefix}` },
                        target: '_self'
                    }
                };
            }

            return {
                label: column.label,
                fieldName: fieldApiName,
                type: columnType,
            };
        });
    }

    @wire(getListRecordsByName, {
        objectApiName: '$objectApiName',
        listViewApiName: '$listViewApiName',
        optionalFields: '$optionalFields'
    })
    listViewRecords({ error, data }) {
        if (data) {
            console.log(data,"<==")
            this.records = data.records.map(record => {
                const row = {};
                Object.entries(record.fields).forEach(([fieldApiName, field]) => {
                    row[fieldApiName] = field.value;

                    if (field.lookupId || (typeof field.value === "object" && field.value !== null && !Array.isArray(field.value))) {
                        const relatedRecord = field.value;
                        const relatedField = Object.keys(relatedRecord.fields)[0];
                        row[`${fieldApiName}${relatedField}`] = field.displayValue;
                        row[`${fieldApiName}${relatedField}Url`] = `/${relatedRecord.id}`;
                    }

                    if (fieldApiName === 'Name') {
                        row['Name'] = field.value;
                        row['NameUrl'] = `/${record.id}`;
                    }
                });
                return row;
            });
        } else if (error) {
            console.error('Error fetching list view records:', error);
        }
    }


    get objectLabel() {
        return this.objectInfo && this.objectInfo.labelPlural;
    }
}