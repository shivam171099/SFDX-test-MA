import omniscriptFile from "omnistudio/omniscriptFile";
import template from "./anonymousFileUpload.html";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
import { LightningElement, api, wire, track } from "lwc";
import { DeleteOSContentDocument } from "omnistudio/omniscriptRestApi";
export default class anonymousFileUpload extends OmniscriptBaseMixin(
  LightningElement
) {
  guestCaseId;
  isReq = true;
  @api fileDocName;
  @api isRequired;
  @api fileprefix;
  isFileUploaded = true;
  nodeNm = "";
  files = [];
  _showValidation = true;
  connectedCallback() {
    if (this.omniJsonData !== null && this.omniJsonData !== undefined) { // Added Review Rule "!==" should be used instead of "!="
      let jsonData = JSON.parse(JSON.stringify(this.omniJsonData));
      this.guestCaseId =
        jsonData.DRId_Anonymous_Case__c + "-" + this.fileprefix;
      if (this.fileprefix === "OtherDocuments") {      //Added Review Rule"===" should be used instead of "=="
        this.isReq = false;
        this._showValidation = false;
      }
    }
  }
  render() {
    return template;
  }

  //deleteFile(evt) {}
  get acceptedFormats() {
    return [
      ".pdf",
      ".png",
      ".bmp",
      ".jpeg",
      ".jpg",
      ".png",
      ".pdf",
      ".rtf",
      ".gif",
      ".heic"
    ];
  }

  handleUploadFinished(event) {
    this.isPageLoading = true;
    let date = new Date();
    let options = {
      month: "numeric",
      day: "numeric",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit"
    };
    let fileData = Array.from(event.detail.files);
    let uploadedFile = [];
    fileData.forEach((element) => {
      uploadedFile.push({
        filename: element.name,
        deleteLabel: "Delete" + element.name,
        data: element.contentVersionId,
        vId: element.contentVersionId,
        isFileUploaded: false,
        UploadedOn: date.toLocaleTimeString("en-us", options)
      });
    });
    this.files.forEach((element) => {
      uploadedFile.push(element);
    });
    this.files = uploadedFile;
    this.isPageLoading = false;
    const uploadedFiles = event.detail.files;
    let noOfFiles = uploadedFiles.length;
    if (noOfFiles > 0) {
      this._showValidation = false;
    }
    this.omniValidate();
  }

  @api checkValidity() {
    if (this.isReq) {
      if (this.files.length > 0) {
        return true;
      } else {
        return false;
      }
    }
  }
}