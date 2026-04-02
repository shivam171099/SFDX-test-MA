//Trigger on contentVersion
trigger ConventVersionTrigger on ContentVersion ( after insert ) { 

    List < ContentDocumentLink > listCDLs = new List < ContentDocumentLink >();
    Map<String, String> mapCaseNumber = new Map<String,String>();
    
    for ( ContentVersion objCV : trigger.new ) {
        if ( String.isNotBlank( objCV.Guest_Record_fileupload__c ) || String.isNotBlank( objCV.Anonymous_fileupload__c )   ) {
            String caseNumber = objCV.Guest_Record_fileupload__c;
            String contentDocumentId = objCV.ContentDocumentId;
            String anonymousCaseId = objCV.Anonymous_fileupload__c;
            
            String titleprefix = '';
            if(anonymousCaseId != null){
                 if(anonymousCaseId.indexOf('-') == 18 ){
                titleprefix =  anonymousCaseId.split('-', 2) [1];
                anonymousCaseId =  anonymousCaseId.split('-', 2) [0];
                }
            }
           if(caseNumber != null){
                if(caseNumber.indexOf('-') == 8 ){
                    titleprefix =  caseNumber.split('-', 2) [1];
                    caseNumber =  caseNumber.split('-', 2) [0];
                }
                else if(caseNumber.indexOf('-') <= 12 && caseNumber.indexOf('-') > 0){ // eto case number
                    titleprefix =  caseNumber.split('-', 2) [1];
                    caseNumber =  caseNumber.split('-', 2) [0];
                }
           }
            String newTitle = null;
            if(titleprefix  != null && titleprefix != ''){
                newTitle =  titleprefix +'-' + objCV.Title;
            }
            if(newTitle.length()>80){
                newTitle = newTitle.left(77)+'...';
            }
            
            Map<String, Object> params = new Map<String, Object>();
            Map<String,String> caseMap = new Map<String,String>();
            if(caseNumber != null){
                params.put('caseNumber',caseNumber);}
            
            if(newTitle != null){
                params.put('newTitle',newTitle);
                caseMap.put('newTitle',newTitle); //DHC-5167
            }
            
            if(anonymousCaseId != null){
                params.put('anonymousCaseId',anonymousCaseId);
             }
             params.put('ContentDocumentId',contentDocumentId);
             //DHC-4286
             if('Hardship'.equalsignoreCase(titleprefix)){
                 caseMap.put('checkHardShip',titleprefix);      
             }
             Flow.Interview anonymousLandlord =  new Flow.Interview.GetRecordAnonymousLandlordCall2(params);
             anonymousLandlord.start();
                
             if(objCV.CreatedByName__c == 'Apply Housing Help MA Site Guest User' && String.isNotBlank( objCV.Guest_Record_fileupload__c )){
                    
                    caseMap.put('caseNumber', caseNumber);
                    Flow.Interview.createTaskforDocumentReview createTask = new Flow.Interview.createTaskforDocumentReview(caseMap);
                    createTask.start();
             }   
                
            }    
        }
    
}