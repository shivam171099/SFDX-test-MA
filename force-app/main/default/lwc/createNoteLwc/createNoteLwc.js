import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import createRecord from '@salesforce/apex/EA_FetchUserDetails.createRecord';

// Import Custom Labels
import EA_NewNote_Button from '@salesforce/label/c.EA_NewNote_Button';
import EA_Note_Title from '@salesforce/label/c.EA_Note_Title';
import EA_Close_Button from '@salesforce/label/c.EA_Close_Button';
import EA_Modal_Header from '@salesforce/label/c.EA_Modal_Header';
import EA_User_Guides from '@salesforce/label/c.EA_User_Guides';
import EA_Title_Label from '@salesforce/label/c.EA_Title_Label';
import EA_Content_Label from '@salesforce/label/c.EA_Content_Label';
import EA_Content_Placeholder from '@salesforce/label/c.EA_Content_Placeholder';
import EA_Create_Button from '@salesforce/label/c.EA_Create_Button';
import EA_Cancel from '@salesforce/label/c.EA_Cancel';
import EA_Title_Required from '@salesforce/label/c.EA_Title_Required';
import EA_RecordId_Missing from '@salesforce/label/c.EA_RecordId_Missing';
import EA_Success_Title from '@salesforce/label/c.EA_Success_Title';
import EA_Success_Message from '@salesforce/label/c.EA_Success_Message';
import EA_Error_Title from '@salesforce/label/c.EA_Error_Title';
import EA_Error_Default from '@salesforce/label/c.EA_Error_Default';

export default class CreateNoteLwc extends NavigationMixin(LightningElement) {
	@track note = {
		sobjectType: 'ContentNote',
		Title: '',
		Content: ''
	};
	
	@track showModal = false;
	@track contextRecordId;
	@api recordId; // This will be set automatically if component is on a record page

	// Expose labels to template
	label = {
		EA_NewNote_Button,
		EA_Note_Title,
		EA_Close_Button,
		EA_Modal_Header,
		EA_User_Guides,
		EA_Title_Label,
		EA_Content_Label,
		EA_Content_Placeholder,
		EA_Create_Button,
		EA_Cancel,
		EA_Title_Required,
		EA_RecordId_Missing,
		EA_Success_Title,
		EA_Success_Message,
		EA_Error_Title,
		EA_Error_Default
	};

	connectedCallback() {
		this.doInit();
	}

	doInit() {
		// Get URL parameters to extract ContextId
		const urlParams = new URLSearchParams(window.location.search);
		let contextId = urlParams.get('ContextId');
		
		// If no ContextId in query params, try getting from hash params
		if (!contextId && window.location.hash) {
			const hashParams = window.location.hash.substring(1).split('&');
			for (let i = 0; i < hashParams.length; i++) {
				const param = hashParams[i].split('=');
				if (param[0] === 'ContextId') {
					contextId = decodeURIComponent(param[1]);
					break;
				}
			}
		}
		
		// If still no contextId, try from URL path (for some community page formats)
		if (!contextId) {
			const pathParts = window.location.pathname.split('/');
			for (let j = 0; j < pathParts.length; j++) {
				if (pathParts[j] && pathParts[j].length === 18 && pathParts[j].startsWith('500')) {
					contextId = pathParts[j];
					break;
				}
			}
		}
		
		console.log('Context ID from URL:', contextId);
		this.contextRecordId = contextId;
	}

	openModal() {
		// Show the modal
		this.showModal = true;
	}

	handleTitleChange(event) {
		this.note.Title = event.target.value;
	}

	handleContentChange(event) {
		this.note.Content = event.target.value;
	}

	async create() {
		//getting the candidate information
		const candidate = { ...this.note };
		const recordId = this.recordId || this.contextRecordId;
		
		// Debug logging
		console.log('Candidate object:', JSON.stringify(candidate));
		console.log('Record ID from recordId attr:', this.recordId);
		console.log('Context Record ID from URL:', this.contextRecordId);
		console.log('Final Record ID to use:', recordId);
		
		// Validate required fields
		if(!candidate.Title || candidate.Title.trim() === '') {
			this.showToast(EA_Error_Title, EA_Title_Required, 'error');
			return;
		}
		
		// Validate recordId
		if(!recordId) {
			this.showToast(EA_Error_Title, EA_RecordId_Missing, 'error');
			return;
		}
		
		try {
			//Calling the Apex Function
			await createRecord({
				nt: candidate,
				PrentId: recordId
			});
			
			//Reset Form
			this.note = {
				sobjectType: 'ContentNote',
				Title: '',
				Content: ''
			};
			
			// Hide modal after successful creation
			this.showModal = false;
			
			// Show success message
			this.showToast(EA_Success_Title, EA_Success_Message, 'success');
			
			// Refresh the view to show new note
			//this.refreshView();
			
		} catch (error) {
			let message = EA_Error_Default;
			if (error && error.body && error.body.message) {
				message = error.body.message;
			} else if (error && error.message) {
				message = error.message;
			}
			this.showToast(EA_Error_Title, message, 'error');
		}
	}

	closeModal() {
		// Hide the modal
		this.showModal = false;
		
		// Reset the form when closing
		this.note = {
			sobjectType: 'ContentNote',
			Title: '',
			Content: ''
		};
	}

	showToast(title, message, variant) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant,
		});
		this.dispatchEvent(event);
	}

	refreshView() {
		// Use navigation service to refresh the current page
		this[NavigationMixin.Navigate]({
			type: 'standard__recordPage',
			attributes: {
				recordId: this.recordId || this.contextRecordId,
				actionName: 'view'
			}
		}, true);
	}
}