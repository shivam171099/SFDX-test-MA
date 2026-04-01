/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_TranslatorTest
* @DESCRIPTION  :  Test Class for EA_Translator
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  09/27/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Muskan                      10/01/2024                    Reason For Termination
Satyam                      27/03/2025                    Reasons for Denial (PAAHM)
Mahesh                      21/07/2025                    Updated with System.run as method 
------------------------------------------------------------------------------------------------------------------------------
*/
@isTest
public class EA_TranslatorTest {
     //test Setup method : Added as part of review now fix
    @testSetup
    static void setupTestData() {        
        UserRole userrole = [Select Id, DeveloperName From UserRole Where DeveloperName = 'Admin' Limit 1];
        String uniqueUserName = 'standarduserdel23' + DateTime.now().getTime() + '@testorg.com';
        Profile prof = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com',
                                 EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                                 LocaleSidKey='en_US', ProfileId = prof.Id,
                                 TimeZoneSidKey='America/Los_Angeles',UserRoleId =  userrole.Id,
                                 UserName=uniqueUserName);
        insert testUser;
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to haitian language.
    @isTest
    static void testGetDenialReasonTranslations() {
        user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
         ts.denialReason = 'You did not complete required verifications within 30 days of EA placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency);You did not present as a household with child(ren) or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. The warrant was also not resolved within five (5) business days after being notified of the warrant. 760 CMR 67.02(11);You received Emergency Assistance (EA) Family Shelter benefits within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You did not become homeless due to  domestic violence, flood, fire, or natural disaster, “no fault“ (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67/02(1)(c).;An adult household member did not disclose a prior criminal conviction or pending criminal charge.  760 CMR 67.02(12).;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible.   760 CMR 67.02(14)-(16).;You did not verify identity, Massachusetts residency, relationship;An adult household member did not disclose a prior criminal conviction;An adult household member has been convicted of;Failure to appear at placement or refusal of placement without good cause.;An adult household member did not consent to a Criminal Offender Record Information;We attempted to reach you with a placement offer, and you did not respond.  760 CMR 67.02(10).An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67.02(1)(c).;You refused an offered EA Family Shelter placement, and thus, you are ineligible for EA for 12 months, following your refusal of the offer.  760 CMR 67.02(10).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14)-(16).';
        ts.language = 'ht';
        
        Test.startTest();
        List<String> denialReasons = ts.getDenialReasonTranslations();
        Test.stopTest();
        
        
        System.assertEquals(26, denialReasons.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to Spanish language.
    @isTest
    static void testGetDenialReasonTranslations1() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReason = 'You did not complete required verifications within 30 days of EA placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency);You did not present as a household with child(ren) or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. The warrant was also not resolved within five (5) business days after being notified of the warrant. 760 CMR 67.02(11);You received Emergency Assistance (EA) Family Shelter benefits within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You did not become homeless due to  domestic violence, flood, fire, or natural disaster, “no fault“ (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67/02(1)(c).;An adult household member did not disclose a prior criminal conviction or pending criminal charge.  760 CMR 67.02(12).;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible.   760 CMR 67.02(14)-(16).;You did not verify identity, Massachusetts residency, relationship;An adult household member did not disclose a prior criminal conviction;An adult household member has been convicted of;Failure to appear at placement or refusal of placement without good cause.;An adult household member did not consent to a Criminal Offender Record Information;We attempted to reach you with a placement offer, and you did not respond.  760 CMR 67.02(10).An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67.02(1)(c).;You refused an offered EA Family Shelter placement, and thus, you are ineligible for EA for 12 months, following your refusal of the offer.  760 CMR 67.02(10).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14)-(16).';
        ts.language = 'es';
        
        Test.startTest();
        List<String> denialReasons = ts.getDenialReasonTranslations();
        Test.stopTest();
        
        
        System.assertEquals(26, denialReasons.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to portuguese language.
    @isTest
    static void testGetDenialReasonTranslations2() {
         user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReason = 'You did not complete required verifications within 30 days of EA placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency);You did not present as a household with child(ren) or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. The warrant was also not resolved within five (5) business days after being notified of the warrant. 760 CMR 67.02(11);You received Emergency Assistance (EA) Family Shelter benefits within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You did not become homeless due to  domestic violence, flood, fire, or natural disaster, “no fault“ (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67/02(1)(c).;An adult household member did not disclose a prior criminal conviction or pending criminal charge.  760 CMR 67.02(12).;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible.   760 CMR 67.02(14)-(16).;You did not verify identity, Massachusetts residency, relationship;An adult household member did not disclose a prior criminal conviction;An adult household member has been convicted of;Failure to appear at placement or refusal of placement without good cause.;An adult household member did not consent to a Criminal Offender Record Information;We attempted to reach you with a placement offer, and you did not respond.  760 CMR 67.02(10).An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67.02(1)(c).;You refused an offered EA Family Shelter placement, and thus, you are ineligible for EA for 12 months, following your refusal of the offer.  760 CMR 67.02(10).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14)-(16).';
        ts.language = 'pt_PT';
        
        Test.startTest();
        List<String> denialReasons = ts.getDenialReasonTranslations();
        Test.stopTest();
        
        
        System.assertEquals(26, denialReasons.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to Cape Verdean language.
    @isTest
    static void testGetDenialReasonTranslations3() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReason = 'You did not complete required verifications within 30 days of EA placement. 760 CMR 67.06(1)(c).;You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).;You did not provide basic verifications of identity (including Massachusetts residency);You did not present as a household with child(ren) or a pregnant woman. 760 CMR 67.02(1)(a),(b).;Your income is above the maximum income limit. 760 CMR 67.02(5)(c).;No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).;Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).;An adult household member refused employment without good cause. 760 CMR 67.02(2).;An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).;Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).;You transferred assets within the past year to become eligible. 760 CMR 67.02(8).;A member of your household has an outstanding warrant. The warrant was also not resolved within five (5) business days after being notified of the warrant. 760 CMR 67.02(11);You received Emergency Assistance (EA) Family Shelter benefits within the past 12 months. 760 CMR 67.06(1)(d).;You were terminated from the HomeBASE program for cause within the past 12 months;You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).;You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).;You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c);You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).;You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).;You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).;You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).;You did not become homeless due to  domestic violence, flood, fire, or natural disaster, “no fault“ (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67/02(1)(c).;An adult household member did not disclose a prior criminal conviction or pending criminal charge.  760 CMR 67.02(12).;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible.   760 CMR 67.02(14)-(16).;You did not verify identity, Massachusetts residency, relationship;An adult household member did not disclose a prior criminal conviction;An adult household member has been convicted of;Failure to appear at placement or refusal of placement without good cause.;An adult household member did not consent to a Criminal Offender Record Information;We attempted to reach you with a placement offer, and you did not respond.  760 CMR 67.02(10).An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;You did not verify identity, Massachusetts residency, relationship. 760 CMR 67.02(1)(c).;You refused an offered EA Family Shelter placement, and thus, you are ineligible for EA for 12 months, following your refusal of the offer.  760 CMR 67.02(10).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14)-(16).';
        ts.language = 'pt_BR';
        
        Test.startTest();
        List<String> denialReasons = ts.getDenialReasonTranslations();
        Test.stopTest();
        
        
        System.assertEquals(26, denialReasons.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting Termination Reasons multipicklist value to Spanish language.
    @isTest
    static void testGetTerminationReasonTranslations() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;Failed to complete Rehousing Assessment within 60 days to ensure compliance with case management and rehousing efforts. Mass. Gen. Laws ch. 23B § 30.;Other reason and policy citation:;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.';
        ts.language = 'es';
        
        Test.startTest();
        List<String> terminationReasons = ts.getTerminationReasonTranslations();
        Test.stopTest();
        
        System.assertEquals(11, terminationReasons.size(), 'Expected terminationReasons');
        }
    }
    // This method we are using to test one test case which are converting Termination Reasons multipicklist value to haitian language.
    @isTest
    static void testGetTerminationReasonTranslations1() {
         user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;Failed to complete Rehousing Assessment within 60 days to ensure compliance with case management and rehousing efforts. Mass. Gen. Laws ch. 23B § 30.;Other reason and policy citation:;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.';
        ts.language = 'ht';
        
        Test.startTest();
        List<String> terminationReasons = ts.getTerminationReasonTranslations();
        Test.stopTest();
        
        System.assertEquals(11, terminationReasons.size(), 'Expected terminationReasons');
        }
    }
    // This method we are using to test one test case which are converting Termination Reasons multipicklist value to portuguese language.
    @isTest
    static void testGetTerminationReasonTranslations2() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;Failed to complete Rehousing Assessment within 60 days to ensure compliance with case management and rehousing efforts. Mass. Gen. Laws ch. 23B § 30.;Other reason and policy citation:;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.';
        ts.language = 'pt_PT';
        
        Test.startTest();
        List<String> terminationReasons = ts.getTerminationReasonTranslations();
        Test.stopTest();
        
        System.assertEquals(11, terminationReasons.size(), 'Expected terminationReasons');
        }
    }
    // This method we are using to test one test case which are converting Termination Reasons multipicklist value to Cape Verdean language.
    @isTest
    static void testGetTerminationReasonTranslations3() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.terminationReason = 'Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.;Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.;Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.;Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.;Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.;An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.;Failed to complete Rehousing Assessment within 60 days to ensure compliance with case management and rehousing efforts. Mass. Gen. Laws ch. 23B § 30.;Other reason and policy citation:;An adult household member did not consent to a Criminal Offender Record Information (CORI) search. 760 CMR 67.02(13).;An adult household member did not disclose a prior criminal conviction or pending criminal charge. 760 CMR 67.02(12).;An adult household member has been convicted of, or has a pending charge in any jurisdiction for, a crime that makes them ineligible. 760 CMR 67.02(14),760 CMR 67.06(6)(a)1.';
        ts.language = 'pt_BR';
        
        Test.startTest();
        List<String> terminationReasons = ts.getTerminationReasonTranslations();
        Test.stopTest();
        
        System.assertEquals(11, terminationReasons.size(), 'Expected terminationReasons');
        }
    }
    // Added as a part of DHC-4325
    // This method we are using to test one test case which are converting deniel reason multipicklist value to hatian creole language.
    @isTest
    static void testGetDenialReasonsPaahm() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReasonPAAHM = 'PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.;There is a documented history of domestic violence involving the PAAHM.;PAAHM does not have MA residency and/or legal status.;DCF or shelter staff have concerns and are opposed to the addition of the PAAHM.;Other';
        ts.language = 'ht';
        
        Test.startTest();
        List<String> denialReasonspaahm = ts.getDenialReasonsPaahm();
        Test.stopTest();
        
        
        System.assertEquals(6, denialReasonspaahm.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to Spanish language.
    @isTest
    static void testGetDenialReasonPaahm1() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReasonPAAHM = 'PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.;There is a documented history of domestic violence involving the PAAHM.;PAAHM does not have MA residency and/or legal status.;DCF or shelter staff have concerns and are opposed to the addition of the PAAHM.;Other';
        ts.language = 'es';
        
        Test.startTest();
        List<String> denialReasonspaahm = ts.getDenialReasonsPaahm();
        Test.stopTest();
        
        
        System.assertEquals(6, denialReasonspaahm.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to portuguese language.
    @isTest
    static void testGetDenialReasonPAAHM2() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReasonPAAHM = 'PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.;There is a documented history of domestic violence involving the PAAHM.;PAAHM does not have MA residency and/or legal status.;DCF or shelter staff have concerns and are opposed to the addition of the PAAHM.;Other';
        ts.language = 'pt_PT';
        
        Test.startTest();
        List<String> denialReasonsPaahm = ts.getDenialReasonsPaahm();
        Test.stopTest();
        
        
        System.assertEquals(6, denialReasonsPaahm.size(), 'Expected denialReasons');
        }
    }
    // This method we are using to test one test case which are converting deniel reason multipicklist value to Cape Verdean language.
    @isTest
    static void testGetDenialReasonPAAHM3() {
                user testUser = [select id,UserRoleId,Email from user where Email='standarduser@testorg.com' Limit 1 ];
        System.runAs(testUser) {
        EA_Translator ts = new EA_Translator();
        ts.denialReasonPAAHM = 'PAAHM does not provide a positive resource to assist the family with re-housing.;There is no documented need for PAAHM to assist with the care for the critical medical need(s) of any child(s) of record.;There is a documented history of domestic violence involving the PAAHM.;PAAHM does not have MA residency and/or legal status.;DCF or shelter staff have concerns and are opposed to the addition of the PAAHM.;Other';
        ts.language = 'pt_BR';
        
        Test.startTest();
        List<String> denialReasonsPaahm = ts.getDenialReasonsPaahm();
        Test.stopTest();
        
        
        System.assertEquals(6, denialReasonsPaahm.size(), 'Expected denialReasons');
        }
    }
}