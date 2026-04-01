import { api } from 'lwc';
import LightingModal from 'lightning/modal';

export default class CustomModal extends LightingModal {
    @api header;
    @api message;

    handleOkay() {
        this.close('okay');
    }
}