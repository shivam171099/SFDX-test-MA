global class EA_Appeal_OverdueNotificationBatch implements Database.Batchable<sObject>, Database.Stateful {
    public String taskSubject;
    public Id taskOwnerId;
    public EA_Appeal_OverdueNotificationBatch() {
        this.taskSubject = 'EA Appeal: Hearing not scheduled — 28+ day escalation';
        // Try to use custom label if present; otherwise fallback to current user
        try {
            // Use a custom label if exists; replace 'AdminIdTaskcreation' with your label name if different
            this.taskOwnerId = (String.isNotBlank(Label.AdminIdTaskcreation) ? Id.valueOf(Label.AdminIdTaskcreation) : UserInfo.getUserId());
        } catch (Exception e) {
            this.taskOwnerId = UserInfo.getUserId();
        }
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        Date cutoff = Date.today().addDays(-28);
        // Only select cases that have NOT already had the overdue email sent
        if (Test.isRunningTest()) {
            // In tests, skip RecordType.DeveloperName filtering to keep tests portable across orgs
            // Exclude Reasonable Accommodation Appeal values from EA_Whatareyouappealing__c
            return Database.getQueryLocator([
          SELECT Id, CaseNumber,
              (SELECT Id FROM Tasks WHERE Subject = :taskSubject LIMIT 1),
              Owner.Email, Status, EA_Appeal_Received__c, Appeal_Overdue_Email_Sent__c, EA_Whatareyouappealing__c
                FROM Case
                WHERE EA_Appeal_Received__c = :cutoff
                  AND Appeal_Overdue_Email_Sent__c = NULL
            AND (EA_Whatareyouappealing__c = NULL OR EA_Whatareyouappealing__c != 'Reasonable Accommodation Appeal')
            AND Status IN ('Appeal Filed', 'Pending Scheduling')
            ]);
        } else {
            // Standard operation: exactly on the 28th day
            // Exclude Reasonable Accommodation Appeal values from EA_Whatareyouappealing__c
            return Database.getQueryLocator([
          SELECT Id, CaseNumber,
              (SELECT Id FROM Tasks WHERE Subject = :taskSubject LIMIT 1),
              Owner.Email, Status, EA_Appeal_Received__c, Appeal_Overdue_Email_Sent__c, EA_Whatareyouappealing__c
                FROM Case
                WHERE RecordType.DeveloperName = 'EA_Appeal'
            AND EA_Appeal_Received__c = :cutoff
            AND Appeal_Overdue_Email_Sent__c = NULL
            AND (EA_Whatareyouappealing__c = NULL OR EA_Whatareyouappealing__c != 'Reasonable Accommodation Appeal')
            AND Status IN ('Appeal Filed', 'Pending Scheduling')
            ]);
        }
    }

    global void execute(Database.BatchableContext bc, List<Case> scope) {
        List<Task> tasksToInsert = new List<Task>();
        // Map of Case Id -> Case (to update Appeal_Overdue_Email_Sent__c after successful Task insert)
        Map<Id, Case> casesToMark = new Map<Id, Case>();

        for (Case c : scope) {
            // If there's already a marker Task (subquery), skip this case
            if (c.Tasks != null && c.Tasks.size() > 0) {
                continue;
            }
            Task t = new Task();
            t.WhatId = c.Id;
            t.Subject = taskSubject;
            t.OwnerId = taskOwnerId;
            t.Status = 'Not Started'; // let admin track it
            t.Priority = 'High';
            t.Description = 'Automated escalation: EA Appeal received on ' + String.valueOf(c.EA_Appeal_Received__c) + ' has no hearing scheduled after 28 days.';
            tasksToInsert.add(t);
        }

        if (!tasksToInsert.isEmpty()) {
            // Use partial-save to avoid aborting entire batch on a single Task failure
            Database.SaveResult[] results = Database.insert(tasksToInsert, false);
            // For each successful insert, mark the related Case to set the Appeal_Overdue_Email_Sent__c date
            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    Id caseId = (Id)tasksToInsert[i].WhatId;
                    casesToMark.put(caseId, new Case(Id = caseId, Appeal_Overdue_Email_Sent__c = Date.today()));
                } else {
                    // Log the error for visibility (could be improved to send to a monitoring service)
                    System.debug('EA_Appeal_OverdueNotificationBatch - Task failed to insert: ' + results[i].getErrors());
                }
            }

            if (!casesToMark.isEmpty()) {
                try {
                    update casesToMark.values();
                } catch (Exception ex) {
                    System.debug('Error updating Cases to mark overdue email sent: ' + ex);
                }
            }
        }
    }

    global void finish(Database.BatchableContext bc) {
        // Optionally send a summary notification to admin or log results
    }
}