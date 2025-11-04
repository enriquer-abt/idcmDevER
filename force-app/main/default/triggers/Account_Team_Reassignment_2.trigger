trigger Account_Team_Reassignment_2 on Account (after insert, after update, before update) {

     Account_Team_Reassignment_2Handler handler=new Account_Team_Reassignment_2Handler();
    //handler.run();
    if(Trigger.isBefore)
    {   
        if(Trigger.isUpdate){
            //handler.Wellness_Check_Update(Trigger.New, Trigger.oldMap);
        }
}
}