import {
    LightningElement,
    track
} from 'lwc';
import CustomModal from 'c/customModal';
import {
    NavigationMixin
} from 'lightning/navigation';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import getPickListValueDynamically from '@salesforce/apex/LightningLoginFormController.getPickListValueDynamically';
import eaRegister from '@salesforce/apex/LightningLoginFormController.eaRegister';
import EMAIL_VERIFICATION_MESSAGE from '@salesforce/label/c.EmailSentMsgFromUserRegistration';
import SMS_CONSENT_TEXT from '@salesforce/label/c.SMS_Consent_Text'; // DHC-5311	
import ERR02 from '@salesforce/label/c.ERR02';

export default class EAselfRegistrationForm extends NavigationMixin(LightningElement) {

    emailVerificationMessage = EMAIL_VERIFICATION_MESSAGE;
    smsConsentText = SMS_CONSENT_TEXT; // DHC-5311
    todayDate;
    @track isSubmitted = false;
    @track isClicked = false;
    @track SelectedUserType = '';
    @track toggled = false;
    @track fname = '';
    @track lname = '';
    @track dob = '';
    @track ssn = '';
    @track hasssn = true;
    @track ssnrequired = false;
    @track sssndisable = true;
    @track nossn = false;
    @track nossnrequired = false;
    @track sssndisable = true;
    @track email = '';
    @track reemail = '';
    @track phno = '';
    @track ctryCode = '1'
    @track rephno = '';
    @track rectryCode = '1'
    @track plng = '';
    @track plOptions = [];
    @track plOptionsLL = [];
    @track aoOptions = [];
    @track raOptions = [];
    @track owOptions = [];
    @track smsConsentOptions = []; // DHC-5311 
    @track ibOptions = [{
            label: 'Individual - If your W9 indicates you are an individual and you are seeking payment to your individual name (first name, last name), please select this registration option.',
            value: 'Individual'
        },
        {
            label: 'Business - If your W9 indicates you are a company and you are seeking payment to your company name, please select this registration option.',
            value: 'Business'
        }
    ];

    @track relapp = '';
    @track advorg = '';
    @track orgdwrk = '';
    @track indnBs = '';
    @track emailerrorMessage = ''
    @track reemailerrorMessage = '';
    @track doberrorMessage = '';
    @track phnoerrorMessage = '';
    @track rephnoerrorMessage = '';
    @track ssnerrorMessage = '';
    @track fnameerrorMessage = '';
    @track lnameerrorMessage = '';
    @track ctryCodeerrorMessage = '';
    @track rectryCodeerrorMessage = '';
    @track isDOBSSNShow = false;
    @track isRTAShow = false;
    @track isOrgdouWorkShow = false;
    @track isIndorBsnsShow = false;
    @track isPhoneShow = false;
    @track smsConsent = ''; // DHC-5311
    @track recaptchaResponse = '';
    @track recaptchaRendered = false;
    @track showMeOrFamContent = false;
    @track showHelpSomeoneElseContent = false;
    @track showOwnManagePropertyContent = false;
    @track showNewForm = false;
    // Removed is model open Property : DHC-5155



    scrollTarget = '';


    connectedCallback() {
        this.todayDate = this.getTodayDateString();
        document.addEventListener('grecaptchaVerified', (e) => {
            this.recaptchaResponse = e.detail.response;
            this.isSubmitted = true;
        });

        document.addEventListener('grecaptchaExpired', () => {
            this.recaptchaResponse = 'Expired';
            this.isSubmitted = false;
        });
        this.fetchPicklistValues('Contact', 'Preferred_Language__c', 'plOptions');
        this.fetchPicklistValues('Contact', 'Preferred_Language__c', 'plOptionsLL');
        this.fetchPicklistValues('Contact', 'EA_RelationToApplicant__c', 'raOptions');
        this.fetchPicklistValues('Contact', 'EA_AdvocateOrganization__c', 'aoOptions');
        //this.fetchPicklistValues('Contact', 'Do_you_operate_as_an_Individual_or_Busin__c', 'ibOptions');
        this.fetchPicklistValues('Account', 'WhichOrganizationDoYouWorkFor__c', 'owOptions');
        // DHC-5311 - Fetch SMS consent options dynamically from picklist
        this.fetchPicklistValues('Contact', 'Consent_to_receiving_text_messages__c', 'smsConsentOptions');

    }

    renderedCallback() {
        if (!this.recaptchaRendered) {
            const recaptchaElement = this.template.querySelector('[data-name="recaptchaCheckbox"]');
            if (recaptchaElement) {
                document.dispatchEvent(new CustomEvent('grecaptchaRender', {
                    detail: {
                        element: recaptchaElement
                    }
                }));
                this.recaptchaRendered = true;
            }
        }
        if (this.scrollTarget) {
            const element = this.template.querySelector(`[data-name='${this.scrollTarget}']`);
            if (element) {
                element.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
                this.scrollTarget = '';
            }
        }
    }


    disconnectedCallback() {
        document.removeEventListener('grecaptchaVerified', (e) => {
            this.recaptchaResponse = e.detail.response;
            this.isSubmitted = true;
        });

        document.removeEventListener('grecaptchaExpired', () => {
            this.recaptchaResponse = 'Expired';
            this.isSubmitted = false;
        });
    }

    fetchPicklistValues(objectApiName, fieldApiName, stateProperty) {
        getPickListValueDynamically({
                customObjInfo: objectApiName,
                selectPicklistApi: fieldApiName
            })
            .then(result => {
                this[stateProperty] = Object.keys(result).map(key => ({
                    label: key,
                    value: result[key],
                    checked: false
                }));
            })
            .catch(error => {
                console.error(`Error fetching ${fieldApiName} picklist values: `, error);
            });
    }

    get checkedOptions() {
        return this.ibOptions.map(option => ({
            ...option,
            checked: this.indnBs === option.value
        }));
    }

    get meOrFamIcon() {
        return this.showMeOrFamContent ? '-' : '+';
    }

    get hlpsmnelseIcon() {
        return this.showHelpSomeoneElseContent ? '-' : '+';
    }

    get ownmgeprptyIcon() {
        return this.showOwnManagePropertyContent ? '-' : '+';
    }

    get recaptchaNsubmit() {
        return this.showNewForm;
    }

    get displayplOptions() {
        return (this.SelectedUserType === 'Landlord/Owner' || this.SelectedUserType === 'Property Manager' || this.SelectedUserType === 'Landlord Advocate') ? this.plOptionsLL : this.plOptions;
    }

    toggleAccordion(event) {
        const target = event.currentTarget;
        const sectionName = target.dataset.name;
        this.toggled = !this.toggled;
        switch (sectionName) {
            case 'meorfam':
                this.showMeOrFamContent = !this.showMeOrFamContent;
                if (this.showMeOrFamContent) {
                    if (this.recaptchaResponse) {
                        this.isSubmitted = true;
                    } else {
                        this.recaptchaRendered = false;
                        this.isSubmitted = false;
                    }
                    this.showHelpSomeoneElseContent = false;
                    this.showOwnManagePropertyContent = false;
                    this.showNewForm = true;
                    this.isRTAShow = false;
                    this.isIndorBsnsShow = false;
                    this.isDOBSSNShow = true;
                    this.isPhoneShow = true;
                    this.isOrgdouWorkShow = false;
                    this.scrollTarget = 'newForm';
                    this.SelectedUserType = 'Tenant';
                } else {
                    this.showNewForm = false;
                }
                break;
            case 'hlpsmnelse':
                this.showHelpSomeoneElseContent = !this.showHelpSomeoneElseContent;
                this.showMeOrFamContent = false;
                this.showOwnManagePropertyContent = false;
                this.recaptchaResponse = '';
                if (this.showHelpSomeoneElseContent) {
                    this.showNewForm = false;
                    this.isRTAShow = false;
                    this.isDOBSSNShow = false;
                    this.isPhoneShow = false;
                } else {
                    this.showNewForm = false;
                }
                break;
            case 'ownmgeprpty':
                this.showOwnManagePropertyContent = !this.showOwnManagePropertyContent;
                this.showMeOrFamContent = false;
                this.showHelpSomeoneElseContent = false;
                this.recaptchaResponse = '';
                if (this.showOwnManagePropertyContent) {
                    this.showNewForm = false;
                    this.isRTAShow = false;
                    this.isDOBSSNShow = false;
                    this.isPhoneShow = false;
                } else {
                    this.showNewForm = false;
                }
                break;
            default:
                break;
        }
    }

    toggleButton(event) {
        const target = event.currentTarget;
        const formName = target.dataset.name;
        this.showNewForm = false;
        if (formName === 'reofs') {
            this.showNewForm = !this.showNewForm;
            if (this.showNewForm) {
                this.isRTAShow = true;
                this.isPhoneShow = true;
                this.isOrgdouWorkShow = false;
                this.isIndorBsnsShow = false;
                this.isDOBSSNShow = false;
                this.SelectedUserType = 'Tenant Advocate';
                this.scrollTarget = 'newForm';
                if (this.recaptchaResponse) {
                    this.isSubmitted = true;
                } else {
                    this.recaptchaRendered = false
                    this.isSubmitted = false;
                }
            }
        } else if (formName === 'sor') {
            this.showNewForm = !this.showNewForm;
            if (this.showNewForm) {
                this.isRTAShow = false;
                this.isPhoneShow = false;
                this.isOrgdouWorkShow = false;
                this.isIndorBsnsShow = false;
                this.isDOBSSNShow = false;
                this.SelectedUserType = 'Landlord Advocate';
                this.scrollTarget = 'newForm';
                this.scrollTarget = 'newForm';
                this.plOptionsLL = this.plOptionsLL.filter(option => option.value !== 'pt_BR');
                if (this.recaptchaResponse) {
                    this.isSubmitted = true;
                } else {
                    this.recaptchaRendered = false
                    this.isSubmitted = false;
                }
            }
        } else if (formName === 'sohb') {
            this.showNewForm = !this.showNewForm;
            if (this.showNewForm) {
                this.isRTAShow = false;
                this.isPhoneShow = false;
                this.isOrgdouWorkShow = true;
                this.isIndorBsnsShow = false;
                this.isDOBSSNShow = false;
                this.SelectedUserType = 'EA Shelter Provider/EA Diversion Worker';
                this.scrollTarget = 'newForm';
                if (this.recaptchaResponse) {
                    this.isSubmitted = true;
                } else {
                    this.recaptchaRendered = false
                    this.isSubmitted = false;
                }
            }
        } else if (formName === 'por') {
            this.showNewForm = !this.showNewForm;
            if (this.showNewForm) {
                this.isRTAShow = false;
                this.isPhoneShow = false;
                this.isOrgdouWorkShow = false;
                this.isIndorBsnsShow = true;
                this.isDOBSSNShow = false;
                this.SelectedUserType = 'Landlord/Owner';
                this.scrollTarget = 'newForm';
                this.plOptionsLL = this.plOptionsLL.filter(option => option.value !== 'pt_BR');
                if (this.recaptchaResponse) {
                    this.isSubmitted = true;
                } else {
                    this.recaptchaRendered = false
                    this.isSubmitted = false;
                }
            }
        } else if (formName === 'mpr') {
            this.showNewForm = !this.showNewForm;
            if (this.showNewForm) {
                this.isRTAShow = false;
                this.isPhoneShow = false;
                this.isOrgdouWorkShow = false;
                this.isIndorBsnsShow = true;
                this.isDOBSSNShow = false;
                this.SelectedUserType = 'Property Manager';
                this.scrollTarget = 'newForm';
                this.plOptionsLL = this.plOptionsLL.filter(option => option.value !== 'pt_BR');
                if (this.recaptchaResponse) {
                    this.isSubmitted = true;
                } else {
                    this.recaptchaRendered = false
                    this.isSubmitted = false;
                }
            }
        }
    }


    get intSSNRequired() {
        let require = false;
        if (this.hasssn && !this.ssn) {
            require = true;
        } else if (!this.hasssn && !this.ssn) {
            require = false;
        } else if (this.hasssn && this.ssn) {
            require = true;
        }
        return require
    }

    get intSSNDisabled() {
        let disable = false;
        if (this.hasssn && !this.ssn) {
            disable = false;
        } else if (!this.hasssn && !this.ssn) {
            disable = true;
        } else if (this.hasssn && this.ssn) {
            disable = false;
        }
        return disable
    }

    get intNoSSNRequired() {
        let require = false;
        if (this.hasssn && !this.ssn) {
            require = false;
        } else if (!this.hasssn && !this.ssn) {
            require = true;
        } else if (this.hasssn && this.ssn) {
            require = false;
        }
        return require
    }

    get intNoSSNDisabled() {
        let disable = false;
        if (this.hasssn && !this.ssn) {
            disable = false;
        } else if (!this.hasssn && !this.ssn) {
            disable = false;
        } else if (this.hasssn && this.ssn) {
            disable = true;
        }
        return disable
    }

    get aoOptionsDisplay() {
        return (this.relapp === 'Advocate') ? true : false;
    }

    get chkSubmitted() {
        return !this.isSubmitted && !this.isClicked;
    }

    getTodayDateString() {
        const today = new Date();
        const yyyy = today.getFullYear();
        const mm = String(today.getMonth() + 1).padStart(2, '0'); // Months are zero-based
        const dd = String(today.getDate()).padStart(2, '0');
        return `${yyyy}-${mm}-${dd}`;
    }


    handleInputChange(event) {
        const field = event.target.name;
        if (this.showNewForm) {
            if (field === 'fname') {
                const fname = event.target.value;
                const fnamePattern = /^[a-zA-Z.'\s\-]*$/;
                if (fname) {
                    if (fnamePattern.test(fname)) {
                        this.fname = fname;
                        this.fnameerrorMessage = ''
                    } else {
                        this.fnameerrorMessage = "First Name must contain only alphabetic characters and/or hyphens ( - ), apostrophes('), periods(.) and spaces (' ')";
                    }
                }
            } else if (field === 'lname') {
                const lname = event.target.value;
                const lnamePattern = /^[a-zA-Z.'\s\-]*$/;
                if (lname) {
                    if (lnamePattern.test(lname)) {
                        this.lname = lname;
                        this.lnameerrorMessage = ''
                    } else {
                        this.lnameerrorMessage = "Last Name must contain only alphabetic characters and/or hyphens ( - ), apostrophes('), periods(.) and spaces (' ')";
                    }
                }
            } else if (field === 'dob') {
                const dob = event.target.value;
                const selectedDate = new Date(dob);
                const today = new Date();
                const minAgeDate = new Date(today.getFullYear() - 16, today.getMonth(), today.getDate()); //16 years
                if (dob) {
                    if (selectedDate > today) {
                        this.doberrorMessage = "Date of birth cannot be a future date.";
                    } else if (selectedDate > minAgeDate) {
                        this.doberrorMessage = "Date of birth must be at least 16 years old.";
                    } else {
                        this.dob = dob;
                        this.doberrorMessage = '';
                    }
                }
            } else if (field === 'nossn') {
                this.nossn = event.target.checked;
                if (this.nossn) {
                    this.ssn = '';
                    this.hasssn = false;
                    this.ssnerrorMessage = ''
                    const ssnInput = this.template.querySelector('[data-id="ssn-input"]');
                    ssnInput.value = '';
                } else {
                    this.ssn = '';
                    this.hasssn = true;
                    this.ssnerrorMessage = ''
                }
            } else if (field === 'ssn') {
                const ssn = event.target.value;
                const ssnPattern = /^\d{9}$/;
                const regSSNValidation = /^(000000000|111111111|222222222|333333333|333333333|444444444|555555555|666666666|777777777|888888888|999999999|123456789|000123456)$/; //Pooja: Modified as part of Review now Rule Variables should be declared with "let" or "const"
                if (ssn) {
                    if (ssnPattern.test(ssn) && !regSSNValidation.test(ssn)) {
                        this.ssn = ssn;
                        this.hasssn = true;
                        this.nossn = false;
                        this.ssnerrorMessage = ''
                    } else {
                        this.ssnerrorMessage = ERR02;
                    }
                } else {
                    this.hasssn = true;
                    this.ssn = ''
                    this.ssnerrorMessage = ''
                }
            } else if (field === 'email') {
                const email = event.target.value;
                const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
                if (email) {
                    if (emailPattern.test(email)) {
                        this.email = email;
                        this.emailerrorMessage = '';
                    } else {
                        this.emailerrorMessage = 'Please enter valid email address';
                    }
                }
            } else if (field === 'reemail') {
                const reemail = event.target.value;
                const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
                if (reemail) {
                    if (emailPattern.test(reemail)) {
                        this.reemail = reemail;
                        this.reemailerrorMessage = '';
                    } else {
                        this.reemailerrorMessage = 'Please enter valid email address';
                    }
                }
            } else if (field === 'ctryCode') {
                const ctryCode = event.target.value;
                const ctryCodePattern = /^\d{1,3}$/;
                if (ctryCode) {
                    if (ctryCodePattern.test(ctryCode)) {
                        this.ctryCode = ctryCode;
                        this.ctryCodeerrorMessage = ''
                    } else {
                        this.ctryCodeerrorMessage = 'Only numbers can be entered';
                    }
                }
            } else if (field === 'phno') {
                const phno = event.target.value;
                const phonePattern = /^\d+$/;
                if (phno) {
                    if (phonePattern.test(phno)) {
                        this.phno = phno;
                        this.phnoerrorMessage = ''
                    } else {
                        this.phnoerrorMessage = 'Only numbers can be entered';
                    }
                }
            } else if (field === 'rectryCode') {
                const rectryCode = event.target.value;
                const rectryCodePattern = /^\d{1,3}$/;
                if (rectryCode) {
                    if (rectryCodePattern.test(rectryCode)) {
                        this.rectryCode = rectryCode;
                        this.rectryCodeerrorMessage = ''
                    } else {
                        this.rectryCodeerrorMessage = 'Only numbers can be entered';
                    }
                }
            } else if (field === 'rephno') {
                const rephno = event.target.value;
                const rephonePattern = /^\d+$/;
                if (rephno) {
                    if (rephonePattern.test(rephno)) {
                        this.rephno = rephno;
                        this.rephnoerrorMessage = ''
                    } else {
                        this.rephnoerrorMessage = 'Only numbers can be entered';
                    }
                }
            } else if (field === 'smsConsent') {
                // Modified as Part of DHC-5311
                this.smsConsent = event.target.value;
                this.smsConsentOptions = this.smsConsentOptions.map(option => ({
                    ...option,
                    checked: option.value === event.target.value
                }));
            } else {
                this[field] = event.target.value;
            }
        }
    }


    isValid() {
        let isValid = true;
        this.isClicked = true;
        const fnameInput = this.template.querySelector('[data-id="fname-input"]');
        this.fname = fnameInput.value;
        if (!this.fname) {
            fnameInput.setCustomValidity('First name field is required.');
            isValid = false;
        } else {
            fnameInput.setCustomValidity('');
        }
        fnameInput.reportValidity();

        const lnameInput = this.template.querySelector('[data-id="lname-input"]');
        this.lname = lnameInput.value;
        if (!this.lname) {
            lnameInput.setCustomValidity('Last name field is required.');
            isValid = false;
        } else {
            lnameInput.setCustomValidity('');
        }
        lnameInput.reportValidity();

        if (this.isDOBSSNShow) {
            const dobInput = this.template.querySelector('[data-id="dob-input"]');
            this.dob = dobInput.value;
            if (!this.dob) {
                dobInput.setCustomValidity('Date of birth is required.');
                isValid = false;
            } else {
                dobInput.setCustomValidity('');
            }
            dobInput.reportValidity();

            const ssnInput = this.template.querySelector('[data-id="ssn-input"]');
            this.ssn = ssnInput.value;
            if ((!this.ssn && !this.nossn) || (this.ssnerrorMessage == ERR02)) {
                ssnInput.setCustomValidity('Social Security Number (SSN) is required.');
                isValid = false;
            } else {
                ssnInput.setCustomValidity('');
            }
            ssnInput.reportValidity();

        }

        const emailInput = this.template.querySelector('[data-id="email-input"]');
        this.email = emailInput.value;
        if (!this.email) {
            emailInput.setCustomValidity('Email is required.');
            isValid = false;
        } else {
            emailInput.setCustomValidity('');
        }
        emailInput.reportValidity();

        const reemailInput = this.template.querySelector('[data-id="reemail-input"]');
        this.reemail = reemailInput.value;
        if (!this.reemail) {
            reemailInput.setCustomValidity('Re-email is required.');
            isValid = false;
        } else if (this.reemail !== this.email) {
            reemailInput.setCustomValidity('Emails must match.');
            isValid = false;
        } else {
            reemailInput.setCustomValidity('');
        }
        reemailInput.reportValidity();

        const plngInput = this.template.querySelector('[data-id="plng-input"]');
        this.plng = plngInput.value;
        if (!this.plng) {
            plngInput.setCustomValidity('Preferred Language is required.');
            isValid = false;
        } else {
            plngInput.setCustomValidity('');
        }
        plngInput.reportValidity();

        if (this.isPhoneShow) {
            const ctryCodeInput = this.template.querySelector('[data-id="ctryCode-input"]');
            this.ctryCode = ctryCodeInput.value;
            if (!this.ctryCode) {
                ctryCodeInput.setCustomValidity('Country code is required');
                isValid = false;
            } else {
                ctryCodeInput.setCustomValidity('');
            }
            ctryCodeInput.reportValidity();

            const phnoInput = this.template.querySelector('[data-id="phno-input"]');
            this.phno = phnoInput.value;
            if (!this.phno) {
                phnoInput.setCustomValidity('Phone number is required');
                isValid = false;
            } else {
                phnoInput.setCustomValidity('');
            }
            phnoInput.reportValidity();

            const rectryCodeInput = this.template.querySelector('[data-id="rectryCode-input"]');
            this.rectryCode = rectryCodeInput.value;
            if (!this.rectryCode) {
                rectryCodeInput.setCustomValidity('Re-country code is required');
                isValid = false;
            } else if (this.rectryCode !== this.ctryCode) {
                rectryCodeInput.setCustomValidity('Country Codes must match.');
                isValid = false;
            } else {
                rectryCodeInput.setCustomValidity('');
            }
            rectryCodeInput.reportValidity();


            const rephnoInput = this.template.querySelector('[data-id="rephno-input"]');
            this.rephno = rephnoInput.value;
            if (!this.rephno) {
                rephnoInput.setCustomValidity('Re-phone number is required');
                isValid = false;
            } else if (this.rephno !== this.phno) {
                rephnoInput.setCustomValidity('Phone numbers must match.');
                isValid = false;
            } else {
                rephnoInput.setCustomValidity('');
            }
            rephnoInput.reportValidity();

            // Modified as part of DHC-5311 - SMS Consent validation (following same pattern as Individual/Business radio)
            const smsConsentGroup = this.template.querySelector('div[data-name="smsConsent-radio-group"]');
            const smsConsentSelected = this.template.querySelector('input[name="smsConsent"]:checked');
            if (!smsConsentSelected) {
                this.showError(smsConsentGroup, 'SMS consent selection is required.');
                isValid = false;
            } else {
                this.clearError(smsConsentGroup);
            }
        }


        if (this.isRTAShow) {
            const relappInput = this.template.querySelector('[data-id="relapp-input"]');
            this.relapp = relappInput.value;
            this.SelectedUserType = 'Tenant Advocate'
            if (!this.relapp) {
                relappInput.setCustomValidity('Relation to Applicant is required.');
                isValid = false;
            } else {
                relappInput.setCustomValidity('');
            }
            relappInput.reportValidity();
        }

        if (this.relapp === 'Advocate') {
            const advorgInput = this.template.querySelector('[data-id="advorg-input"]');
            this.advorg = advorgInput.value;
            if (!this.advorg) {
                advorgInput.setCustomValidity('Advocate Organization is required.');
                isValid = false;
            } else {
                advorgInput.setCustomValidity('');
            }
            advorgInput.reportValidity();
        }

        if (this.isOrgdouWorkShow) {
            const orgdwrkInput = this.template.querySelector('[data-id="orgdwrk-input"]');
            this.orgdwrk = orgdwrkInput.value;
            if (!this.orgdwrk) {
                orgdwrkInput.setCustomValidity('Which organization do you work for? is required.');
                isValid = false;
            } else {
                orgdwrkInput.setCustomValidity('');
            }
            orgdwrkInput.reportValidity();
        }
        if (this.isIndorBsnsShow) {
            const radioGroup = this.template.querySelector('div[data-name="indnBs-radio-group"]');
            const selected = radioGroup.querySelector('input[type="radio"]:checked');
            if (!selected) {
                this.showError(radioGroup, 'Do you operate as an Individual or Business is required.');
                isValid = false;
            } else {
                this.clearError(radioGroup);
            }
        }

        return isValid;
    }

    showError(element, message) {
        const error = document.createElement('div');
        error.className = 'slds-form-element__help';
        error.textContent = message;
        error.style.color = 'red';
        element.appendChild(error);
    }

    clearError(element) {
        const error = element.querySelector('.slds-form-element__help');
        if (error) {
            element.removeChild(error);
        }
    }

    async handleSubmitClick() {
        if (this.isValid()) {
            //this.isClicked = true;
            const contact = {
                FirstName: this.fname,
                LastName: this.lname,
                ...(this.isDOBSSNShow && {
                    Birthdate: this.dob
                }),
                ...(this.isDOBSSNShow && {
                    EA_ssn__c: this.ssn
                }),
                ...(this.isDOBSSNShow && {
                    SSN__c: this.ssn
                }),
                ...(this.isDOBSSNShow && {
                    Do_Not_Have_SSN__c: this.nossn
                }),
                Email: this.email,
                ...(this.phno && {
                    Phone: this.phno
                }),
                Preferred_Language__c: this.plng,
                ...(this.isRTAShow && {
                    EA_RelationToApplicant__c: this.relapp
                }),
                ...(this.isRTAShow && {
                    EA_AdvocateOrganization__c: this.advorg
                }),
                ...(this.isIndorBsnsShow && {
                    Do_you_operate_as_an_Individual_or_Busin__c: this.indnBs
                }),
                IsPrimary__c: true,
                Is_Active__c: true,
                Contact_Type__c: this.SelectedUserType === 'Tenant' ? 'Household' : this.SelectedUserType === 'Landlord Advocate' ? 'Landlord Advocate' : this.SelectedUserType === 'Landlord' ? 'Owner' : this.SelectedUserType === 'Property Manager' ? 'Property Manager' : '',
                 ...(this.ctryCode && {
                     EA_CountryCode__c : this.ctryCode
                }),
                //  DHC-5311 - Map SMS consent radio button value to backend field
                ...(this.smsConsent && {
                    Consent_to_receiving_text_messages__c: this.smsConsent
                })
            };


            const account = {
                Name: `${this.fname} ${this.lname}'s Account`,
                Type: (this.SelectedUserType === 'Tenant' || this.SelectedUserType === 'Tenant Advocate') ? 'Renter' : this.SelectedUserType === 'EA Shelter Provider/EA Diversion Worker' ? 'Assessor' : 'Lessor',
                ...(this.isOrgdouWorkShow && {
                    WhichOrganizationDoYouWorkFor__c: this.orgdwrk
                }),
            };


            const user = {
                Username: this.email,
                Email: this.email,
                LastName: this.lname,
                FirstName: this.fname,
                Alias: this.lname.length > 8 ? this.lname.substring(0, 8) : this.lname.substring(0, 2),
                TimeZoneSidKey: 'America/New_York',
                LocaleSidKey: 'en_US',
                EmailEncodingKey: 'ISO-8859-1',
                User_Type__c: this.SelectedUserType,
                LanguageLocaleKey: this.plng === 'Kriolu (Cape Verdean Creole)' ? 'en_US' : this.plng,
                Language__c: this.plng,
                ...(this.isIndorBsnsShow && {
                    Operate_Type__c: this.indnBs
                }),
            };

            console.log(JSON.stringify(account), 'account');

            console.log(JSON.stringify(contact), 'contact');

            console.log(JSON.stringify(user), 'user');

            eaRegister({
                    account,
                    contact,
                    user,
                    recaptchaResponse: this.recaptchaResponse
                })
                .then(async result => {
                    console.log(result, 'result');
                    if (result === this.emailVerificationMessage) {
                        this.navigateToHome();
                        const modalResult = await CustomModal.open({
                            header: 'Success',
                            message: result,
                        });
                    } else {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Error creating user record',
                                message: result,
                                variant: 'error',
                            }),
                        );
                    }
                })
                .catch(error => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error creating user record',
                            message: error.body.message,
                            variant: 'error',
                        }),
                    );
                    console.error('Error creating contact: ', error.body.message);
                });
        }
    }


    navigateToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: 'home'
            }
        })
    }

    validateRadioGroup() {
        const radioGroup = this.template.querySelector('div[data-name="indnBs-radio-group"]');
        const selected = radioGroup.querySelector('input[type="radio"]:checked');
        return !!selected; // Returns true if an option is selected, false otherwise
    }
// Removed Model Open and Close Method and added logic to redirect on link : DHC-5155 
    handleAdvocateRedirect() {
        window.open('https://www.mass.gov/how-to/review-eligibility-apply-for-emergency-assistance-ea-family-shelter', '_blank');
    }
    
    // handleFocus(){
    //     console.log('inside handleFocus>>');
    //     const picklistSelected = this.template.querySelector('.language-picklist');
    //     picklistSelected.classList.add('background-color');
    // }

}