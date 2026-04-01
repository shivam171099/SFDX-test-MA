// Class to generate payment records after satisfying all validations
public with sharing class ProcessPayment {
    
    public static Map<Integer, String> mapMonthNames = new Map<Integer, String>{1  => 'January',
        2  => 'February',
        3  => 'March',
        4  => 'April',
        5  => 'May',
        6  => 'June',
        7  => 'July',
        8  => 'August',
        9  => 'September',
        10 => 'October',
        11 => 'November',
        12 => 'December'};
            // helper method to call from Flow.
            @invocablemethod(label='generatePayments')
            public static void generatePayments(List<Id> parms){
                if(parms!=null && parms.size() >0){
                    createPaymentRecord(parms[0]);
                }
            }
    
    // assign Landlord Attributes
    public static payment__c assignLandlordAttributes(payment__c pay, case landlordCase)
    {
        pay.paid_to_rental__c = landlordCase.Landlord_Contact__c;
        pay.Landlord__c = landlordCase.ContactId;
        pay.Landlord_Account__c = landlordCase.Contact.AccountId;
        pay.Payment_Method__c = landlordCase.Select_Payment_Method__c;
         // changes for creating billingaccount for payment method
       /* boolean isExecute=true;
        Map<String, Object> params = new Map<String, Object>();
        
        params.put('billingAccId',landlordCase.Select_Payment_Method__r.Billing_Account__c);
        //params.put('billingAccId',landlordCase.Landlord_Contact__c);
         system.debug( 'billingAccId  =>'+ landlordCase.Select_Payment_Method__r.Billing_Account__c);
        
        params.put('executeFromApex',isExecute);
        
         params.put('contactRecordId',landlordCase.Select_Payment_Method__r.Name_on_the_Account__c);
        system.debug( 'contactRecordId  =>'+ landlordCase.Select_Payment_Method__r.Name_on_the_Account__c);
       
        params.put('paymentMethodRecId', landlordCase.Select_Payment_Method__c);
        system.debug( 'paymentMethodRecId =>'+  landlordCase.Select_Payment_Method__c);
        
        if(pay.Payment_Method__c!=null){
             system.debug('pay.Payment_Method__c!=null'+ pay.Payment_Method__c);
            Flow.Interview.Create_Billing_Account_From_Payment_Method userLoginInfoFlow = new Flow.Interview.Create_Billing_Account_From_Payment_Method(Params);
            userLoginInfoFlow.start(); 
        }*/
        return pay;
    }
    
    
    // assign Payment Attributes
    public static payment__c assignPaymentAttributes(payment__c pay, case tenantCase)
    {
        if(tenantCase.Date_Review_1_Complete__c  != null){
            if(pay.Payment_Reason__c == 'STP'){
                Date monthAfter = tenantCase.Date_Review_1_Complete__c.addMonths(1);
                
                pay.Payment_Date__c = Date.newInstance(monthAfter.year(), monthAfter.month(), 1);
            }
            else{
                pay.Payment_Date__c = tenantCase.Date_Review_1_Complete__c;
                pay.Month__c = mapMonthNames.get(pay.Payment_Date__c.month()) + ' ' + pay.Payment_Date__c.year();
            }
        }
        
        return pay;
    }
    // Method called from a button Generate button from Case record page of RAFT layout.
    @Auraenabled
    public static String createPaymentRecord(String caseId){
        String returnValue= 'No payment records are created.';
        
        try{
            
            Payment__c payment;
            Set<String> setVerificationStatus = new Set<String>{'Verified', 'Verified by Worker'};
            Set<String> invalidIDmeVerificationStatus = new Set<String>{'Requested by Worker','Requested by Pallium','ID.me Response Received and Not Verified','Timed Out'};    
            Case paymentCaseVar;
            List<Case> lstTenantCases = [SELECT Id,RecordTypeId,Renters_Contact__c,Renters_Contact__r.ID_me_Verification__c,ByPass_Validation_For_Admin__c, Utilities_Only_Case__c,  Date_Review_1_Complete__c, ParentId,Parent.Program_Type__c, Parent.Risk_Level__c, RecordType.Name,ID_me_Verification__c,Shared_Banking_Indicator__c, Is_Converted_LOI__c,Untrusted_List_Indicator__c,Risk_Level__c,Composite_Risk_Score__c                                
                                         FROM Case
                                         WHERE Id=: caseId AND Status in('QA/QC Review','Funding Decision') AND RecordType.Name IN('RAFT Application','HomeBASE Application')
                                         WITH SECURITY_ENFORCED
                                         LIMIT 1];


            if(lstTenantCases.size() > 0){
                paymentCaseVar = lstTenantCases[0];
                if(invalidIDmeVerificationStatus.contains(paymentCaseVar.Renters_Contact__r.ID_me_Verification__c)){
                    return 'Invalid ID.me verification status to generate payments';
                }
                if(isSharedBankingIndicatorYes(paymentCaseVar)){
                    return Label.isSharedBankingIndicatorYes;
                }
                if(isRiskLevelBlank(paymentCaseVar)){
                    return Label.PalliumScoreLevelErrorMsg;
                }
                else if(paymentCaseVar.Shared_Banking_Indicator__c != 'Verified by EOHLC' && paymentCaseVar.Untrusted_List_Indicator__c == 'Yes'){
                    return Label.UntrustedIsYesSharedBankingNotVerifiedEOHLC;
                }
            }

            else{
                return 'A tenant case needs to be in Case Manager or Reviewer status for generating the payments';
            }
            
            Case landlordCase;
            
            List<Case> lstLandlordCases = [SELECT Id, //Select_Payment_Method__r.Billing_Account__c,
                                           Select_Payment_Method__r.Name_on_the_Account__c, ContactId, Contact.ID_me_Verification__c, Contact.AccountId, Select_Payment_Method__r.Verification_Status__c,Select_Payment_Method__r.Preferred_Method_of_Payment__c, Landlord_Contact__c,Contact.Contact_Type__c,Contact.Property_Manager_Verification_Status__c,Landlord_Contact__r.Property_Manager_Verification_Status__c  FROM Case WHERE (ParentId=:caseId) AND RecordType.Name = 'Landlord Application' AND IsClosed  = false  WITH SECURITY_ENFORCED LIMIT 1];
            //query payment verification status from payment method
             /*{} added - Added as part of review now fix:Sunitha*/
            if(lstLandlordCases.size() > 0 ){
                landlordCase = lstLandlordCases[0];
                if(invalidIDmeVerificationStatus.contains(landlordCase.Contact.ID_me_Verification__c) &&  paymentCaseVar.RecordType.Name != 'HomeBASE Application'){
                    return 'Invalid ID.me verification status to generate payments';
                }
            }
            else if(!paymentCaseVar.Utilities_Only_Case__c){
                return 'A landlord case needs to be associated before generating the payments';
            }
            
            Set<String> setExpenseDetailsWithoutPayment = expenseDetailWithoutPayment(caseId);
            
            Set<String> setExpenseDetailArrerage = expenseDetailArrerage(caseId);
            Set<String> setExpenseDetailSecurityDeposit = expenseDetailSecurityDeposit(caseId);
            Set<String> setExpenseDetailFirstMonth = expenseDetailFirstMonth(caseId);
            Set<String> setExpenseDetailLastMonth = expenseDetailLastMonth(caseId);
            Set<String> setExpenseDetailStipend = expenseDetailStipend(caseId);
            
            
            List<Expense_Detail__c> lstExpenseDetailsRent = [SELECT Id, Amount_Due__c, Case__r.Date_Review_1_Complete__c, How_much_is_the_security_deposit__c, Do_you_require_a_rent_stipend__c, Monthly_Payment_Amount__c,Case__c, Name, Do_you_require_first_months_rent__c, Do_you_require_last_months_rent__c, Does_tenant_need_security_deposit__c, Verified_First_Month_Rent__c, Verified_Last_Month_Rent__c,Verified_Security_Deposit__c,
                                                             Verified_Stipend_Amount__c, Verified__c,Verified_Stipend_Months__c, Verified_Number_of_Stipend_Months__c,
                                                             Total_Verified_Amount__c
                                                             FROM Expense_Detail__c
                                                             WHERE Case__c = :caseId
                                                             AND RecordTypeName__c = 'Rent'
                                                             AND Verification_Status__c IN :setVerificationStatus
                                                             WITH SECURITY_ENFORCED LIMIT 50000];
            
            List<Expense_Detail__c> lstExpenseDetailsStipend = [SELECT Id, Do_you_require_a_rent_stipend__c, Case__r.Date_Review_1_Complete__c,Stipend_Months__c, Monthly_Payment_Amount__c,
                                                                Case__c,Name,Amount_Due__c,Monthly_Amount__c, Verified_Number_of_Stipend_Months__c, Verified__c, Verified_Stipend_Months__c, Verified_Stipend_Amount__c
                                                                FROM Expense_Detail__c
                                                                WHERE Case__c = :caseId
                                                                //AND Do_you_require_a_rent_stipend__c = 'Yes'
                                                                AND RecordTypeName__c = 'Stipend'
                                                                AND Verification_Status__c IN :setVerificationStatus
                                                                WITH SECURITY_ENFORCED LIMIT 50000];
            
            List<Expense_Detail__c> lstExpenseDetailsUtilities = [SELECT Id, Utilities__c, Case__c,Case__r.Date_Review_1_Complete__c,ERAP_Provider__c,ERAP_Provider__r.Payment_Method__c,Account_Number__c,Name, Amount_Due__c, Verified_Monthly_Amount__c, Verified__c
                                                                  FROM Expense_Detail__c
                                                                  WHERE Case__c = :caseId
                                                                  AND RecordTypeName__c = 'Utility'
                                                                  AND Verification_Status__c IN :setVerificationStatus
                                                                  WITH SECURITY_ENFORCED LIMIT 50000];
            
            List<Expense_Detail__c> lstExpenseDetailsMOR = [SELECT Id, Utilities__c, Case__c,Case__r.Date_Review_1_Complete__c,ERAP_Provider__c,ERAP_Provider__r.Payment_Method__c,Account_Number__c,Name, Amount_Due__c, Verified_Monthly_Amount__c, Verified__c
                                                            FROM Expense_Detail__c
                                                            WHERE Case__c = :caseId
                                                            AND RecordTypeName__c = 'Homeowner Expense'
                                                            AND Utilities__c IN ('MOR', 'PTX','OTHER','CON','HIN')
                                                            AND Verification_Status__c IN :setVerificationStatus
                                                            WITH SECURITY_ENFORCED LIMIT 50000];
            
            
            List<Expense_Detail__c> lstExpenseDetailsMoving = [SELECT Id, Utilities__c, Case__c,Case__r.Date_Review_1_Complete__c,ERAP_Provider__c,ERAP_Provider__r.Payment_Method__c,Account_Number__c,Name, Amount_Due__c, Verified_Monthly_Amount__c, Verified__c
                                                               FROM Expense_Detail__c
                                                               WHERE Case__c = :caseId
                                                               AND RecordTypeName__c = 'Moving Expense'
                                                               AND Verification_Status__c IN :setVerificationStatus
                                                               WITH SECURITY_ENFORCED LIMIT 50000];

            List<Expense_Detail__c> lstExpenseDetailsLandlordMiscellaneous = [SELECT Id, Utilities__c, Case__c,Case__r.Date_Review_1_Complete__c,ERAP_Provider__c,ERAP_Provider__r.Payment_Method__c,Account_Number__c,Name, Amount_Due__c, Verified_Monthly_Amount__c, Verified__c, Verified_Requested_Incentive__c
                                                               FROM Expense_Detail__c
                                                               WHERE Case__c = :caseId
                                                               AND RecordTypeName__c = 'Landlord Miscellaneous'
                                                               AND Verification_Status__c IN :setVerificationStatus
                                                               WITH SECURITY_ENFORCED LIMIT 50000];
            
            List<Payment__c> lstPayments = new List<Payment__c>();
            Map<String,Integer > mapMonthNumber = new Map<String, Integer >{'January' => 1,
                'February' => 2,
                'March' => 3,
                'April' => 4,
                'May' => 5,
                'June'=> 6,
                'July'=> 7,
                'August'=> 8,
                'September'=> 9,
                'October'=> 10,
                'November'=> 11,
                'December'=> 12};
                    
                    // add the method call and check the variable
                    if(!validateLandlordVerificationStatus(caseId) && !paymentCaseVar.Utilities_Only_Case__c){
                        return 'Landlord contact verification status should be "Verified by Automated Service - Green", "Verified by Automated Service - Yellow" or "Verified by Worker" for cases that are not utilities only.';
                    }
            
            if(paymentCaseVar !=null){
                if(!lstExpenseDetailsRent.isEmpty() && !paymentCaseVar.Utilities_Only_Case__c){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsRent){
                        payment = new Payment__c();
                        DateTime arreragePaymentDate;
                        
                        if(!setExpenseDetailArrerage.contains(expenseDetail.Id)){
                            if(expenseDetail.Verified__c != 0 ){
                                //Arrearage
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = 'ARR';
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                arreragePaymentDate = payment.Payment_Date__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified__c; 
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Landlord';
                                lstPayments.add(payment);
                                
                            }
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                        
                        if(!setExpenseDetailSecurityDeposit.contains(expenseDetail.Id)){
                            if(expenseDetail.Verified_Security_Deposit__c != 0){
                                // Security deposit
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                
                                payment.Payment_Reason__c = 'SEC';
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified_Security_Deposit__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified_Security_Deposit__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Landlord';
                                lstPayments.add(payment);
                            }
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                        
                        if(!setExpenseDetailFirstMonth.contains(expenseDetail.Id)){
                            if(expenseDetail.Verified_First_Month_Rent__c != 0){
                                // First Months Rent
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = 'FMR';
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified_First_Month_Rent__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified_First_Month_Rent__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Landlord';
                                lstPayments.add(payment);
                                
                            }
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                        
                        if(!setExpenseDetailLastMonth.contains(expenseDetail.Id)){
                            // Last Months Rent
                            if(expenseDetail.Verified_Last_Month_Rent__c != 0){
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = 'LMR';
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified_Last_Month_Rent__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified_Last_Month_Rent__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Landlord';
                                lstPayments.add(payment);
                            }
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                        
                        if(!setExpenseDetailStipend.contains(expenseDetail.Id)){
                            // Rent Stipend
                            if(expenseDetail.Verified_Stipend_Amount__c != 0 && expenseDetail.Do_you_require_a_rent_stipend__c == 'Yes'){
                                Integer varNumVerifiedMonths = 1;
                                if(expenseDetail.Verified_Number_of_Stipend_Months__c == null){
                                    expenseDetail.Verified_Number_of_Stipend_Months__c = String.valueOf(1);
                                }
                                Integer verifiedNumber = Integer.valueOf(expenseDetail.Verified_Number_of_Stipend_Months__c);
                                while(varNumVerifiedMonths <= verifiedNumber){
                                    payment = new Payment__c();                          
                                    payment.Case__c = expenseDetail.Case__c;
                                    payment.Expense_Detail__c = expenseDetail.Id;
                                    payment.Payment_Reason__c = 'STP';
                                    
                                    if(landlordCase != null){
                                        payment = assignLandlordAttributes(payment,landlordCase);
                                    }
                                    
                                    payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                    if(!isVerifiedAmountValid(expenseDetail.Verified_Stipend_Amount__c)){
                                        return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                    }
                                    payment.Actual_Amount__c = expenseDetail.Verified_Stipend_Amount__c;
                                    payment = assignPaymentAttributes(payment,paymentCaseVar);
                                    payment.Paid_to_Type__c = 'Landlord';
                                    lstPayments.add(payment);
                                    varNumVerifiedMonths++;
                                }
                            }
                            
                        }
                        
                        // }
                        
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }
                }
                
                // HomeBase Stipend 
                if(!lstExpenseDetailsStipend.isEmpty() && !paymentCaseVar.Utilities_Only_Case__c){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsStipend){
                        if(!setExpenseDetailsWithoutPayment.contains(expenseDetail.Id)){
                            List<String> monthsStipend = new List<String>();
                            /*{} added - Added as part of review now fix:Sunitha*/
                            if(expenseDetail.Verified_Stipend_Months__c != null){
                                monthsStipend =  monthStipendBreaker(expenseDetail.Verified_Stipend_Months__c);
                            }
                            for(String monthvar : monthsStipend){
                                payment = new Payment__c();
                                payment.Month__c = monthvar;
                                integer monthVal = mapMonthNumber.get(monthvar.split(' ', 2)[0]);
                                payment.Payment_Date__c = Date.newInstance(Integer.ValueOf(monthvar.split(' ', 2)[1]), monthVal, 1);   //constructed date from stipend month                            
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = 'STP';
                                
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified_Stipend_Amount__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified_Stipend_Amount__c;
                                payment.Paid_to_Type__c = 'Landlord';
                                lstPayments.add(payment);
                            }
                        } else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }
                }
                
                if(!lstExpenseDetailsUtilities.isEmpty()){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsUtilities){
                        if(!setExpenseDetailsWithoutPayment.contains(expenseDetail.Id)){ 
                            if(expenseDetail.Verified__c != 0){
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = 'UTL';
                                payment.Account_Number__c = expenseDetail.Account_Number__c;
                                payment.Paid_To_Utility__c = expenseDetail.ERAP_Provider__c;
                                // payment.Payment_Method__c = expenseDetail.ERAP_Provider__r.Payment_Method__c;
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Utility';
                                lstPayments.add(payment);
                            }
                        } 
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }
                }
                
                if(!lstExpenseDetailsMOR.isEmpty()){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsMOR){
                        if(!setExpenseDetailsWithoutPayment.contains(expenseDetail.Id)){ 
                            if(expenseDetail.Verified__c != 0){
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Payment_Reason__c = expenseDetail.Utilities__c;
                                payment.Account_Number__c = expenseDetail.Account_Number__c;
                                payment.Paid_To_Utility__c = expenseDetail.ERAP_Provider__c;
                                // payment.Payment_Method__c = expenseDetail.ERAP_Provider__r.Payment_Method__c;
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = expenseDetail.Utilities__c;
                                lstPayments.add(payment);
                            }
                        } 
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }
                }
                
                
                if(!lstExpenseDetailsMoving.isEmpty()){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsMoving){
                        if(!setExpenseDetailsWithoutPayment.contains(expenseDetail.Id)){ 
                            if(expenseDetail.Verified__c != 0){
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                if(expenseDetail.Utilities__c == 'Moving'){
                                    payment.Payment_Reason__c = 'MOV';
                                    
                                }
                                else if (expenseDetail.Utilities__c == 'Furnishing'){
                                    payment.Payment_Reason__c = 'FUR';
                                    
                                }
                                else {
                                    payment.Payment_Reason__c = 'OTHER';
                                    
                                }
                                payment.Account_Number__c = expenseDetail.Account_Number__c;
                                payment.Paid_To_Utility__c = expenseDetail.ERAP_Provider__c;
                                // payment.Payment_Method__c = expenseDetail.ERAP_Provider__r.Payment_Method__c;
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment.Actual_Amount__c = expenseDetail.Verified__c;
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                payment.Paid_to_Type__c = 'Moving Expenses';
                                lstPayments.add(payment);
                            } 
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }
                }
                
              
                if(!lstExpenseDetailsLandlordMiscellaneous.isEmpty()){
                    for(Expense_Detail__c expenseDetail : lstExpenseDetailsLandlordMiscellaneous){
                        if(!setExpenseDetailsWithoutPayment.contains(expenseDetail.Id)){
                            if(expenseDetail.Verified_Requested_Incentive__c != 0){
                                payment = new Payment__c();
                                payment.Case__c = expenseDetail.Case__c;
                                payment.Expense_Detail__c = expenseDetail.Id;
                                payment.Paid_to_Type__c = 'MIS';
                                payment.Payment_Reason__c = 'MIS';
                                if(landlordCase != null){
                                    payment = assignLandlordAttributes(payment,landlordCase);
                                }
                                payment.Tenant__c = paymentCaseVar.Renters_Contact__c;
                                payment.Actual_Amount__c = expenseDetail.Verified_Requested_Incentive__c;
                                if(!isVerifiedAmountValid(expenseDetail.Verified_Requested_Incentive__c)){
                                    return fixMessageExpenseVerifiedAmount(expenseDetail.Name);
                                }
                                payment = assignPaymentAttributes(payment,paymentCaseVar);
                                lstPayments.add(payment);
                            }
                        }
                        else {
                            returnValue += ' There is already a payment to the expense: ' + expenseDetail.Name;
                        }
                    }

                }
                
            }

            if(!lstPayments.isEmpty()){
                Boolean checkPaymentAvailability = false;
                Decimal cap = 0;
                Boolean paymentVerificationStatus = checkPaymentVerificationStatus(landlordCase);
                List<Payment__c> allPaymentsList = new List<Payment__c>();//= Null;
               
                // added bypass logic for system admin
                if(paymentCaseVar.RecordType.Name.equals('RAFT Application') ){//&& !paymentCaseVar.ByPass_Validation_For_Admin__c){
                    cap = getExceedPaymentGenerationCap('RAFT Application');
                    allPaymentsList = getExistingPayments(paymentCaseVar);
                    // if(!existingPaymentList.isEmpty()){
                    //lstPayments.addAll(existingPaymentList);
                    //allPaymentsList.addAll(lstPayments);
                    // }
                    
                    //checkPaymentAvailability = checkPaymentGeneration(cap, lstPayments);
                } else {
                    cap = getExceedPaymentGenerationCap('HomeBASE Application');
                    //checkPaymentAvailability = checkPaymentGeneration(cap, lstPayments);
                }
                Boolean foundExistingPaymentRecord = !allPaymentsList.isEmpty() ? true :false;
                allPaymentsList.addAll(lstPayments);
                checkPaymentAvailability = (!paymentCaseVar.ByPass_Validation_For_Admin__c) ? checkPaymentGeneration(cap, allPaymentsList) : true;
                //Schema.DescribeSObjectResult paymentObjAccessCheck = Payment__c.sObjectType.getDescribe();
                if(Schema.sObjectType.Payment__c.isCreateable()){
                    
                    if(!checkPaymentAvailability){
                        if(paymentCaseVar.RecordType.Name.equals('RAFT Application')){
                            if(foundExistingPaymentRecord){
                                returnValue = 'The total payment amount exceeds the maximum benefit.  Please review past E2E case payments shown on the tenant/homeowner contact.';                 
                            }
                            else{
                                returnValue = 'Payments not generated.In ' + paymentCaseVar.RecordType.Name +' payment cannot exceed ' + cap + '.';
                            }
                        }
                        else{
                            returnValue = 'Payments not generated.In ' + paymentCaseVar.RecordType.Name +' payment cannot exceed ' + cap + '.';
                        }
                    }
                    else if((!paymentCaseVar.Utilities_Only_Case__c) && (checkMissingDocuments(caseId) || checkMissingDocuments(landlordCase.Id))){
                        returnValue = 'Payments not generated.All documents need to be marked as Accepted or Not required before generating the payments.';
                        
                    } else if(checkMissingDocuments(caseId) && paymentCaseVar.Utilities_Only_Case__c){
                        returnValue = 'Payments not generated.All documents need to be marked as Accepted or Not required before generating the payments.';
                    } else if((paymentVerificationStatus!=null) && (!paymentVerificationStatus)){
                        returnValue = 'The payment method must be verified before payments can be generated.';
                    }
                    else if((verifyIncomeDeductionMHDTAandAMI(caseId) != null) && (verifyIncomeDeductionMHDTAandAMI(caseId))){
                        returnValue = 'All incomes/deductions must either be verified or rejected to generate payments.';
                    }
                    else{     
                        insert lstPayments;
                        returnValue = 'Payments generated. Please refresh the page.';
                    }
                }
                else{
                    returnValue = 'You do not have access to create Payments.';
                }
            }
            
            
            return returnValue;
        }
        catch(exception ex){
            CreateLogMessage.logMessageRecord('createPaymentRecord', 'PaymentProcess', ex.getMessage() +'>>Line No.'+ex.getLineNumber(), 'Error');
            returnValue = 'Error occured when creating Payment records .'+ex.getMessage();
            return returnValue;
        }
    }
    // Changes for DHC-4676
    private static Boolean verifyIncomeDeductionMHDTAandAMI(String caseId){
        // Check if any incomes/deductions are not verified
        AggregateResult countNotVerifiedIncomes = [SELECT COUNT(Id) FROM Income__c WHERE Case__c =: caseId AND Verification_Status__c = 'Not Verified' WITH SECURITY_ENFORCED];
        Set<String> setMHDTAverificationStatus = new Set<String>{'Verified by Worker', 'Verified by Automated Service - Green'};
        // If there are unverified incomes/deductions, proceed with MH/DTA and AMI checks
        if((Integer)countNotVerifiedIncomes.get('expr0') > 0) {
            Case caseInfo = [SELECT ID, Record_Type_Name__c, Verification_Status__c, AMI__c FROM Case WHERE ID =: caseId WITH SECURITY_ENFORCED LIMIT 1];
            
            // Check the new logic conditions
            Boolean VerifiedByWorkerWithAMIgreaterThenFifty = setMHDTAverificationStatus.Contains(caseInfo.Verification_Status__c) && caseInfo.AMI__c > 50;
            
            Boolean VerificationRejectedByService = caseInfo.Verification_Status__c == 'Rejected by Automated Service';
            
            // Return true if either condition is met
            If((VerifiedByWorkerWithAMIgreaterThenFifty || VerificationRejectedByService) && caseInfo.Record_Type_Name__c != 'HomeBASE_Application'){
                return true;
            }
        }
        return false;
    }
	// expense Detail Without Payment
    private static Set<String> expenseDetailWithoutPayment(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailsWithoutPayment = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailsWithoutPayment.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailsWithoutPayment;
    }
    
     // month Stipend Breaker
    private static List<String> monthStipendBreaker(String lstStipendMonth){
        List<String> monthStipendSepareted = lstStipendMonth.split(';');
        return monthStipendSepareted;
    }
    // check Payment Generation
    private static Boolean checkPaymentGeneration(Decimal cap, List<Payment__c> lstPayments){
        Decimal sumAllPayments = 0;
        
        for(Payment__c varPayment : lstPayments){
            if(varPayment.Id != NULL){
                sumAllPayments += varPayment.Payment_Amount__c;
            }
            else{
                 sumAllPayments += varPayment.Actual_Amount__c;
            }
        }
        if(sumAllPayments <= cap){
            return true;
        }
        return false;
    }
    
    //DHC-1895 changes start
    public static Boolean checkPaymentVerificationStatus(Case landlordCase){
        Boolean isVerified=null;
        if(landlordCase !=null && landlordCase.Select_Payment_Method__r.Preferred_Method_of_Payment__c !=null && landlordCase.Select_Payment_Method__r.Verification_Status__c!=null){
            if(landlordCase.Select_Payment_Method__r.Preferred_Method_of_Payment__c=='ACH' && (landlordCase.Select_Payment_Method__r.Verification_Status__c =='Verified by Worker' || landlordCase.Select_Payment_Method__r.Verification_Status__c =='Verified by Automated Service - Green' || landlordCase.Select_Payment_Method__r.Verification_Status__c =='Verified by Automated Service - Yellow')){
                isVerified = true;
            }
            else if(landlordCase.Select_Payment_Method__r.Preferred_Method_of_Payment__c=='ACH'){
                isVerified = false;
            }
        }
        return isVerified;
    }
    //DHC-1895 changes ends
    
    // get Exceed Payment Generation Cap
    private static Decimal getExceedPaymentGenerationCap(String caseRecordTypeName){
        return [SELECT Cap__c FROM Exceed_Payment_Generation_Cap__mdt WHERE Case_Record_Type__c =: caseRecordTypeName  
                AND Its_for_payment_generation__c = True WITH SECURITY_ENFORCED LIMIT 1].Cap__c;
    }
    // Check Verified Amount
    private static Boolean isVerifiedAmountValid(Decimal verifiedAmount){
        if(verifiedAmount == null){
            return false;
        }
        return true;
    }
    // fix Message Expense Verified Amount
    private static String fixMessageExpenseVerifiedAmount(String expenseDetailCode){
        return 'The expense ' + expenseDetailCode + ' cannot have a verified amount empty. Please, fix it before try again.';
    }
    // check Missing Documents
    @TestVisible    
    private static Boolean checkMissingDocuments(String caseId){
        AggregateResult countNotAcceptedDoc = [SELECT COUNT(Id) FROM Case_Checklist_Item__c WHERE Case__c =: caseId AND Status__c NOT IN ('Accepted','Not Required') WITH SECURITY_ENFORCED];
        
        if(countNotAcceptedDoc.get('expr0') != null && (Integer)countNotAcceptedDoc.get('expr0') > 0){
            return true;
        }
        return false;
    }
    
    ///// regenerate
    
    
    // made um set for ARR
    // made um set for SEC
    // made um set for FMR
    // made um set for LMR
    // made um set for STP
    //expense Detail Arrerage
    private static Set<String> expenseDetailArrerage(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailArrerage = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') AND Payment_Reason__c = 'ARR' WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailArrerage.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailArrerage;
    }
    // expense Detail Security Deposit
    private static Set<String> expenseDetailSecurityDeposit(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailSecurityDeposit = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') AND Payment_Reason__c = 'SEC' WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailSecurityDeposit.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailSecurityDeposit;
    }
    
    // expense Detail First Month
    private static Set<String> expenseDetailFirstMonth(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailFirstMonth = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') AND Payment_Reason__c = 'FMR' WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailFirstMonth.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailFirstMonth;
    }
    // expense Detail Last Month
    private static Set<String> expenseDetailLastMonth(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailLastMonth = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') AND Payment_Reason__c = 'LMR' WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailLastMonth.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailLastMonth;
    }
    // expense Detail Stipend
    private static Set<String> expenseDetailStipend(String caseId){
        List<String> lstExpenseDetailsAllTypes = new List<String>();
        Set<String> setExpenseDetailStipend = new Set<String>();
        for(Expense_Detail__c expense : [SELECT Id FROM Expense_Detail__c WHERE Case__c = :caseId WITH SECURITY_ENFORCED LIMIT 50000]){
            lstExpenseDetailsAllTypes.add(expense.Id);
        }
        
        for(Payment__c payment : [SELECT Id,Expense_Detail__c FROM Payment__c WHERE Expense_Detail__c IN :lstExpenseDetailsAllTypes AND Status__c NOT IN ('Rejected By Worker','Payment Voided','Payment Returned') AND Payment_Reason__c = 'STP' WITH SECURITY_ENFORCED LIMIT 50000]){
            setExpenseDetailStipend.add(payment.Expense_Detail__c);
        }
        
        return setExpenseDetailStipend;
    }
    // validate Landlord Verification Status
    private static Boolean validateLandlordVerificationStatus(String caseId){
        
        List<Case> lstCase = [SELECT Id, Landlord_Contact__c FROM Case WHERE ParentId =: caseId AND Landlord_Contact__r.Verification_Status__c IN ('Verified by Automated Service - Green', 'Verified by Worker', 'Verified by Automated Service - Yellow') AND IsClosed = false AND RecordType.DeveloperName = 'Landlord_Application' WITH SECURITY_ENFORCED LIMIT 1];
        
        if(lstCase == null || lstCase.isEmpty()){
            return false;
        }
        return true;
    }
    
    // method to get older payment records
    public static List<Payment__c> getExistingPayments(Case paymentCaseVar){
        List<Payment__c> olderPaymentRecords = new List<Payment__c>();
        //   Date Logic needs to implement
        //   Date twelveMonths = Date.today().addDays(-365); 
        Date twelveMonthsAgo = System.today().addMonths(-12);
        Date todaysDate = System.today();
        if(paymentCaseVar.Renters_Contact__c != Null){
            olderPaymentRecords = [select id,Tenant__c, Case__c, Status__c,Actual_Amount__c,Payment_Amount__c,Payment_Date__c from Payment__c 
                                   where Tenant__c= :paymentCaseVar.Renters_Contact__c And (Payment_Date__c >= :twelveMonthsAgo AND Payment_Date__c <= :todaysDate) AND
                                    Status__c in ('Verified By Worker','Submitted for Payment') WITH SECURITY_ENFORCED LIMIT 50000];
            			
            olderPaymentRecords.addAll([select id,Tenant__c, Case__c,Warrant_Date__c, Status__c,Actual_Amount__c,Payment_Amount__c,Payment_Date__c from Payment__c 
                                   where Tenant__c= :paymentCaseVar.Renters_Contact__c And (Warrant_Date__c >= :twelveMonthsAgo AND Warrant_Date__c <= :todaysDate) AND
                                   Status__c in ('Payment Successful','Attempted Recoup - Fraud','Attempted Recoup - Overpayment') WITH SECURITY_ENFORCED LIMIT 50000]);
         
            
            
            if(!olderPaymentRecords.isEmpty()){
                return olderPaymentRecords;
            }
        }
        return olderPaymentRecords;
    }
	// calculate Benefit
    @AuraEnabled(cacheable=true)
    public static Boolean calculateBenefit(Id caseId){
       Boolean limitAvailable = true;
       try{
       Decimal cap = getExceedPaymentGenerationCap('RAFT Application');
       Case tenantCase = [Select Id, Renters_Contact__c from Case where Id = :caseId WITH SECURITY_ENFORCED LIMIT 1];
       List<Payment__c> paymentrecords = getExistingPayments(tenantCase);
       
       if(!paymentrecords.isEmpty()){
        Decimal sumAllPayments = 0;
        
        for(Payment__c varPayment : paymentrecords){
            sumAllPayments += varPayment.Payment_Amount__c;
        }
        
        if(sumAllPayments < cap){
            limitAvailable = true;
        } else{
            limitAvailable = false;
        }
       }
       return  limitAvailable;
       }catch (Exception e) {/*No Proper Error Handling - Added as part of review now fix:Neha*/
            CreateLogMessage.logMessageRecord('ProcessPayment', 'calculateBenefit', e.getMessage() + '>>Line No.' + e.getLineNumber(), 'ERROR');
            return limitAvailable;
        }
    }
	// Check Shared Banking Indicator
    private static Boolean isSharedBankingIndicatorYes(Case varCase){
        if(varCase.Shared_Banking_Indicator__c == 'Yes'){
            return true;
        }
        return false;
    }
	// Check Pallium List Item Completed And Approved
    private static Boolean checkPalliumListItemCompletedAndApproved (Case varCase){
        List<Pallium_List_Item__c> lstPalliumListItem = [SELECT Id, Approval_Status__c
        FROM Pallium_List_Item__c
        WHERE Associated_Case__c =: varCase.Id
        AND Active__c = true
        AND RecordType.DeveloperName = 'Untrusted'
        WITH SECURITY_ENFORCED LIMIT 50000];
        if(!lstPalliumListItem.isEmpty()){
            return true;
        }
        return false;
    }
	// Check Risk Level
    private static Boolean isRiskLevelBlank(Case varCase){
        // add split case check
        if(!String.isBlank(varCase.ParentId)  && (varCase.Parent.Program_Type__c == 'HomeBASE' || varCase.Parent.Program_Type__c == 'RAFT')){
            if(String.isBlank(varCase.Parent.Risk_Level__c)){
                return true;
            }
            return false;
        }

        else{            
            if(String.isBlank(varCase.Risk_Level__c)){
                return true;
            }
            return false;
        }
    }

}