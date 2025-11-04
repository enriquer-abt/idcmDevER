trigger ProductRuleTrigger on SBQQ__ProductRule__c (before insert,after insert,before update, before delete) {
    public static boolean skiplogic=false;
    if(skiplogic==true){
        return;
    }
    if(trigger.isAfter){
        UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);}
}