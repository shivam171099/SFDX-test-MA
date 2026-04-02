import { LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'omnistudio/omniscriptBaseMixin';

export default class EASetEmptyTable extends OmniscriptBaseMixin(LightningElement) {
    
    connectedCallback(){


        let omniJsonData = JSON.parse(this.omniJsonDataStr);

        // if(omniJsonData.EA_Relationships_to_Children_in_Household.EA_Adult_Family_Members_Relationships_to_Children != null){
        //     omniJsonData.EA_Relationships_to_Children_in_Household.EA_Adult_Family_Members_Relationships_to_Children = [];
        //     this.omniApplyCallResp(omniJsonData);

        // }
        //this.omniApplyCallResp({"EA_Adult_Family_Members_Relationships_to_Children" :[]});

        // console.log(omniJsonData);

        

        // this.omniUpdateDataJson({"EA_Relationships_to_Children_in_Household":[]});
        // this.omniUpdateDataJson({"EA_Adult_Family_Members_Relationships_to_Children":[]});
        // this.omniUpdateDataJson({"testJSONJS":true});

        // omniJsonData.LanguageCode = 'pt_BR';
        // this.omniUpdateDataJson({"omniJsonData":omniJsonData.LanguageCode});
        
    }

    
}