import { LightningElement, api, track } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowNavigationNextEvent } from "lightning/flowSupport";
import ID_FIELD from "@salesforce/schema/Contact.Id";
import ETO_ParticipantID_FIELD from "@salesforce/schema/Contact.EA_ETO_ParticipantID__c";
import ETO_SubjectID_FIELD from "@salesforce/schema/Contact.EA_ETO_SubjectID__c";
import ETO_GUID_FIELD from "@salesforce/schema/Contact.EA_ETO_GUID__c";
import ETO_Search_FIELD from "@salesforce/schema/Contact.ETO_Search__c";
import etoSearchDetails from "./eTOSearchDetails.html";
import eTOSearchDetailsModal from "./eTOSearchDetailsModal.html";
import getLWCETOSSOToken from '@salesforce/apex/ETOSyncCtrl.getLWCETOSSOToken';
import getLWCETOParticipant from '@salesforce/apex/ETOSyncCtrl.getLWCETOParticipant';

export default class ETOSearchDetails extends LightningElement {

    @track selectedRow = {};
    @track showRowDetails = {};
    @track modaltableData = [];
    isLoading = false;

    @api contactsList;
    @api tableName;
    @api triggerETOSync;

    concolumns = [
        {
            label: 'First Name',
            fieldName: 'FirstName',
            type: 'text',
        }, {
            label: 'Last Name',
            fieldName: 'LastName',
            type: 'text'
        }, {
            label: 'DOB',
            fieldName: 'Birthdate',
            type: 'text'
        }, {
            label: 'SSN',
            fieldName: 'EA_ssn__c',
            type: 'text'
        }, {
            label: 'ETO Search Status',
            fieldName: 'ETO_Search__c',
            type: 'button', //{ fieldName: 'dynamicType' },
            typeAttributes: {
                label: { fieldName: 'ETO_Search__c' },
                name: 'openModal',
                variant: 'base',
                disabled: { fieldName: 'disableHyperlink' }
            }
        }, {
            label: 'ETO Participant Id',
            fieldName: 'EA_ETO_ParticipantID__c',
            type: 'text'
        }
    ];

    modalcolumns = [
        {
            label: 'First Name',
            fieldName: 'FirstName',
            type: 'text',
        }, {
            label: 'Last Name',
            fieldName: 'LastName',
            type: 'text'
        }, {
            label: 'DOB',
            fieldName: 'FormatedDOB',
            type: 'text'
        }, {
            label: 'SSN',
            fieldName: 'SocialSecurityNumber',
            type: 'text'
        },
        {
            label: 'ETO Participant Case Id',
            fieldName: 'ID',
            type: 'text',
        },
        {
            label: 'Additional Information',
            fieldName: 'additionalInfo',
            type: 'text',
            wrapText: true
        }
    ];


    render() {
        switch (this.tableName) {
            case 'Modal':
                return eTOSearchDetailsModal;
            default:
                return etoSearchDetails;
        }
    }


    connectedCallback() {
        try {
            if (this.contactsList && Array.isArray(this.contactsList)) {
                this.contactsList = this.contactsList.map(contactRes => {
                    const etoSearch = contactRes.ETO_Search__c;
                    const disableHyperlink = etoSearch !== 'Multiple Matches Found';
                    //const dynamicType = disableHyperlink ? 'text' : 'button';
                    return {
                        ...contactRes,
                        disableHyperlink,
                        //dynamicType
                    };
                });
            }
            console.log(JSON.stringify(this.contactsList), "this.contactsList");
        } catch (error) {
            console.error('Error parsing JSON data: ', error);
        }
    }


    formatJsonDate(jsonDate) {
        if (jsonDate) {
            const timestamp = parseInt(jsonDate.match(/\d+/)[0], 10);
            const date = new Date(timestamp);
            return `${(date.getMonth() + 1).toString().padStart(2, '0')}/` +
                `${date.getDate().toString().padStart(2, '0')}/` +
                `${date.getFullYear()}`
        }
        return null;
    }

    handleRowSelection(event) {
        this.selectedRow = event.detail.selectedRows[0];
        console.log(this.selectedRow, "this.selectedRow")
    }

    clickRowSelection(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        const multipleIds = row.Multiple_Case_Participant_Ids__c.split(',');
        console.log(actionName, "actionName");
        if (actionName === 'openModal') {
            this.tableName = 'Modal'
            this.isLoading = true;
            this.showRowDetails = row;
            const modaltableDataPromises = [];
            getLWCETOSSOToken().then(token => {
                multipleIds.forEach(pId => {
                    console.log(pId, 'pId', token);
                    const promise = getLWCETOParticipant({ pId: pId, securityToken: token }).then(async result => {
                        const parsedData = JSON.parse(result);
                        parsedData.FormatedDOB = this.formatJsonDate(parsedData.DateOfBirth);
                        const { ID, FirstName, LastName, FormatedDOB, SocialSecurityNumber, SubjectID, GUID } = parsedData;
                        return { ID, FirstName, LastName, FormatedDOB, SocialSecurityNumber, SubjectID, GUID };
                    }).catch(error => {
                        const errorMessage = error.body?.message || error.message || "Unknown error occured";
                        console.log(errorMessage,"errorMessage");
                        if(errorMessage.includes('You do not have permissions to access this participant from this site')) {
                            return { 
                                ID: pId, 
                                FirstName: row.FirstName, 
                                LastName: row.LastName, 
                                FormatedDOB: null, 
                                SocialSecurityNumber: null, 
                                SubjectID: null, 
                                GUID: null, 
                                additionalInfo: 'You do not have permissions to access this participant from this site'
                            };
                        };
                    });
                    modaltableDataPromises.push(promise);
                });
                Promise.all(modaltableDataPromises).then((modaltableData) => {
                    this.modaltableData = modaltableData;
                    this.isLoading = false;
                }).catch(error => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error fetching ETO details',
                            message: error.body.message,
                            variant: 'error',
                        }),
                    );
                    console.error('Error getting ETO details ', error.body.message);
                });
            }).catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error getting ETO token',
                        message: error.body.message,
                        variant: 'error',
                    }),
                );
                console.error('Error getting ETO details ', error.body.message);
            });
        }
    }

    closeModal() {
        this.tableName = 'ViewContacts'
        this.modaltableData = [];
    }

    saveModal() {
        this.tableName = 'ViewContacts'
        const fields = {};
        if(this.selectedRow.SubjectID) {
        this.contactsList = this.contactsList.map(record => {
            if(record.Id === this.showRowDetails.Id) {
                const disableHyperlink = true;
                return {
                    ...record,
                    ETO_Search__c: 'Unique Match Found',
                    EA_ETO_ParticipantID__c: (this.selectedRow.ID).toString(),
                    disableHyperlink
                };
            } 
            return record;
        });
        fields[ID_FIELD.fieldApiName] = this.showRowDetails.Id;
        fields[ETO_ParticipantID_FIELD.fieldApiName] = (this.selectedRow.ID).toString();
        fields[ETO_SubjectID_FIELD.fieldApiName] = (this.selectedRow.SubjectID).toString();
        fields[ETO_GUID_FIELD.fieldApiName] = (this.selectedRow.GUID).toString();
        fields[ETO_Search_FIELD.fieldApiName] = 'Unique Match found';
        const recordInput = {
            fields: fields
        };
        console.log(recordInput,"recordInput");
        updateRecord(recordInput).then(() => {
            console.log("<===save===>");
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Contact update successfully!',
                    variant: 'success'
                }));
        }).catch((error) => {
            console.log("<===error===>");
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error updating contact',
                    message: error.body.message,
                    variant: 'error'
                })
            )
        });
        this.modaltableData = [];
        const triggerValue = this.contactsList.every(record => 
            record.ETO_Search__c !== 'Multiple Matches Found'
        );
        this.triggerETOSync = triggerValue ? "Yes" : "No";
        console.log(triggerValue, this.triggerETOSync, "<=====tigger");
        if(this.triggerETOSync === 'Yes') {
            const nextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(nextEvent);
        }
      }
    }

    get hasConData() {
        return this.contactsList && this.contactsList.length > 0;
    }

    get hasETOData() {
        console.log(this.modaltableData, "modaltableData");
        return this.modaltableData && this.modaltableData.length > 0;
    }

}