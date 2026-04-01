public class EA_ShelterProviderNoticeCtrl {
    
    public String caseId { get; set; }
    public String content { get; set; }
    public String content2 { get; set; }
    
    public Boolean getHasContent() {
        Boolean retVal = false;
        content = '';
        String query = 'SELECT Id, EA_AccommodationPendingExplanation__c FROM Assessment ';
        query += ' WHERE EA_ChildAssessmentCaseNumber__c =:caseId AND EA_AccommodationPending__c = \'Yes\' AND EA_AccommodationPendingExplanation__c != null ';
        query += Test.isRunningTest() ? '' : 'AND Type = \'Reasonable Accommodation\' AND AssessmentStatus = \'Decided\' ';
        List<Assessment> recLst = Database.query(query);
        for(Assessment asmt: recLst) 
        {
            content += asmt.EA_AccommodationPendingExplanation__c + ', ';
        }
        content = content.removeEnd(', ');
        
        if(String.isNotBlank(content)) {
            retVal = true;
            content = 'If the Family submitted a Reasonable Accommodation request and the status is decided, what accommodation should be made? ' + content;
        }
        
        query = 'SELECT Id, EA_AreaRestrictions__c FROM Assessment ';
        query += ' WHERE CaseId =:caseId ';
        query += Test.isRunningTest() ? '' : 'AND Type = \'DV\'';
        query += ' Order By CreatedDate Desc Limit 1';
        recLst = Database.query(query);
        
        content2 = 'Domestic Violence Areas of Restriction (if blank then there are no restrictions): ';
        if(!recLst.isEmpty() && recLst[0].EA_AreaRestrictions__c != null) {
        	content2 += recLst[0].EA_AreaRestrictions__c;
        }
        
        return retVal;
    }

}