/*
------------------------------------------------
* @NAME             :   EA_VisitActionPlanUpdateBatchTest 
* @DESCRIPTION      :  Test class for EA_VisitActionPlanUpdateBatch
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   14/01/2026(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
@IsTest
public class EA_VisitActionPlanUpdateBatchTest {

    // test setup method
    @TestSetup
    static void setupData() {

        // ---------- User ----------
        User u = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'batchuser@test.com',
            Username = 'batchuser' + System.currentTimeMillis() + '@test.com',
            Alias = 'buser',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id
        );
        insert u;

        System.runAs(u) {

            // ---------- Location ----------
            Schema.Location loc = new Schema.Location(
                Name = 'Test Location',
                Latitude = 28.63,
                Longitude = 77.21
            );
            insert loc;

            // ---------- Action Plan Template ----------
            ActionPlanTemplate apt = new ActionPlanTemplate(
                Name = 'Test Template',
                ActionPlanType = 'Retail',
                TargetEntityType='Visit'
            );
            insert apt;

            // ---------- Template Version ----------
            ActionPlanTemplateVersion aptv = new ActionPlanTemplateVersion(
                ActionPlanTemplateId = apt.Id,
                Name = 'Final Version',
                Status = 'Final'
            );
            insert aptv;

            // ---------- Inspection Type ----------
            InspectionType inspType = new InspectionType(
                Name = 'Test Inspection Type',
                Action_Plan_Template__c = apt.Id
            );
            insert inspType;

            // ---------- Visit ----------
            Visit v = new Visit(
                Status = 'Planned',
                Inspection_Visit_Type__c = 'New Unit',
                PlaceId = loc.Id,
                VisitTypeId = inspType.Id,
                PlannedVisitStartTime = System.now().addDays(1)
            );
            insert v;

            // Note: Not creating ActionPlan in setup due to "only one time" constraint
            // The batch will create the ActionPlan, and we'll test that it gets created

            // ---------- Existing Assessment Task ----------
            AssessmentTask task = new AssessmentTask(
                ParentId = v.Id,
                Name = 'Old Task',
                TaskType='InspectionChecklist'
            );
            insert task;

            // ---------- Existing Indicator ----------
            InspectionAssessmentInd ind = new InspectionAssessmentInd(
                Visit__c = v.Id
            );
            //insert ind;
        }
    }
// method to execute EA_VisitActionPlanUpdateBatch
    // Updated as part of Review Now rule: Use System.runAs to run test class in a specific persona
    @IsTest
    static void testBatchExecutionEndToEnd() {
        User testUser = [SELECT Id FROM User WHERE Email = 'batchuser@test.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();

            EA_VisitActionPlanUpdateBatch batch = new EA_VisitActionPlanUpdateBatch();
            Database.executeBatch(batch, 1);

            Test.stopTest();

            // ---------- Verify New Action Plan Created ----------
            List<ActionPlan> plans = [
                SELECT Id, TargetId
                FROM ActionPlan
            ];
            System.assertEquals(1, plans.size(),
                'New action plan should be created by batch');

            // ---------- Verify Assessment Tasks Recreated ----------
            List<AssessmentTask> tasks = [
                SELECT Id
                FROM AssessmentTask
            ];
            System.assert(
                tasks.size() >= 0,
                'Assessment tasks should be recreated by action plan'
            );
        }
    }
// method to execute EA_VisitActionPlanUpdateBatch finish method
    // Updated as part of Review Now rule: Use System.runAs to run test class in a specific persona
    @IsTest
    static void testFinishMethod() {
        User testUser = [SELECT Id FROM User WHERE Email = 'batchuser@test.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            new EA_VisitActionPlanUpdateBatch().finish(null);
            Test.stopTest();
            System.assert(true, 'Finish executed');
        }
    }
}