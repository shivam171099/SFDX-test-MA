/*------------------------------------------------------------------------------------------------------------------------------
* @NAME         :  EA_PersonDisabilityController
* @DESCRIPTION  :  Class for checking duplicate reasonable accomodations for person disability(DHCD-4516)
* @AUTHOR       :  Anshul Goel
* @DATE         :  02/12/2025
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
 Ashwini                     20/05/2025
------------------------------------------------------------------------------------------------------------------------------
*/
public with sharing class EA_PersonDisabilityController {
    
    /*Filters the reasonable accomodations - Added as part of review now fix:Sunitha*/
    //Updated Method name to follow Camel casing as part of Review now Blocker Violation "Method names should comply with a naming convention."
    public static void filterReasonableAccomodations(List<PersonDisability__c> NewDisabilityList, Map<Id, PersonDisability__c> OldDisabilityMap) {
        try {
            if (NewDisabilityList != null) {
                Set<Id> HouseHoldMemeberSet = new Set<Id>();
                Set<Id> CaseIdSet = new Set<Id>();

                for (PersonDisability__c pd : NewDisabilityList) {
                    HouseHoldMemeberSet.add(pd.HouseholdMember__c);
                    CaseIdSet.add(pd.Case__c);
                }

                // Query existing Disabilities based on Contacts and Cases.
                List<PersonDisability__c> OldReasonableAccomodation = [SELECT Id, EA_ReasonableAccomodationReason__c, HouseholdMember__c
                                                                       FROM PersonDisability__c
                                                                       WHERE HouseholdMember__c IN :HouseHoldMemeberSet AND Case__c IN :CaseIdSet WITH SECURITY_ENFORCED LIMIT 49999];/*SOQL statements should always have a LIMIT defined - Added as part of review now fix:Neha */

                // Map to store existing accommodations by HouseholdMember
                Map<String, Set<String>> ContactIdVsAccomodationReasonSet = new Map<String, Set<String>>();
                for (PersonDisability__c PD : OldReasonableAccomodation) {
                    if (!ContactIdVsAccomodationReasonSet.containsKey(PD.HouseholdMember__c)) {
                        ContactIdVsAccomodationReasonSet.put(PD.HouseholdMember__c, new Set<String>());
                    }
                    List<String> reasons = PD.EA_ReasonableAccomodationReason__c.split(';');
                    ContactIdVsAccomodationReasonSet.get(PD.HouseholdMember__c).addAll(reasons);
                }

                // Check for both insert and update scenarios
                for (PersonDisability__c p : NewDisabilityList) {
                    boolean isReasonChanged = true;
                    Set<String> oldReasonsSet = new Set<String>();
                    if (OldDisabilityMap != null && OldDisabilityMap.containsKey(p.Id)) {
                        PersonDisability__c oldRecord = OldDisabilityMap.get(p.Id);
                        if (oldRecord.EA_ReasonableAccomodationReason__c == p.EA_ReasonableAccomodationReason__c) {
                            isReasonChanged = false;
                        } else {
                            oldReasonsSet.addAll(oldRecord.EA_ReasonableAccomodationReason__c.split(';'));
                        }
                    }

                    if (isReasonChanged && ContactIdVsAccomodationReasonSet.containsKey(p.HouseholdMember__c)) {
                        List<String> selectedValues = p.EA_ReasonableAccomodationReason__c.split(';');
                        Set<String> existingReasons = ContactIdVsAccomodationReasonSet.get(p.HouseholdMember__c);
                        for (String value : selectedValues) {
                            if (existingReasons.contains(value) && !oldReasonsSet.contains(value)) {
                                p.addError(System.Label.EA_ErrorForPersonDisabilityTwiceAdded);/*Add Error should use custom labels- Added By Neha review Now: fix*/
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            /*Replaced system.debug with error logging- Added as part of review now fix:Sunitha*/
            CreateLogMessage.logMessageRecord('filterReasonableAccomodations', 'EA_PersonDisabilityController', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
        }
    }
}