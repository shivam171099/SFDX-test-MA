@IsTest
private class EA_Appeal_OverdueNotificationBatchTest {
    @IsTest static void testBatchCreatesTaskAndMarksCase() {
    // Create a Case that qualifies for standard daily processing (EA_Appeal_Received__c == cutoff)
    // and matches the new Status filters added to the batch
    Case c = new Case(
        Subject = 'Test EA Appeal',
        EA_Appeal_Received__c = Date.today().addDays(-28),
        Status = 'Appeal Filed'
    );
        insert c;

        Test.startTest();
    EA_Appeal_OverdueNotificationBatch batch = new EA_Appeal_OverdueNotificationBatch();
        Database.executeBatch(batch, 1);
        Test.stopTest();

        // Verify a Task was created with the expected subject
        List<Task> tasks = [SELECT Id, WhatId, Subject FROM Task WHERE WhatId = :c.Id AND Subject = :batch.taskSubject];
        System.assertEquals(1, tasks.size(), 'One marker Task should have been created');

        // Verify the Case was updated to mark the email sent date
        Case updated = [SELECT Id, Appeal_Overdue_Email_Sent__c FROM Case WHERE Id = :c.Id];
        System.assertNotEquals(null, updated.Appeal_Overdue_Email_Sent__c, 'Case should have Appeal_Overdue_Email_Sent__c set after batch run');
    }
}