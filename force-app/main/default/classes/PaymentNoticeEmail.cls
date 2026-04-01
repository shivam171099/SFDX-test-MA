/*
Class for payment notice email
*/
global with sharing class PaymentNoticeEmail {
    
    global String caseId{get;set;}
     global String caseLang{get;set;} //added lang
    
    global  PaymentNoticeEmail(){
    }
    // Method to query submitted or verified payment records
    global List<PaymentDetails> getpayments(){
        //get{        
            List<PaymentDetails> finalPay = new List<PaymentDetails>();
            PaymentDetails pays;
            List<Payment__c> payList = [SELECT Paid_to_Type__c,Case__r.Case_Preferred_Language__c,Actual_Amount__c,Paid_To_Utility__r.name,Paid_To_Utility__r.provider_name__c,Paid_To_Utility__c,
            PaidToRental__c,Payment_Reason__c,Month__c FROM Payment__c WHERE Case__c=:caseId and 
                                        (Status__c in ('Submitted for Payment','Verified By Worker')) WITH SECURITY_ENFORCED LIMIT 49999];
            for(Payment__c p:payList){
                pays = new PaymentDetails();
                pays.amount = p.Actual_Amount__c;
                pays.paidToType = p.Paid_to_Type__c;
                pays.casePreferredLanguage = p.Case__r.Case_Preferred_Language__c;
                pays.paymentMethod = p.Payment_Reason__c;
                pays.paymentMonth = p.Month__c;
                if(p.Paid_To_Utility__c != null){
                  if(p.Paid_To_Utility__r.provider_name__c != null) {
                    pays.paidTo = p.Paid_To_Utility__r.provider_name__c;
                   } else {
                    pays.paidTo = p.Paid_To_Utility__r.name;
                   }
                }else{
                    pays.paidTo = p.PaidToRental__c;
                    
                }
                finalPay.add(pays);
            }
            return finalPay;
        //}
       // set;
    }
    // method to query successful or submitted or verified payment records based on payment reasons
    global List<PaymentDetails> getPaidPayments(){
        //get{        
            List<PaymentDetails> finalPay = new List<PaymentDetails>();
            PaymentDetails pays;
            List<Payment__c> payList = [SELECT Paid_to_Type__c,Case__r.Case_Preferred_Language__c,Actual_Amount__c,Paid_To_Utility__r.name,Paid_To_Utility__r.provider_name__c,Paid_To_Utility__c,
            PaidToRental__c,Payment_Reason__c,Month__c FROM Payment__c WHERE Case__c=:caseId and 
                                        (Status__c in ('Submitted for Payment','Payment Successful','Verified By Worker')) and (Payment_Reason__c in ('ARR','FMR','LMR','SEC','STP') OR (Payment_Reason__c = 'MIS' AND paid_to_rental__c != NULL)) WITH SECURITY_ENFORCED LIMIT 49999];
            for(Payment__c p:payList){
                pays = new PaymentDetails();
                pays.amount = p.Actual_Amount__c;
                pays.paidToType = p.Paid_to_Type__c;
                pays.casePreferredLanguage = p.Case__r.Case_Preferred_Language__c;
                pays.paymentMethod = p.Payment_Reason__c;
                pays.paymentMonth = p.Month__c;
                if(p.Paid_To_Utility__c != null){
                  if(p.Paid_To_Utility__r.provider_name__c != null) {
                    pays.paidTo = p.Paid_To_Utility__r.provider_name__c;
                   } else {
                    pays.paidTo = p.Paid_To_Utility__r.name;
                   }
                }else{
                    pays.paidTo = p.PaidToRental__c;
                    
                }
                finalPay.add(pays);
            }
            return finalPay;
        //}
        //set;
    }
    
  
    // wrapper class
     global class PaymentDetails{
        global decimal amount{get;set;}
        global string paidToType{get;set;}
        global String paidTo{get;set;}
        global String paymentMethod{get;set;}
        global String paymentMonth{get;set;}
        global String casePreferredLanguage{get;set;}
    }
}