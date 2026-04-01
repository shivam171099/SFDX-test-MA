/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_TranslatorTest
* @DESCRIPTION  :  Test Class for EA_Translator
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  09/27/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Muskan                      10/01/2024                  	Reason For Termination
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_TranslatorTest {
 @isTest
    static void testGetDenialReasonTranslations() {
  
            EA_Translator ts = new EA_Translator();
            ts.denialReason = 'You did not complete required verifications within 30 days of EA presumptive placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency) & relationship. 760 CMR 67.03(3).;You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. 760 CMR 67.02(11).;You received Emergency Assistance benefits, completed a 12 month HomeBASE rental assistance term, or refused an EA placement within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months. 760 CMR 65.03(4)(a).;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You are attempting to apply from a location inconsistent with Massachusetts residency.;You did not become homeless due to domestic violence, flood, fire, or natural disaster, "no fault" (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.';
            ts.language = 'ht';
            
            Test.startTest();
            List<String> denialReasons = ts.getDenialReasonTranslations();
            Test.stopTest();
            
           
           System.assertEquals(16, denialReasons.size(), 'Expected denialReasons');
        
    }
     @isTest
    static void testGetDenialReasonTranslations1() {
  
            EA_Translator ts = new EA_Translator();
            ts.denialReason = 'You did not complete required verifications within 30 days of EA presumptive placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency) & relationship. 760 CMR 67.03(3).;You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. 760 CMR 67.02(11).;You received Emergency Assistance benefits, completed a 12 month HomeBASE rental assistance term, or refused an EA placement within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months. 760 CMR 65.03(4)(a).;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You are attempting to apply from a location inconsistent with Massachusetts residency.;You did not become homeless due to domestic violence, flood, fire, or natural disaster, "no fault" (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.';
            ts.language = 'es';
            
            Test.startTest();
            List<String> denialReasons = ts.getDenialReasonTranslations();
            Test.stopTest();
            
           
           System.assertEquals(16, denialReasons.size(), 'Expected denialReasons');
        
    }
     @isTest
    static void testGetDenialReasonTranslations2() {
  
            EA_Translator ts = new EA_Translator();
            ts.denialReason = 'You did not complete required verifications within 30 days of EA presumptive placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency) & relationship. 760 CMR 67.03(3).;You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. 760 CMR 67.02(11).;You received Emergency Assistance benefits, completed a 12 month HomeBASE rental assistance term, or refused an EA placement within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months. 760 CMR 65.03(4)(a).;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You are attempting to apply from a location inconsistent with Massachusetts residency.;You did not become homeless due to domestic violence, flood, fire, or natural disaster, "no fault" (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.';
            ts.language = 'pt_PT';
            
            Test.startTest();
            List<String> denialReasons = ts.getDenialReasonTranslations();
            Test.stopTest();
            
           
           System.assertEquals(16, denialReasons.size(), 'Expected denialReasons');
        
    }
     @isTest
    static void testGetDenialReasonTranslations3() {
  
            EA_Translator ts = new EA_Translator();
            ts.denialReason = 'You did not complete required verifications within 30 days of EA presumptive placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency) & relationship. 760 CMR 67.03(3).;You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. 760 CMR 67.02(11).;You received Emergency Assistance benefits, completed a 12 month HomeBASE rental assistance term, or refused an EA placement within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months. 760 CMR 65.03(4)(a).;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You are attempting to apply from a location inconsistent with Massachusetts residency.;You did not become homeless due to domestic violence, flood, fire, or natural disaster, "no fault" (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.';
            ts.language = 'pt_BR';
            
            Test.startTest();
            List<String> denialReasons = ts.getDenialReasonTranslations();
            Test.stopTest();
            
           
           System.assertEquals(16, denialReasons.size(), 'Expected denialReasons');
        
    }
    
    @isTest
    static void testGetTerminationReasonTranslations() {
  
            EA_Translator ts = new EA_Translator();
            ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;You failed to comply with your savings obligations during the six month extension period. 760 CMR 67.02(5)(e).;Other reason and policy citation:';
            ts.language = 'es';
            
            Test.startTest();
            List<String> terminationReasons = ts.getTerminationReasonTranslations();
            Test.stopTest();
      
            System.assertEquals(8, terminationReasons.size(), 'Expected terminationReasons');
        
    }
     @isTest
    static void testGetTerminationReasonTranslations1() {
  
            EA_Translator ts = new EA_Translator();
            ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;You failed to comply with your savings obligations during the six month extension period. 760 CMR 67.02(5)(e).;Other reason and policy citation:';
            ts.language = 'ht';
            
            Test.startTest();
            List<String> terminationReasons = ts.getTerminationReasonTranslations();
            Test.stopTest();
      
            System.assertEquals(8, terminationReasons.size(), 'Expected terminationReasons');
        
    }
     @isTest
    static void testGetTerminationReasonTranslations2() {
  
            EA_Translator ts = new EA_Translator();
            ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;You failed to comply with your savings obligations during the six month extension period. 760 CMR 67.02(5)(e).;Other reason and policy citation:';
            ts.language = 'pt_PT';
            
            Test.startTest();
            List<String> terminationReasons = ts.getTerminationReasonTranslations();
            Test.stopTest();
      
            System.assertEquals(8, terminationReasons.size(), 'Expected terminationReasons');
        
    }
     @isTest
    static void testGetTerminationReasonTranslations3() {
  
            EA_Translator ts = new EA_Translator();
            ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;You failed to comply with your savings obligations during the six month extension period. 760 CMR 67.02(5)(e).;Other reason and policy citation:';
            ts.language = 'pt_BR';
            
            Test.startTest();
            List<String> terminationReasons = ts.getTerminationReasonTranslations();
            Test.stopTest();
      
            System.assertEquals(8, terminationReasons.size(), 'Expected terminationReasons');
        
    }
}