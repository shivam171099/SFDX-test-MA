import { LightningElement } from 'lwc';

export default class LanguagePrefEvent extends LightningElement {
    connectedCallback(){
        console.log('loaded');
        document.dispatchEvent(new Event('langPref'));
        console.log('after');

    }
}