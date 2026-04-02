import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getAvailableRooms from '@salesforce/apex/RoomReferralManagerController.getAvailableRooms';
import getReferredRooms from '@salesforce/apex/RoomReferralManagerController.getReferredRooms';
import reserveRooms from '@salesforce/apex/RoomReferralManagerController.reserveRooms';
import cancelReferral from '@salesforce/apex/RoomReferralManagerController.cancelReferral';
import cancelSelectedRooms from '@salesforce/apex/RoomReferralManagerController.cancelSelectedRooms';
import getRoomsForReferral from '@salesforce/apex/RoomReferralManagerController.getRoomsForReferral';

const REFERRAL_OBJECT_PREFIX = 'a2z'; // Updated to match your Referral__c prefix

// Field API names
const CASE_SHELTER_FIELD = 'EA_Shelter_Name__c';
const ROOM_PROGRAM_FIELD = 'Program__c';
const REFERRAL_PROGRAM_FIELD = 'Program__c';

export default class RoomReferralManager extends LightningElement {
    @api recordId; // Could be Case or Referral Id
    @track isModalOpen = false;
    @track isLoading = false;
    @track availableRooms = [];
    @track referredRooms = [];
    @track selectedRoomIds = [];
    @track selectedReservedRoomIds = [];
    @track message = '';
    @track shelterLocationId = '';
    @track caseId;

    constructor() {
        super();
        // Do not log recordId here; it is not set yet
    }

    connectedCallback() {
        console.log('RoomReferralManager LWC connected. recordId:', this.recordId);
    }

    // Only wire the correct object based on recordId prefix
    get isReferral() {
        return this.recordId && this.recordId.startsWith(REFERRAL_OBJECT_PREFIX);
    }

    @wire(getRecord, { recordId: '$recordId', fields: ['Case.EA_Program__c'] })
    wiredCase({ error, data }) {
        console.log('wiredCase:', { error, data, recordId: this.recordId });
        if (!this.isReferral && data) {
            this.shelterLocationId = data.fields.EA_Program__c.value;
            this.caseId = this.recordId;
        }
    }

    @wire(getRecord, { recordId: '$recordId', fields: ['Referral__c.Program__c', 'Referral__c.BR_Case__c'] })
    wiredReferral({ error, data }) {
        console.log('wiredReferral:', { error, data, recordId: this.recordId });
        if (this.isReferral && data) {
            this.shelterLocationId = data.fields.Program__c.value;
            this.caseId = data.fields.BR_Case__c.value;
        }
    }

    async getShelterLocationId() {
        // Wait for the correct wire to populate shelterLocationId
        let tries = 0;
        while (!this.shelterLocationId && tries < 10) {
            await new Promise(r => setTimeout(r, 100));
            tries++;
        }
    }

    async loadRooms() {
        this.isLoading = true;
        console.log('[loadRooms] Started loading rooms.');
        await this.getShelterLocationId();
        console.log('[loadRooms] shelterLocationId:', this.shelterLocationId);
        if (!this.shelterLocationId) {
            this.availableRooms = [];
            this.message = 'No shelter location found.';
            this.isLoading = false;
            console.log('[loadRooms] No shelter location found. Exiting.');
            return;
        }
        // Fetch available rooms and reserved rooms in parallel, then stop spinner
        console.log('[loadRooms] Fetching available rooms for programId:', this.shelterLocationId);
        const availableRoomsPromise = getAvailableRooms({ programId: this.shelterLocationId })
            .then(result => {
                console.log('[loadRooms] Available rooms result:', result);
                this.availableRooms = result;
                this.selectedRoomIds = [];
            })
            .catch(error => {
                console.error('[loadRooms] Error fetching available rooms:', error);
                this.message = error.body ? error.body.message : error.message;
            });
        let referredRoomsPromise = Promise.resolve();
        if (this.caseId) {
            console.log('[loadRooms] Fetching referred rooms for caseId:', this.caseId);
            referredRoomsPromise = getReferredRooms({ caseId: this.caseId })
                .then(result => {
                    console.log('[loadRooms] Referred rooms result:', result);
                    this.referredRooms = result;
                    this.selectedReservedRoomIds = [];
                })
                .catch(error => {
                    console.error('[loadRooms] Error fetching referred rooms:', error);
                    this.message = error.body ? error.body.message : error.message;
                });
        }
        await Promise.all([availableRoomsPromise, referredRoomsPromise]);
        this.isLoading = false;
        console.log('[loadRooms] Finished loading rooms.');
    }

    openModal = () => {
        this.isModalOpen = true;
        this.loadRooms();
    };

    closeModal = () => {
        this.isModalOpen = false;
        this.selectedRoomIds = [];
        this.selectedReservedRoomIds = [];
        this.message = '';
    };

    // For Available Rooms selection
    handleRoomSelect(event) {
        const roomId = event.target.dataset.id;
        console.log('handleRoomSelect called');
        console.log('Checkbox changed for roomId:', roomId, 'Checked:', event.target.checked);
        if (event.target.checked) {
            if (!this.selectedRoomIds.includes(roomId)) {
                this.selectedRoomIds = [...this.selectedRoomIds, roomId];
            }
        } else {
            this.selectedRoomIds = this.selectedRoomIds.filter(id => id !== roomId);
        }
        console.log('Current selectedRoomIds:', this.selectedRoomIds);
    }
    isRoomSelected(roomId) {
        return this.selectedRoomIds.includes(roomId);
    }

    // For Reserved Rooms selection
    handleReservedRoomSelect(event) {
        const roomId = event.target.dataset.id;
        if (event.target.checked) {
            if (!this.selectedReservedRoomIds.includes(roomId)) {
                this.selectedReservedRoomIds = [...this.selectedReservedRoomIds, roomId];
            }
        } else {
            this.selectedReservedRoomIds = this.selectedReservedRoomIds.filter(id => id !== roomId);
        }
    }
    isReservedRoomSelected(roomId) {
        return this.selectedReservedRoomIds.includes(roomId);
    }

    handleReserveRooms() {
        console.log('handleReserveRooms called'); // <-- Added at the very start
        if (!this.selectedRoomIds.length) {
            this.message = 'Please select at least one room to reserve.';
            return;
        }
        this.isLoading = true;
        console.log('Room IDs being sent to reserveRooms:', this.selectedRoomIds);
        reserveRooms({ caseId: this.caseId, roomIds: this.selectedRoomIds })
            .then(result => {
                this.message = result;
                this.selectedRoomIds = [];
                this.loadRooms();
            })
            .catch(error => {
                this.message = error.body.message;
                this.isLoading = false;
            });
    }

    handleCancelReferral(event) {
        this.isLoading = true;
        const roomReferralId = event.target.dataset.roomReferralId;
        const roomId = event.target.dataset.roomId;
        console.log('Cancel Referral clicked');
        console.log('roomReferralId:', roomReferralId);
        console.log('roomId:', roomId);

        cancelReferral({ roomReferralId, roomId })
            .then(result => {
                this.message = result;
                console.log('CancelReferral result:', result);
                this.loadRooms();
            })
            .catch(error => {
                this.message = error.body.message;
                console.error('CancelReferral error:', error);
                this.isLoading = false;
            });
    }

    handleCancelSelectedRooms() {
        console.log('Selected reserved room IDs:', this.selectedReservedRoomIds);
        if (!this.selectedReservedRoomIds.length) {
            this.message = 'Please select at least one reserved room to cancel.';
            return;
        }
        this.isLoading = true;
        cancelSelectedRooms({ roomIds: this.selectedReservedRoomIds })
            .then(result => {
                this.message = result;
                console.log('CancelSelectedRooms result:', result);
                this.selectedReservedRoomIds = [];
                this.loadRooms();
            })
            .catch(error => {
                this.message = error.body ? error.body.message : error.message;
                console.error('CancelSelectedRooms error:', error);
                this.isLoading = false;
            });
    }

    // New method to load referred rooms directly using the recordId
    loadReferredRooms() {
        console.log('--- loadReferredRooms called ---');
        console.log('Current recordId:', this.recordId);
        if (!this.recordId) {
            this.message = 'No Record Id found. Please use this component on a valid record page.';
            console.error('RoomReferralManager LWC: recordId is undefined!');
            return;
        }
        this.isLoading = true;
        getRoomsForReferral({ referralId: this.recordId })
            .then(result => {
                this.referredRooms = result;
                this.selectedReservedRoomIds = [];
            })
            .catch(error => {
                this.message = error.body.message;
                console.error('Error loading referred rooms:', error);
            })
            .finally(() => {
                this.isLoading = false;
                console.log('--- loadReferredRooms finished ---');
            });
    }

    testClick() {
        console.log('Test button clicked!');
    }
}