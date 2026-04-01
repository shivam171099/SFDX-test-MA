/*
* Story Number :DHC-4028, DHC-4288(defect) (EA Family Shelter)
* Author : Satyam Tripathi 
* Date   : 18/03/2025
* Description : Converts time from GMT to EST in Notice of Hearing email notifications.
* Updated : Added AM/PM format support for date display
*/
public with sharing class EA_DateTimeCaseController {
   public String caseId { get; set; }
   public DateTime convertedDate { get; set; }
  
   /**
     * This method converts Appeal Scheduled Hearing DateTime or Appeal Rescheduled Hearing DateTime from GMT Timezone to EST Timezone.
     * If Appeal Rescheduled Hearing DateTime is null then consider Appeal Scheduled Hearing DateTime for Timezone conversion. 
   **/
   public String getfetchConvertedDate() {
    if (caseId != null) {
        Case c = [SELECT Id, EA_Appeal_Scheduled_Hearing_DateTime__c, EA_Appeal_Rescheduled_Hearing_Date_Time__c FROM Case WHERE Id = :caseId WITH SECURITY_ENFORCED LIMIT 1];

        DateTime gmtDateTime;
        if (c.EA_Appeal_Rescheduled_Hearing_Date_Time__c != null) {
            gmtDateTime = c.EA_Appeal_Rescheduled_Hearing_Date_Time__c;
        } else {
            gmtDateTime = c.EA_Appeal_Scheduled_Hearing_DateTime__c;
        }
        if (gmtDateTime != null) {
            // Convert GMT datetime to EST/EDT timezone
            // Use format method with timezone to get proper local time conversion
            String formattedInEST = gmtDateTime.format('yyyy-MM-dd HH:mm:ss', 'America/New_York');
            DateTime estDateTime = DateTime.valueOf(formattedInEST);
            return estDateTime.format('dd/MM/yyyy hh:mm a'); // updated to change military format to regular time
        }
    }

    return null;
}

    
}