@isTest
public class ScheduleExceedsSLABatchTest {
	
    static testMethod void testMethod1(){
        Test.StartTest();
			ScheduleExceedsSLABatch objScheduleExceedsSLABatch = new ScheduleExceedsSLABatch();
        	String sch = '0 25 2 1/1 * ? *';
			system.schedule('Exceeds_SLA', sch, objScheduleExceedsSLABatch);
        Test.stopTest();	
    }
}