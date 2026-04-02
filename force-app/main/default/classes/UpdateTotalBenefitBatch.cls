// batch class to update total benefit on paymant records
global class UpdateTotalBenefitBatch implements Database.Batchable<sObject> {
    // Start method to query records for operation.
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query; 
        //string LOIcaseId ='5003R000009dpnQQAQ';
        List<string> LOIcaseId= new List<string>{'5003R000009VI2IQAW','5003R000009dpgZQAQ'};
        If(!Test.isRunningTest()){
            query = 'SELECT Id,Total_Benefit_Award__c, (SELECT Id, Actual_Amount__c,Payment_Amount__c FROM Payments__r WHERE Status__c IN ( \'Verified By Worker\', \'Submitted for Payment\', \'Payment Successful\',\'Attempted Recoup - Fraud\',\'Attempted Recoup - Overpayment\') AND Payment_Amount__c != 0) FROM Case WHERE  RecordType.Name IN (\'HomeBASE Application\', \'RAFT Application\') AND Status IN ( \'Submitted for payment\',\'Payment Started\',\'Ready for Payment\',\'Paid\') ';
        }else{
            query = 'SELECT Id,Total_Benefit_Award__c, (SELECT Id, Actual_Amount__c,Payment_Amount__c FROM Payments__r ) FROM Case';
        }
        return Database.getQueryLocator(query);
    }
    // Execute method to handle logic to update payment records with total benefit.
    global void execute(Database.BatchableContext BC, List<Case> cases) {
        List<Case> updateCases = new List<Case>();
        for (Case c : cases) {
            if (c.Payments__r != null && !c.Payments__r.isEmpty()) {
                Decimal totalBenefit = 0;
                
                for (Payment__c p : c.Payments__r) {
                    totalBenefit += p.Payment_Amount__c;
                }
                
                c.Total_Benefit_Award__c = totalBenefit;
                updateCases.add(c);
            }
        }
       update updateCases;
    }
    // Finish method to handle post execution logics
    global void finish(Database.BatchableContext BC) {
        // Add any post-processing logic here
    }
}