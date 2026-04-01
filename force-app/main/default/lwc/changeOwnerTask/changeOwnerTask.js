import { LightningElement, track, api } from 'lwc';
import getFromUserTasks from '@salesforce/apex/TaskController.getFromUserTasks';
import fetchRecords from '@salesforce/apex/TaskController.fetchRecords';
import updateChangeTaskOwner from '@salesforce/apex/TaskController.updateChangeTaskOwner';
import updateChangeSelectedTaskOwner from '@salesforce/apex/TaskController.updateChangeSelectedTaskOwner';
import isAllowToChangeOwnerListView from '@salesforce/apex/TaskController.isAllowToChangeOwnerListView';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const DELAY = 500;

const columns = [
    { label: 'Name', fieldName: 'name' },
    { label: 'Subject', fieldName: 'subject' },
    { label: 'Dua Date', fieldName: 'dueDate' }
];


export default class ChangeOwnerTask extends LightningElement {

    @api helpText = "User From";
    @api moveLabelTo = "From";
    @api required;
    @api selectedIconName = "standard:user";
    @api objectLabel = "Task";
    recordsList = [];
    recordsListTaskTo = [];
    selectedRecordName;

    @api objectApiName = "User";
    @api fieldApiName = "Name";
    @api otherFieldApiName = "User_Type__c";
    @api searchString = "";
    @api selectedRecordId = "";
    @api parentRecordId;
    @api parentFieldApiName;

    preventClosingOfSerachPanel = false;

    // TaskTo

    @api helpTextTaskTo = "User To";
    @api labelTaskTo = "To";
    @api requiredTaskTo;
    @api selectedIconNameTaskTo = "standard:user";
    @api objectLabelTaskTo = "Task";
    recordsListTaskTo = [];
    recordsListTaskTo = [];
    selectedRecordNameTaskTo;

    @api objectApiNameTaskTo = "User";
    @api fieldApiNameTaskTo = "Name";
    @api otherFieldApiNameTaskTo = "User_Type__c";
    @api searchStringTaskTo = "";
    @api selectedRecordIdTaskTo = "";
    @api parentRecordIdTaskTo;
    @api parentFieldApiNameTaskTo;

    preventClosingOfSerachPanel = false;


    //// var changeOwner
    taskIdToUpdate;
    moveTaskFromUser = {Id : '', Name : ''};
    taskToUser = {Id : '', Name : ''};
    msgReturned='';
    checkMsgReturned = false;
    checkSearchTask = false;
    lstTask = [];
    lstSelectedTasks = [];
    isAllSelected = false;
    checkReadOnly = true;
    isAllowedToChangeOwner = false;

    get methodInput() {
        return {
            objectApiName: this.objectApiName,
            fieldApiName: this.fieldApiName,
            otherFieldApiName: this.otherFieldApiName,
            searchString: this.searchString,
            selectedRecordId: this.selectedRecordId,
            parentRecordId: this.parentRecordId,
            parentFieldApiName: this.parentFieldApiName
        };
    }

    get showRecentRecords() {
        if (!this.recordsList) {
            return false;
        }
        return this.recordsList.length > 0;
    }

    get showRecentRecordsTaskTo() {
        if (!this.recordsListTaskTo) {
            return false;
        }
        return this.recordsListTaskTo.length > 0;
    }

    //getting the default selected record
    connectedCallback() {

        if (this.selectedRecordId) {
            this.fetchSobjectRecords(true);
        }

        isAllowToChangeOwnerListView()
        .then(result => {
            if(result){
                this.isAllowedToChangeOwner = true;
            } else{
                this.isAllowedToChangeOwner = false;

                const event = new ShowToastEvent({
                    title: 'Task',
                    message: 'Your user does not have permission to change Task owner.',
                    variant: 'error'
                });
                this.dispatchEvent(event);

            }
        })
        .catch(error => {

        });


    }

    //call the apex method
    fetchSobjectRecords(loadEvent) {
        fetchRecords({
            inputWrapper: this.methodInput
        }).then(result => {
            if (loadEvent && result) {
                this.selectedRecordName = result[0].mainField;
            } else if (result) {
                this.moveTaskFromUser.Id = result[0].id;
                this.moveTaskFromUser.Name = result[0].mainField;
                this.taskIdToUpdate = result[0].id;
                this.recordsList = JSON.parse(JSON.stringify(result));
            } else {
                this.recordsList = [];
            }
        }).catch(error => {
            console.error(error);
        })
    }

    get isValueSelected() {
        return this.selectedRecordId;
    }

    //handler for calling apex when user change the value in lookup
    handleChange(event) {
        this.searchString = event.target.value;
        this.fetchSobjectRecords(false);
    }

    //handler for clicking outside the selection panel
    handleBlur() {
        this.recordsList = [];
        this.preventClosingOfSerachPanel = false;
    }

    //handle the click inside the search panel to prevent it getting closed
    handleDivClick() {
        this.preventClosingOfSerachPanel = true;
    }

    //handler for deselection of the selected item
    handleCommit() {
        this.selectedRecordId = "";
        this.selectedRecordName = "";
    }

    //handler for selection of records from lookup result list
    handleSelect(event) {
        let selectedRecord = {
            mainField: event.currentTarget.dataset.mainfield,
            subField: event.currentTarget.dataset.subfield,
            id: event.currentTarget.dataset.id
        };
        this.selectedRecordId = selectedRecord.id;
        this.selectedRecordName = selectedRecord.mainField;
        this.recordsList = [];
        // Creates the event
        const selectedEvent = new CustomEvent('valueselected', {
            detail: selectedRecord
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }

    handleSelectTaskTo(event) {
        let selectedRecord = {
            mainField: event.currentTarget.dataset.mainfield,
            subField: event.currentTarget.dataset.subfield,
            id: event.currentTarget.dataset.id
        };
        this.selectedRecordId = selectedRecord.id;
        this.selectedRecordName = selectedRecord.mainField;
        this.recordsList = [];
        // Creates the event
        const selectedEvent = new CustomEvent('valueselected', {
            detail: selectedRecord
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }
    
    //to close the search panel when clicked outside of search input
    handleInputBlur(event) {
        // Debouncing this method: Do not actually invoke the Apex call as long as this function is
        // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
        window.clearTimeout(this.delayTimeout);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.delayTimeout = setTimeout(() => {
            if (!this.preventClosingOfSerachPanel) {
                this.recordsList = [];
            }
            this.preventClosingOfSerachPanel = false;
        }, DELAY);
    }


    // TaskTo

    get methodInputTaskTo() {
        return {
            objectApiName: this.objectApiNameTaskTo,
            fieldApiName: this.fieldApiNameTaskTo,
            otherFieldApiName: this.otherFieldApiNameTaskTo,
            searchString: this.searchStringTaskTo,
            selectedRecordId: this.selectedRecordIdTaskTo,
            parentRecordId: this.parentRecordIdTaskTo,
            parentFieldApiName: this.parentFieldApiNameTaskTo
        };
    }

    get showRecentRecordsTaskTo() {
        if (!this.recordsListTaskTo) {
            return false;
        }
        return this.recordsListTaskTo.length > 0;
    }


    //call the apex method
    fetchSobjectRecordsTaskTo(loadEvent) {
        fetchRecords({
            inputWrapper: this.methodInputTaskTo
        }).then(result => {
            if (loadEvent && result) {
                this.selectedRecordNameTaskTo = result[0].mainField;
            } else if (result) {
                this.recordsListTaskTo = JSON.parse(JSON.stringify(result));
                // this.taskToUser = result[0].ownerId;
                this.taskToUser.Id = result[0].id;
                this.taskToUser.Name = result[0].mainField;
            } else {
                this.recordsListTaskTo = [];
            }
        }).catch(error => {
            console.log(error);
        })
    }

    get isValueSelectedTaskTo() {
        return this.selectedRecordIdTaskTo;
    }

    //handler for calling apex when user change the value in lookup
    handleChangeTaskTo(event) {
        this.searchStringTaskTo = event.target.value;
        this.fetchSobjectRecordsTaskTo(false);
    }

    //handler for clicking outside the selection panel
    handleBlurTaskTo() {
        this.recordsListTaskTo = [];
        this.preventClosingOfSerachPanelTaskTo = false;
    }

    //handle the click inside the search panel to prevent it getting closed
    handleDivClickTaskTo() {
        this.preventClosingOfSerachPanelTaskTo = true;
    }

    //handler for deselection of the selected item
    handleCommitTaskTo() {
        this.selectedRecordIdTaskTo = "";
        this.selectedRecordNameTaskTo = "";
    }

    //handler for selection of records from lookup result list
    handleSelectTaskTo(event) {
        let selectedRecord = {
            mainField: event.currentTarget.dataset.mainfield,
            subField: event.currentTarget.dataset.subfield,
            id: event.currentTarget.dataset.id
        };
        this.selectedRecordIdTaskTo = selectedRecord.id;
        this.selectedRecordNameTaskTo = selectedRecord.mainField;
        this.recordsListTaskTo = [];
        // Creates the event
        const selectedEvent = new CustomEvent('valueselected', {
            detail: selectedRecord
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }
    
    //to close the search panel when clicked outside of search input
    handleInputBlurTaskTo(event) {
        // Debouncing this method: Do not actually invoke the Apex call as long as this function is
        // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
        window.clearTimeout(this.delayTimeout);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.delayTimeout = setTimeout(() => {
            if (!this.preventClosingOfSerachPanelTaskTo) {
                this.recordsListTaskTo = [];
            }
            this.preventClosingOfSerachPanelTaskTo = false;
        }, DELAY);
    }

    //show message
    showNotification() {
        const evt = new ShowToastEvent({
            title: this._title,
            message: this.message,
            variant: this.variant,
        });
        this.dispatchEvent(evt);
    }



    // button change owner
    handleChangeOwner(event){
         // Fixed Review Now Violation : Mahesh
        if(this.taskToUser.Id === '' && this.taskToUser.Name === ''){
            const event = new ShowToastEvent({
                title: 'Task',
                message: 'Please select the new Task owner.',
                variant: 'error'
            });
            this.dispatchEvent(event);
            return;
        }

        if(this.isAllSelected){
            updateChangeTaskOwner({moveTaskFromUser:JSON.stringify(this.moveTaskFromUser), taskToUser:JSON.stringify(this.taskToUser)})
            .then(result => {
                this.msgReturned = result;
                this.checkMsgReturned = true;
                this.checkSearchTask = false;
                this.lstTask = [];
                this.moveTaskFromUser = {Id: '', Name: ''};
                this.taskToUser = {Id: '', Name: ''};

                const event = new ShowToastEvent({
                    title: 'Task',
                    message: result,
                    variant: 'success'
                });
                this.dispatchEvent(event);

                eval("$A.get('e.force:refreshView').fire();");

            })
            .catch(error => {
                
                const event = new ShowToastEvent({
                    title: 'Task',
                    message: error.body.message,
                    variant: 'error'
                });
                this.dispatchEvent(event);
                
                
                console.error(error);
                this.msgReturned = error;
                
                eval("$A.get('e.force:refreshView').fire();");

            });
        } else{
            //
            updateChangeSelectedTaskOwner({taskIds:this.lstSelectedTasks , taskToUser: JSON.stringify(this.taskToUser)})
            .then(result => {
                console.error('result >> ', JSON.stringify(result));
                this.msgReturned = result;
                this.checkMsgReturned = true;
                this.checkSearchTask = false;
                this.lstTask = [];
                this.lstSelectedTasks = [];
                this.taskToUser = {Id: '', Name: ''};

                const event = new ShowToastEvent({
                    title: 'Task',
                    message: result,
                    variant: 'success'
                });
                this.dispatchEvent(event);

                eval("$A.get('e.force:refreshView').fire();");

            })
            .catch(error => {
                console.error('error >> ', JSON.stringify(error));
                
                const event = new ShowToastEvent({
                    title: 'Task',
                    message: error.body.message,
                    variant: 'error'
                });
                this.dispatchEvent(event);


                eval("$A.get('e.force:refreshView').fire();");
            });
        }
    }

    // button search task
    handleSearchTask(event){

        this.lstTask = [];
        this.checkSearchTask = false;
        this.checkReadOnly = true;

        getFromUserTasks({fromUserId: this.moveTaskFromUser.Id})
        .then(result => {
            // Fixed Review Now Violation : Mahesh
            if(result.length === 0){
                
                const event = new ShowToastEvent({
                    title: 'Task',
                    message: 'No Task found to this User.',
                    variant: 'error'
                });
                this.dispatchEvent(event);
                return;
            }
            
            this.lstTask = result;
            this.checkSearchTask = true;
            this.checkReadOnly = false;
        })
        .catch(error => {
            console.error(error);
        });
    }


    // checkbox handler
    handleCheckboxSelect(event) {
        let selectedRows = this.template.querySelectorAll('lightning-input[data-key="firstColumnCheckbox"]');
        let allSelected = true;
        
        selectedRows.forEach(currentItem => {

            if (!currentItem.checked && currentItem.type === 'checkbox') {
                allSelected = false;
                this.isAllSelected = false;
                if(this.lstSelectedTasks.length > 0){
                    if(this.lstSelectedTasks.includes(currentItem.value)){
                        this.lstSelectedTasks.splice(this.lstSelectedTasks.indexOf(currentItem.value),1)
                    }
                }
            } else{
                if(!this.lstSelectedTasks.includes(currentItem.value)){
                    this.lstSelectedTasks.push(currentItem.value);
                }
            }
        });
        let selectedRow = this.template.querySelector('lightning-input[data-key="allCheckbox"]');
        if (allSelected) {
            selectedRow.checked = true;
            this.isAllSelected = true;
        } else {
            selectedRow.checked = false;
        }
    }


        //Select/unselect all rows
        handleAllSelected(event) {
            let selectedRows = this.template.querySelectorAll('lightning-input[data-key="firstColumnCheckbox"]');
            this.isAllSelected = false;
            selectedRows.forEach(row => {
                if (row.type === 'checkbox') { 
                    row.checked = event.target.checked;
                    if(event.target.checked){
                        this.isAllSelected = true;
                    }
                }
            });
        }
        handleSingleCheckboxSelect(event) {
            const boxes = this.template.querySelectorAll('lightning-input[data-key="singleSelectColumnCheckbox"]');
            boxes.forEach(box => box.checked = event.target.name === box.name);
        }
        getAllSelectedRecord() {
            //first column checkbox selected records
            let firstColumnSelectedRecord = [];
            let firstColumnCheckboxRows = this.template.querySelectorAll('lightning-input[data-key="firstColumnCheckbox"]');
            firstColumnCheckboxRows.forEach(row => {
                // Fixed Review Now Violation : Mahesh
                if (row.type === 'checkbox' && row.checked) {
                    firstColumnSelectedRecord.push(row.dataset.id);
                }
            });
            //single selected checkbox record
            let selectedRecord = '';
            let singleColumnCheckbox = this.template.querySelectorAll('lightning-input[data-key="singleSelectColumnCheckbox"]');
            singleColumnCheckbox.forEach(row => {
                // Fixed Review Now Violation : Mahesh
                if (row.type === 'checkbox' && row.checked) {
                    selectedRecord = row.value;
                }
            });
        }
}