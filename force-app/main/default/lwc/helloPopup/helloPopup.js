import { LightningElement } from 'lwc';

export default class HelloPopup extends LightningElement {
    showHello() {
        alert('Hello');
    }
}