public class ApprovalRequestsProductTriggerHandler extends TriggerHandler {

    public override void beforeInsert(){
       updatePartitionPrice();
    }
    public override void beforeUpdate(){
        updatePartitionPrice();
    }
    
    
    public void updatePartitionPrice(){
        
        Set<ID> productIds = new Set<ID>();
        List<PricebookEntry> pbEntriesList = new List<PricebookEntry>();
        
        for(Approval_Requests_Product__c apr : (List<Approval_Requests_Product__c>)Trigger.new){
            productIds.add(apr.Product__c);
        }
        
        List<Pricebook2> jpnPriceBook = new List<Pricebook2>([SELECT ID, Name FROM Pricebook2 WHERE Name = 'Abbott Japan Pricebook' LIMIT 1]);
        if(!jpnPriceBook.isEmpty()){
            pbEntriesList = [SELECT ID, UnitPrice,Pricebook2Id,Product2Id, ProductCode FROM PricebookEntry WHERE Pricebook2Id =: jpnPriceBook[0].Id AND Product2Id IN: productIds];
            
            for(Approval_Requests_Product__c appReq : (List<Approval_Requests_Product__c>)Trigger.new){
                for(PricebookEntry priceEntry : pbEntriesList){
                   if(priceEntry.ProductCode!=null ){
                    if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='191000J'){
                        appReq.Normal_Unified_Partition_Price__c = 123000;
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='191000J'){
                        appReq.Normal_Unified_Partition_Price__c = 127000; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='191000J'){
                        appReq.Normal_Unified_Partition_Price__c = 130000;
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='190000J'){
                        appReq.Normal_Unified_Partition_Price__c = 123000; 
                     }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='190000J'){
                        appReq.Normal_Unified_Partition_Price__c = 127000; 
                       }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='190000J'){
                        appReq.Normal_Unified_Partition_Price__c = 130000;
                       }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='192000J'){
                        appReq.Normal_Unified_Partition_Price__c = 123000;
                       }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='192000J'){
                        appReq.Normal_Unified_Partition_Price__c = 127000;
                       }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='192000J'){
                        appReq.Normal_Unified_Partition_Price__c = 130000;
                      }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='AF41FK10A'){
                        appReq.Normal_Unified_Partition_Price__c = 14000; 
                      } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='AF41FK10A'){
                        appReq.Normal_Unified_Partition_Price__c = 14000;
                      } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='AF41FK10A'){
                        appReq.Normal_Unified_Partition_Price__c = 14000; 
                     } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='AF41FK12A'){
                        appReq.Normal_Unified_Partition_Price__c = 560; 
                    } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='AF41FK12A'){
                        appReq.Normal_Unified_Partition_Price__c = 560;
                    } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='AF41FK12A'){
                        appReq.Normal_Unified_Partition_Price__c = 560;
                    } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='AF41FK17A'){
                        appReq.Normal_Unified_Partition_Price__c = 5600; 
                    } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='AF41FK17A'){
                        appReq.Normal_Unified_Partition_Price__c = 5600; 
                    } else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='AF41FK17A'){
                        appReq.Normal_Unified_Partition_Price__c = 5600; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='NAT000J'){
                             appReq.Normal_Unified_Partition_Price__c = 1200000;
                        
                        if(appReq.Select_Campaign__c == 'IDN 2nd Instr'){
                            appReq.Special_Discount_Price__c = 830000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 2 Units'){
                             appReq.Special_Discount_Price__c = 1015000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 3 Units'){
                             appReq.Special_Discount_Price__c = 953333; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 4 Units'){
                             appReq.Special_Discount_Price__c = 922500; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 5 Units'){
                             appReq.Special_Discount_Price__c = 904000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 6 Units'){
                             appReq.Special_Discount_Price__c = 891667; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 7 Units'){
                             appReq.Special_Discount_Price__c = 882857; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 8 Units'){
                             appReq.Special_Discount_Price__c = 876250; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 9 Units'){
                             appReq.Special_Discount_Price__c = 871111; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 10 Units'){
                             appReq.Special_Discount_Price__c = 867000; 
                        }else if(appReq.Select_Campaign__c == 'IDN bulk Order 11+'){
                             appReq.Special_Discount_Price__c = 840000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New order 1 unit'){
                             appReq.Special_Discount_Price__c = 1100000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 2 units'){
                             appReq.Special_Discount_Price__c = 965000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 3 units'){
                             appReq.Special_Discount_Price__c = 920000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 4 units'){
                             appReq.Special_Discount_Price__c = 897500; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 5 units'){
                             appReq.Special_Discount_Price__c = 884000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 6 units'){
                             appReq.Special_Discount_Price__c = 875000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 7 units'){
                             appReq.Special_Discount_Price__c = 868571; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 8 units'){
                             appReq.Special_Discount_Price__c = 863750; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 9 units'){
                             appReq.Special_Discount_Price__c = 860000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 10 units'){
                             appReq.Special_Discount_Price__c = 857000; 
                        }
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='NAT000J'){
                        appReq.Normal_Unified_Partition_Price__c = 1250000;
                          if(appReq.Select_Campaign__c == 'IDN 2nd Instr'){
                            appReq.Special_Discount_Price__c = 830000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 2 Units'){
                             appReq.Special_Discount_Price__c = 1040000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 3 Units'){
                             appReq.Special_Discount_Price__c = 970000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 4 Units'){
                             appReq.Special_Discount_Price__c = 935000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 5 Units'){
                             appReq.Special_Discount_Price__c = 914000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 6 Units'){
                             appReq.Special_Discount_Price__c = 900000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 7 Units'){
                             appReq.Special_Discount_Price__c = 890000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 8 Units'){
                             appReq.Special_Discount_Price__c = 882500; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 9 Units'){
                             appReq.Special_Discount_Price__c = 876667; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 10 Units'){
                             appReq.Special_Discount_Price__c = 872000; 
                        }else if(appReq.Select_Campaign__c == 'IDN bulk Order 11+'){
                             appReq.Special_Discount_Price__c = 875000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New order 1 unit'){
                             appReq.Special_Discount_Price__c = 1100000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 2 units'){
                             appReq.Special_Discount_Price__c = 965000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 3 units'){
                             appReq.Special_Discount_Price__c = 920000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 4 units'){
                             appReq.Special_Discount_Price__c = 897500; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 5 units'){
                             appReq.Special_Discount_Price__c = 884000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 6 units'){
                             appReq.Special_Discount_Price__c = 875000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 7 units'){
                             appReq.Special_Discount_Price__c = 868571; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 8 units'){
                             appReq.Special_Discount_Price__c = 863750; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 9 units'){
                             appReq.Special_Discount_Price__c = 860000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 10 units'){
                             appReq.Special_Discount_Price__c = 857000; 
                        }
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='NAT000J'){
                        appReq.Normal_Unified_Partition_Price__c = 1300000;
                         if(appReq.Select_Campaign__c == 'IDN 2nd Instr'){
                            appReq.Special_Discount_Price__c = 830000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 2 Units'){
                             appReq.Special_Discount_Price__c = 1065000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 3 Units'){
                             appReq.Special_Discount_Price__c = 986667; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 4 Units'){
                             appReq.Special_Discount_Price__c = 947500; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 5 Units'){
                             appReq.Special_Discount_Price__c = 924000; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 6 Units'){
                             appReq.Special_Discount_Price__c = 908333; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 7 Units'){
                             appReq.Special_Discount_Price__c = 897143; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 8 Units'){
                             appReq.Special_Discount_Price__c = 888750; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 9 Units'){
                             appReq.Special_Discount_Price__c = 882222; 
                        }else if(appReq.Select_Campaign__c == 'IDN New bulk Order 10 Units'){
                             appReq.Special_Discount_Price__c = 877000; 
                        }else if(appReq.Select_Campaign__c == 'IDN bulk Order 11+'){
                             appReq.Special_Discount_Price__c = 910000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New order 1 unit'){
                             appReq.Special_Discount_Price__c = 1100000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 2 units'){
                             appReq.Special_Discount_Price__c = 965000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 3 units'){
                             appReq.Special_Discount_Price__c = 920000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 4 units'){
                             appReq.Special_Discount_Price__c = 897500; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 5 units'){
                             appReq.Special_Discount_Price__c = 884000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 6 units'){
                             appReq.Special_Discount_Price__c = 875000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 7 units'){
                             appReq.Special_Discount_Price__c = 868571; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 8 units'){
                             appReq.Special_Discount_Price__c = 863750; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 9 units'){
                             appReq.Special_Discount_Price__c = 860000; 
                        }else if(appReq.Select_Campaign__c == '1st Anniv. IDN New bulk order 10 units'){
                             appReq.Special_Discount_Price__c = 857000; 
                        }
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='41FK11'){
                        appReq.Normal_Unified_Partition_Price__c = 17250; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='41FK11'){
                        appReq.Normal_Unified_Partition_Price__c = 17500; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='41FK11'){
                        appReq.Normal_Unified_Partition_Price__c = 17750; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='41FK10'){
                        appReq.Normal_Unified_Partition_Price__c = 17250; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='41FK10'){
                        appReq.Normal_Unified_Partition_Price__c = 17500; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='41FK10'){
                        appReq.Normal_Unified_Partition_Price__c = 17750; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='41FK17'){
                        appReq.Normal_Unified_Partition_Price__c = 6900; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='41FK17'){
                        appReq.Normal_Unified_Partition_Price__c = 7000; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='41FK17'){
                        appReq.Normal_Unified_Partition_Price__c = 7100; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 1' && priceEntry.ProductCode =='41FK12'){
                        appReq.Normal_Unified_Partition_Price__c = 750; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 2' && priceEntry.ProductCode =='41FK12'){
                        appReq.Normal_Unified_Partition_Price__c = 760; 
                    }else if(appReq.Product__c == priceEntry.Product2Id && appReq.Tier__c == 'Tier 3' && priceEntry.ProductCode =='41FK12'){
                        appReq.Normal_Unified_Partition_Price__c = 770;
                    }else if(appReq.Product__c == priceEntry.Product2Id && (priceEntry.ProductCode !='NAT000J' || priceEntry.ProductCode !='41FK11'|| priceEntry.ProductCode !='41FK10' ||priceEntry.ProductCode !='191000J' || priceEntry.ProductCode !='41FK17')){
                        appReq.Normal_Unified_Partition_Price__c = priceEntry.UnitPrice;
                      } 
                   }else if(appReq.Product__c == priceEntry.Product2Id){
                        appReq.Normal_Unified_Partition_Price__c = priceEntry.UnitPrice;
                   }
                   
                } 
               }
            }
        }
   }