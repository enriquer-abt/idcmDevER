trigger CPQChannelPriceFloorTrigger on CPQ_Channel_Price_Floor__c (after insert) {
   UpdateGearsetExternalIdHandler.updateGearSetExternalId(Trigger.new);
}