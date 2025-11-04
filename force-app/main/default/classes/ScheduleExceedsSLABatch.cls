global class ScheduleExceedsSLABatch implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
         
        // We now call the batch class to be scheduled
        MarkExeedsSLACheckedafter24hoursBatch b = new MarkExeedsSLACheckedafter24hoursBatch ();
       
        //Parameters of ExecuteBatch(context,BatchSize)
        database.executebatch(b,200);
    }
   
}