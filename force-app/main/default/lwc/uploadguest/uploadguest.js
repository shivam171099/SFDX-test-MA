import omniscriptFile from "omnistudio/omniscriptFile";
import template from "./uploadguest.html";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
import { LightningElement, api, wire, track } from "lwc";
import { DeleteOSContentDocument } from "omnistudio/omniscriptRestApi";

export default class uploadguest extends OmniscriptBaseMixin(LightningElement) {
  @api caseNumber;
  @api fileprefix;
  guestCaseId;
  isGuestCaseId;
  nodeNm = "";
  files = [];

  connectedCallback() {
    if (this.omniJsonData !== null && this.omniJsonData !== undefined) {  // Added Review Rule "!==" should be used instead of "!="
      let jsonData = JSON.parse(JSON.stringify(this.omniJsonData));
      this.guestCaseId = jsonData.caseNumber + "-" + this.fileprefix;
    }
  }
  render() {
    return template;
  }

  deleteFile(evt) {
    const documentId = evt.target.getAttribute("data-id");
    this.notifyUploadChange(documentId);
    this.files = this.files.filter((doc) => doc.data !== documentId);
    for (let i = 0; i < this.files.length; i++) {
      let fileData = this.files[i];
      if (fileData.data === documentId) {
        this.files.splice(i, 1);
      }
    }
    this.isPageLoading = true;
    DeleteOSContentDocument({ contentDocumentId: documentId })
      .then((_) => {
        this.notifyUploadChange(documentId);
      })
      .catch((respErr) => {
        window.console.log(respErr);
      })
      .finally(() => {
        this.isPageLoading = false;
        this._forceJsonToApply = false;
      });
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
  }
}