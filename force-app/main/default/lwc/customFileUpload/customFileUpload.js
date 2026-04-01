import omniscriptFile from "omnistudio/omniscriptFile";
import template from "./customFileUpload.html"
import { DeleteOSContentDocument } from 'omnistudio/omniscriptRestApi';
export default class customFileUpload extends omniscriptFile{    
    nodeNm = "";
    files = [];
    helpText = false;
    connectedCallback() {                        
        super.connectedCallback();
        if(this._propSetMap.helpText != null){
            this.helpText = true;
        }
        const FileNameParse = JSON.stringify(this._propSetMap.remoteOptions);//Pooja: Modified as part of Review now Rule Variables should be declared with "let" or "const"
        const parsedData = JSON.parse(FileNameParse);
        if(this._propSetMap.remoteOptions.filename) {   
            this.nodeNm = this._propSetMap.remoteOptions.filename + '_Files';
            if(this._jsonData[this.nodeNm]) {  
                //this.files = this.structuredClone(this._jsonData[this.nodeNm]);  
                this.files = this._jsonData[this.nodeNm]
                this._value = this._jsonData[this.nodeNm];
            }  
        }	
    }
    render()
    {        
        return template;
    }
    deleteFile(evt) {
        this._forceJsonToApply = true;
        const documentId = evt.target.getAttribute('data-id');    
        this._value = this._value.filter(doc => doc.data !== documentId);    
        this.notifyUploadChange(documentId);
        this.files = this.files.filter(doc => doc.data !== documentId);  
        if(this.nodeNm) { 
            for (const i = 0; i < this.files.length; i++) {  //Pooja: Modified as part of Review now Rule Variables should be declared with "let" or "const"
                const fileData =  this.files[i];
                if(fileData.data === documentId) {
                    this.files.splice(i,1);
                }
            }
        }        
        this.isPageLoading = true;
        DeleteOSContentDocument({ contentDocumentId: documentId })
            .then(_ => {
                this._value = this._value.filter(doc => doc.data !== documentId);
                this.notifyUploadChange(documentId);
            })
            .catch(respErr => {
                window.console.log(respErr);
            })
            .finally(() => {
                this.isPageLoading = false;
                this._forceJsonToApply = false;                
            });
    }
    render()
    {
        return template;
    }
    
    handleUploadFinished(event) {
        super.handleUploadFinished(event);
        if(this.nodeNm) {
            this._forceJsonToApply = true;
            this.isPageLoading = true;    
            //var fileData = event.detail.files[0];
            let date = new Date();  
            let options = {  month: "numeric",day: "numeric",year: "numeric",   hour: "2-digit", minute: "2-digit"  };  
            // var uploadedFile = {"filename":fileData.name,"deleteLabel":"Delete" + fileData.name,"data":fileData.documentId,"vId":fileData.contentVersionId,"isFileUploaded":false,"UploadedOn":date.toLocaleTimeString("en-us", options)};
            //var uploadedFile = {"filename":this._propSetMap.remoteOptions.filename+'.pdf',"deleteLabel":"Delete" + this._propSetMap.remoteOptions.filename+'.pdf',"data":fileData.documentId,"vId":fileData.contentVersionId,"isFileUploaded":false,"UploadedOn":date.toLocaleTimeString("en-us", options)};
            const fileData = Array.from(event.detail.files);//Pooja: Modified as part of Review now Rule Variables should be declared with "let" or "const"
            const uploadedFile = [];
            fileData.forEach(element => {            
                    uploadedFile.push({
                        "filename": element.name,
                        "deleteLabel": "Delete" + element.name, "data": element.documentId, "vId": element.contentVersionId, "isFileUploaded": false, "UploadedOn": date.toLocaleTimeString("en-us", options)
                    })
            });
            this.files.forEach(element => {
                uploadedFile.push(element);
            })
            this.files = uploadedFile;
            //this.files = [uploadedFile, ...this.files];
            this.isPageLoading = false;
            this._forceJsonToApply = false;
        }   
    }
    get filesPresent(){
        if(this.files.length >0){
        console.log('>>>>>files'+this.files.length)
            return true;
        }else{
            return false;
        }
    }
}