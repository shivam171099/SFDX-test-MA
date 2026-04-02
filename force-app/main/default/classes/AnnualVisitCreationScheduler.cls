/*
------------------------------------------------
* @NAME             :   AnnualVisitCreationScheduler 
* @DESCRIPTION      :   Schedulables annual visits for units
* @AUTHOR           :   Sunitha Silimarthu
* @DATE             :   11/11/2025(DD/MM/YYYY)
* - - - - - - - - - - ---------------------------
*/
public class AnnualVisitCreationScheduler implements Schedulable {
    //Invokes AnnualVisitCreationBatch 
    public void execute(SchedulableContext sc) {
       AnnualVisitCreationBatch batchJob = new AnnualVisitCreationBatch();
       Database.executeBatch(batchJob);
    }

}