import { LightningElement,api } from 'lwc';
import { OmniscriptBaseMixin } from "omnistudio/omniscriptBaseMixin";
import pubsub from 'omnistudio/pubsub';
export default class Ea_AcknowledgementScreenValidation extends OmniscriptBaseMixin(LightningElement) {
    count
    arrayOfCount = []
    totalCount
    allButtonClicked = false
    connectedCallback(){
       
        let countOfHouseholdmemDisplayedRA = this.omniJsonData?.CheckReasonableAccomodationAddedorNot ? this.omniJsonData?.ApplicantAndHouseHoldMemberWithRA.length : 0;
        let countOfHouseholdmemDisplayed = this.omniJsonData?.HouseHoldMemberToDisplay.length;
        this.totalCount = 5*countOfHouseholdmemDisplayed + countOfHouseholdmemDisplayedRA;
        console.log('countOfHouseholdmemDisplayedRA',countOfHouseholdmemDisplayedRA);
        console.log('countOfHouseholdmemDisplayed',countOfHouseholdmemDisplayed);
        console.log('Total Count',this.totalCount);
        try{
            this.registerPubSub();
        }
        catch(e){

        }
       
    }
    registerPubSub(){
        try{
            this.handleEventObj = {
                ShowButton: this.handleEventAction.bind(this)
              };
              pubsub.register('ParentFlexcard', this.handleEventObj);
        }
        catch(e){

        }
    }
    handleEventAction(actionObj,index,event){
        try{
           
            let StoreButtonCounts = []
            StoreButtonCounts.push(actionObj?.ButtonPressed)
            this.arrayOfCount.push(actionObj?.ButtonPressed);
            this.count = this.arrayOfCount.length;
              console.log('Clicked Count',this.count);
            this.allButtonClicked = this.count == this.totalCount ? true : false
            let data={
                //OS accepts only data in object
                NoError: this.allButtonClicked
                // Function to update the object
                }
                this.omniApplyCallResp(data);
            }
            catch(e){

            }
    }
}