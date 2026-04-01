import omniscriptFile from "omnistudio/omniscriptFile";
import template from "./customFileUpload.html"
import { DeleteOSContentDocument } from 'omnistudio/omniscriptRestApi';
export default class customFileUpload extends omniscriptFile{
    deleteFile(evt) {
        const documentId = evt.target.getAttribute('data-id');
        // try to delete the file, is no longer needed
        this.isPageLoading = true;
        DeleteOSContentDocument({ contentDocumentId: documentId })
            .then(_ => {
                this._value = this._value.filter(doc => doc.data !== documentId);
                this.notifyUploadChange(documentId);
            })
            .catch(respErr => {
                window.console.log(respErr);
                //Removing for right now just for SBA - need null check before uncommenting the code. 
                //window.alert(respErr.body.pageErsors[0].message);
            })
            .finally(() => {
                this.isPageLoading = false;
            });
    }
    render()
    {
        return template;
    }
}