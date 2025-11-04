/**
 * Handler class for Opportunity Product Dynamic Schedules
 * Fixed to properly handle multi-year terms
 * Enhanced with seasonality 
 */
public with sharing class OpportunityProductDynamicScheduleHandler {
    public static boolean skipSchedules=false;
    public static Boolean isHandlerRunning = false;
    

    
    public void handleBeforeSave(List<OpportunityLineItem> newRecords, Map<Id, OpportunityLineItem> oldMap) {

        for(OpportunityLineItem opl: newRecords) {
            System.debug('OpportunityProductDynamicScheduleHandler: Before Save - ' + opl.Id);
            if(opl.Quantity == null && oldMap.get(opl.id).Quantity < 1 && oldMap.get(opl.id).Quantity!=opl.Quantity) {
                //opl.staticReschedule__c = true;
                opl.Refresh_Schedules__c=true;
            }
        }

    }

    /**
     * Main method to handle the after save trigger context
     */
    public void handleAfterSave(List<OpportunityLineItem> newRecords, Map<Id, OpportunityLineItem> oldMap) {
        if (isHandlerRunning) return;
        if (skipSchedules) return;
        isHandlerRunning = true;
        try {
            
            // Collect items that need schedule processing
            List<OpportunityLineItem> recordsToProcess = new List<OpportunityLineItem>();
            Set<Id> opportunityIds = new Set<Id>();
            Set<Id> productIds = new Set<Id>();
            Set<Id> quoteLineIds = new Set<Id>();
            Set<Id> recordIdsToReset = new Set<Id>();
            Set<Id> deleteScheduleIds = new Set<Id>();
            
            // Track records that need Refresh_Schedules__c unchecked
            List<OpportunityLineItem> refreshFlagUpdates = new List<OpportunityLineItem>();
            
            // First pass - identify records and gather IDs
            for (OpportunityLineItem oli : newRecords) {
                OpportunityLineItem oldOli = (oldMap != null) ? oldMap.get(oli.Id) : null;
                // Gather related IDs
                opportunityIds.add(oli.OpportunityId);
                if (oli.Product2Id != null) productIds.add(oli.Product2Id);
                if (oli.SBQQ__QuoteLine__c != null) quoteLineIds.add(oli.SBQQ__QuoteLine__c);
                
                // Check if we need to process this record
                if (isNew(oldOli) || fieldsChangedRequiringProcessing(oli, oldOli)) {
                    recordsToProcess.add(oli);
                    
                    // Check if we need to reset schedules
                    if (fieldsChangedRequiringReset(oli, oldOli)) {
                        recordIdsToReset.add(oli.Id);    
                    }
                    // Track if Refresh_Schedules__c needs to be unchecked
                    if (oli.Refresh_Schedules__c) {
                        refreshFlagUpdates.add(new OpportunityLineItem(
                            Id = oli.Id,
                            Refresh_Schedules__c = false
                        ));
                    }
                }
                else {
                    System.debug('RECORD SKIPPED - NO CHANGES');
                }
            }
            // If no records to process, exit early
            if (recordsToProcess.isEmpty()) {
                return;
            }
            
            // Get related data in bulk
            Map<Id, Opportunity> opportunityMap = getOpportunities(opportunityIds);
            Map<Id, Product2> productMap = getProducts(productIds);
            Map<Id, SBQQ__QuoteLine__c> quoteLineMap = getQuoteLines(quoteLineIds);
            Map<Id, List<Dynamic_Schedule__c>> existingSchedulesMap = getExistingSchedules(recordsToProcess);
            
            // Get all seasonal data needed
            Map<String, Dynamic_Schedule_Season__c> seasonalDataMap = getSeasonalDataMap(opportunityMap, productMap);
            
            // Delete schedules that need reset
            if (!recordIdsToReset.isEmpty()) {    
                deleteSchedules(recordIdsToReset);
                
                // Update staticReschedule__c flag if needed
                List<OpportunityLineItem> rescheduleUpdates = new List<OpportunityLineItem>();
                for (OpportunityLineItem oli : recordsToProcess) {
                    if (oli.staticReschedule__c && recordIdsToReset.contains(oli.Id)) {
                        // Check if we already have an update for this record
                        Boolean hasRefreshUpdate = false;
                        for (OpportunityLineItem refreshUpdate : refreshFlagUpdates) {
                            if (refreshUpdate.Id == oli.Id) {
                                refreshUpdate.staticReschedule__c = false;
                                hasRefreshUpdate = true;
                                break;
                            }
                        }
                        
                        if (!hasRefreshUpdate) {
                            rescheduleUpdates.add(new OpportunityLineItem(
                                Id = oli.Id,
                                staticReschedule__c = false
                            ));
                        }
                    }
                }
                
                if (!rescheduleUpdates.isEmpty()) {
                    try {
                        update rescheduleUpdates;
                    } catch (DmlException e) {
                        System.debug('Error updating rescheduleUpdates: ' + e.getMessage());
                    }
                }
            }
            
            // Process records
            List<Dynamic_Schedule__c> schedulesToInsert = new List<Dynamic_Schedule__c>();
            List<Dynamic_Schedule__c> schedulesToUpdate = new List<Dynamic_Schedule__c>();
            List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
            
            for (OpportunityLineItem oli : recordsToProcess) {
                // Skip if opportunity is bypassed
                Opportunity opp = opportunityMap.get(oli.OpportunityId);
                if (opp == null || opp.Bypass_Dynamic_Scheduling__c) {
                    continue;
                }
                
                OpportunityLineItem oldOli = (oldMap != null) ? oldMap.get(oli.Id) : null;
                
                // Handle term 0 or 1 case
                if (oli.Term_months__c == '0' || oli.Term_months__c == '1') {
                    Date deliveryDate = getDeliveryDate(oli, opp);
                    Dynamic_Schedule__c schedule = createSingleSchedule(oli, deliveryDate);
                    schedulesToInsert.add(schedule);
                    continue;
                }
                
                // Update delivery date and term if needed
                Date deliveryDate = getDeliveryDate(oli, opp);
                Integer termMonths = getTermMonths(oli);
                
                if (oli.Delivery_Date__c == null || String.isBlank(oli.Term_months__c)) {
                    oliToUpdate.add(new OpportunityLineItem(
                        Id = oli.Id,
                        Delivery_Date__c = deliveryDate,
                        Term_months__c = String.valueOf(termMonths)
                    ));
                }
                
                // Check material category and handle accordingly
                Product2 product = productMap.get(oli.Product2Id);
                if (product != null && isCapitalOrBOM(product.Material_Category__c)) {
                    System.debug('OpportunityProductDynamicScheduleHandler: Processing Capital or BOM product - ');
                    // Capital or BOM case
                    List<Dynamic_Schedule__c> existingSchedules = existingSchedulesMap.containsKey(oli.Id) ? 
                        existingSchedulesMap.get(oli.Id) : 
                        new List<Dynamic_Schedule__c>();
                    
                    Decimal scheduledQtySum = 0;
                    for (Dynamic_Schedule__c schedule : existingSchedules) {
                        
                        scheduledQtySum += schedule.Qty_Kits_or_Assets__c;
                    }
                    
                    if (existingSchedules.isEmpty() || recordIdsToReset.contains(oli.Id)){
                        System.debug('OpportunityProductDynamicScheduleHandler: Existing schedules match quantity or need reset');
                        // Insert single schedule
                        Dynamic_Schedule__c schedule = createSingleSchedule(oli, deliveryDate);
                        schedulesToInsert.add(schedule);
                    }else{
                        existingSchedules[0].Qty_Kits_or_Assets__c = oli.Quantity;
                        schedulesToUpdate.add(existingSchedules[0]);
                    }
                } else {
                    // Other material categories - SEASONALITY LOGIC BEGINS HERE       
                    List<Dynamic_Schedule__c> existingSchedules = existingSchedulesMap.containsKey(oli.Id) ? 
                        existingSchedulesMap.get(oli.Id) : 
                        new List<Dynamic_Schedule__c>();
                    
                    // Calculate term in months
                    Integer varCadence = termMonths;
                    Integer monthCount = varCadence;
                    
                    // Determine Every N Months value
                    Integer everyNMonths = (oli.Every_n_Months__c != null && oli.Every_n_Months__c >= 1) ? 
                        Integer.valueOf(oli.Every_n_Months__c) : 1;
                         
                    // Check if schedules exist and not reset
                    if (!existingSchedules.isEmpty() && !recordIdsToReset.contains(oli.Id) && 
                        oldOli != null && oli.Quantity != oldOli.Quantity && !oli.Refresh_Schedules__c) {
                        // This is a quantity change only - update existing schedules with proper weighting               
                        List<Dynamic_Schedule__c> updatedSchedules = updateExistingSchedulesWithWeighting(
                            oli, oldOli, existingSchedules);
                            if(updatedSchedules != null && !updatedSchedules.isEmpty() &&updatedSchedules[0].Id != null) {
                                schedulesToUpdate.addAll(updatedSchedules);
                            }
                            else{
                                  delete existingSchedules;
                                  schedulesToInsert.addAll(updatedSchedules);
                            }
                        
                    } else {
                        // Create new schedules with seasonal distribution (like the flow)            
                        List<Dynamic_Schedule__c> newSchedules = createSeasonalDistributedSchedules(
                            oli, deliveryDate, termMonths, everyNMonths, opportunityMap, productMap, seasonalDataMap);
                        schedulesToInsert.addAll(newSchedules);
                    }
                }
            }
            
            // Perform DML operations in bulk
            if (!oliToUpdate.isEmpty()) {
                update oliToUpdate;
            }
            
            if (!schedulesToInsert.isEmpty()) {  
                insert schedulesToInsert;
            }
            
            if (!schedulesToUpdate.isEmpty()) {  
                System.debug('OpportunityProductDynamicScheduleHandler: Updating existing schedules');        
                update schedulesToUpdate;
            }
            // Update Refresh_Schedules__c flags
            if (!refreshFlagUpdates.isEmpty()) {
                try {
                    update refreshFlagUpdates;
                } catch (DmlException e) {
                    System.debug('Error updating Refresh_Schedules__c flags: ' + e.getMessage());
                }
            }
        } finally {
            isHandlerRunning = false;
        }
        // Fire platform events in bulk
        OpportunityProductDynamicSubflow.fireEvents(newRecords, oldMap);
    }
    
    /**
     * Check if a record is new
     */
    public Boolean isNew(OpportunityLineItem oldRecord) {
        return oldRecord == null;
    }
    
    /**
     * Check if fields changed that require processing
     */
    public Boolean fieldsChangedRequiringProcessing(OpportunityLineItem newOli, OpportunityLineItem oldOli) {   
        if (oldOli == null) return true;
        
        return newOli.Term_months__c != oldOli.Term_months__c ||
            newOli.Delivery_Date__c != oldOli.Delivery_Date__c ||
            newOli.Every_n_Months__c != oldOli.Every_n_Months__c ||
            newOli.Quantity != oldOli.Quantity ||
            newOli.Incremental_Line_Qty_Formula__c != oldOli.Incremental_Line_Qty_Formula__c ||
            newOli.staticReschedule__c || 
            newOli.Refresh_Schedules__c; // Added Refresh_Schedules__c
    }
    
    /**
     * Check if fields changed that require complete reset
     */
    public Boolean fieldsChangedRequiringReset(OpportunityLineItem newOli, OpportunityLineItem oldOli) {     
        if (oldOli == null) return false;
        
        return newOli.Term_months__c != oldOli.Term_months__c ||
            newOli.Delivery_Date__c != oldOli.Delivery_Date__c ||
            newOli.Every_n_Months__c != oldOli.Every_n_Months__c ||
            newOli.Incremental_Line_Qty_Formula__c != oldOli.Incremental_Line_Qty_Formula__c ||
            newOli.staticReschedule__c || 
            newOli.Refresh_Schedules__c; // Added Refresh_Schedules__c
    }
    
    /**
     * Bulk retrieve Opportunities
     */
    public Map<Id, Opportunity> getOpportunities(Set<Id> opportunityIds) {
        if (opportunityIds.isEmpty()) return new Map<Id, Opportunity>();
        
        return new Map<Id, Opportunity>([
            SELECT Id, CloseDate, Account_Geography__c, Bypass_Dynamic_Scheduling__c
            FROM Opportunity
            WHERE Id IN :opportunityIds
        ]);
    }
    
    /**
     * Bulk retrieve Products
     */
    public Map<Id, Product2> getProducts(Set<Id> productIds) {
        if (productIds.isEmpty()) return new Map<Id, Product2>();
        
        return new Map<Id, Product2>([
            SELECT Id, Material_Category__c, GPR_Product_Target__c
            FROM Product2
            WHERE Id IN :productIds
        ]);
    }
    
    /**
     * Bulk retrieve Quote Lines
     */
    public Map<Id, SBQQ__QuoteLine__c> getQuoteLines(Set<Id> quoteLineIds) {
        if (quoteLineIds.isEmpty()) return new Map<Id, SBQQ__QuoteLine__c>();
        
        return new Map<Id, SBQQ__QuoteLine__c>([
            SELECT Id, SBQQ__Quote__r.Contract_Term_months__c
            FROM SBQQ__QuoteLine__c
            WHERE Id IN :quoteLineIds
        ]);
    }
    
    /**
     * Bulk retrieve existing schedules
     */
    public Map<Id, List<Dynamic_Schedule__c>> getExistingSchedules(List<OpportunityLineItem> records) {
        Set<Id> recordIds = new Set<Id>();
        for (OpportunityLineItem oli : records) {
            if (oli.Id != null) {
                recordIds.add(oli.Id);
            }
        }
        
        Map<Id, List<Dynamic_Schedule__c>> schedulesMap = new Map<Id, List<Dynamic_Schedule__c>>();
        
        if (!recordIds.isEmpty()) {
            List<Dynamic_Schedule__c> schedules = [
                SELECT Id, Opportunity_Product__c, Qty_Kits_or_Assets__c, Date__c, Name, CurrencyIsoCode
                FROM Dynamic_Schedule__c
                WHERE Opportunity_Product__c IN :recordIds
            ];
            
            for (Dynamic_Schedule__c schedule : schedules) {
                if (!schedulesMap.containsKey(schedule.Opportunity_Product__c)) {
                    schedulesMap.put(schedule.Opportunity_Product__c, new List<Dynamic_Schedule__c>());
                }
                schedulesMap.get(schedule.Opportunity_Product__c).add(schedule);
            }
        }
        
        return schedulesMap;
    }
    
    /**
     * Bulk delete schedules
     */
    public void deleteSchedules(Set<Id> recordIds) {
        if (recordIds.isEmpty()) return;
        
        delete [
            SELECT Id 
            FROM Dynamic_Schedule__c 
            WHERE Opportunity_Product__c IN :recordIds
        ];
    }
    
    /**
     * Get the bypass flow setting
     */
    public BypassFlow__c getBypassFlowSetting() {
        List<BypassFlow__c> settings = [
            SELECT Id, Name, SkipFlow__c 
            FROM BypassFlow__c 
            WHERE Name = 'OpportunityProductDynamicSchedules' 
            LIMIT 1
        ];
        
        return !settings.isEmpty() ? settings[0] : null;
    }
    
    /**
     * Get a map of seasonal data keyed by Geography + Product Target
     */
    public Map<String, Dynamic_Schedule_Season__c> getSeasonalDataMap(
        Map<Id, Opportunity> oppMap, Map<Id, Product2> productMap) {
        
        Set<String> geographies = new Set<String>();
        Set<String> productTargets = new Set<String>();
        
        for (Opportunity opp : oppMap.values()) {
            if (String.isNotBlank(opp.Account_Geography__c)) {
                geographies.add(opp.Account_Geography__c);
            }
        }
        
        for (Product2 prod : productMap.values()) {
            if (String.isNotBlank(prod.GPR_Product_Target__c)) {
                productTargets.add(prod.GPR_Product_Target__c);
            }
        }
        
        Map<String, Dynamic_Schedule_Season__c> resultMap = new Map<String, Dynamic_Schedule_Season__c>();
        
        if (!geographies.isEmpty() && !productTargets.isEmpty()) {
            List<Dynamic_Schedule_Season__c> seasons = [
                SELECT Id, Geography__c, GPR_Product_Target__c, 
                X01_JAN_Weight__c, X02_FEB_Weight__c, X03_MAR_Weight__c, 
                X04_APR_Weight__c, X05_MAY_Weight__c, X06_JUN_Weight__c,
                X07_JUL_Weight__c, X08_AUG_Weight__c, X09_SEP_Weight__c,
                X10_OCT_Weight__c, X11_NOV_Weight__c, X12_DEC_Weight__c
                FROM Dynamic_Schedule_Season__c
                WHERE Geography__c IN :geographies
                AND GPR_Product_Target__c IN :productTargets
            ];     
            
            for (Dynamic_Schedule_Season__c season : seasons) {
                String key = season.Geography__c + '_' + season.GPR_Product_Target__c;
                resultMap.put(key, season);            
            }
        }
        
        return resultMap;
    }
    
    /**
     * Get the delivery date, defaulting to opportunity close date if not set
     */
    public Date getDeliveryDate(OpportunityLineItem oli, Opportunity opp) {
        if (oli.Delivery_Date__c != null) {
            return oli.Delivery_Date__c;
        } else if (opp != null) {
            return opp.CloseDate;
        }
        return Date.today();
    }
    
    /**
     * Get term months as an integer
     */
    public Integer getTermMonths(OpportunityLineItem oli) {
        return String.isBlank(oli.Term_months__c) ? 12 : Integer.valueOf(oli.Term_months__c);
    }
    
    /**
     * Check if material category is Capital or BOM related
     */
    public Boolean isCapitalOrBOM(String materialCategory) {
        return materialCategory == 'Capital' || 
            materialCategory == 'Capital Accessory' || 
            materialCategory == 'Capital BOM' || 
            materialCategory == 'Initial Order BOM' ||
            materialCategory == 'EPP';
    }
    
    /**
     * Create a single schedule
     */
    public Dynamic_Schedule__c createSingleSchedule(OpportunityLineItem oli, Date deliveryDate) {
        return new Dynamic_Schedule__c(
            CurrencyIsoCode = oli.CurrencyIsoCode,
            Date__c = deliveryDate,
            Name = formatScheduleName(deliveryDate, deliveryDate, 1),
            Opportunity_Product__c = oli.Id,
            Qty_Kits_or_Assets__c = oli.Incremental_Line_Qty_Formula__c
        );
    }
    
    /**
     * Format schedule name
     */
    public String formatScheduleName(Date scheduleDate, Date firstDate, Integer interval) {
        if (scheduleDate == firstDate) {
            // Format first date as "Month Day, Year"
            String[] months = new String[] {
                'January', 'February', 'March', 'April', 'May', 'June',
                'July', 'August', 'September', 'October', 'November', 'December'
            };
            return months[scheduleDate.month() - 1] + ' ' + scheduleDate.day() + ', ' + scheduleDate.year();
        } else {
            // Format as MM/YYYY
            String month = (scheduleDate.month() < 10) ? '0' + scheduleDate.month() : String.valueOf(scheduleDate.month());
            return month + '/' + scheduleDate.year();
        }
    }
    
    /**
     * Add months to a date
     */
    public Date addMonths(Date dt, Integer months) {
        if (dt.month() == 12 && months == 1) {
            return Date.newInstance(dt.year() + 1, 1, 1);
        } else {
            Integer newMonth = Math.mod(dt.month() + months - 1, 12) + 1;
            Integer yearAdjustment = (dt.month() + months - 1) / 12;
            return Date.newInstance(dt.year() + yearAdjustment, newMonth, 1);
        }
    }
    
    /**
     * Calculate total quantity for the entire term period
     * FIXED: Now properly calculates total quantity for multi-year terms
     */
    public Decimal calculateTotalQuantityForTerm(OpportunityLineItem oli, Integer termMonths) {
        
        
        // For terms > 12 months, calculate total quantity based on years
        if (termMonths > 12) {
            Decimal years = termMonths / 12.0;
            Decimal totalQty = oli.Incremental_Line_Qty_Formula__c * years;
            
            return totalQty;
        } else {
            // For terms <= 12 months, use the annual quantity
            
            return oli.Incremental_Line_Qty_Formula__c;
        }
    }
    
    /**
     * Calculate quantity for a schedule
     * FIXED: Now uses total quantity for term instead of just annual quantity
     */
    public Decimal calculateScheduleQuantity(
        OpportunityLineItem oli, Date scheduleDate, 
        Integer termMonths, Integer everyNMonths, Dynamic_Schedule_Season__c seasonData) {    
        
        Boolean useSeasonalData = 
            !oli.Bypass_Seasonal_Scheduling__c && 
            getTermMonths(oli) >= 12 && 
            everyNMonths == 1 && 
            seasonData != null;
        
        // Calculate total quantity for the entire term
        Decimal totalQuantityForTerm = calculateTotalQuantityForTerm(oli, termMonths);
        if (useSeasonalData) {
            // Use seasonal weighting
            String month = (scheduleDate.month() < 10) ? '0' + scheduleDate.month() : String.valueOf(scheduleDate.month());
            Decimal weight = getMonthWeight(month, seasonData) / 100;
            Decimal seasonalQty = oli.Incremental_Line_Qty_Formula__c * weight;      
            return oli.Incremental_Line_Qty_Formula__c * weight;
        } else {
            // Use even distribution across all schedules
            Decimal termMonthsDecimal = termMonths;
            Decimal everyNMonthsDecimal = everyNMonths;
            Decimal rowCountDecimal = Math.ceil(termMonthsDecimal / everyNMonthsDecimal);
            Integer rowCount = Integer.valueOf(rowCountDecimal);
            
            // Divide total quantity by number of schedules
            Decimal dividedQty = totalQuantityForTerm / rowCount;
            
            return dividedQty.setScale(3);
        }
    }
    
    /**
     * Get weight for a specific month from seasonal data
     */
    public Decimal getMonthWeight(String month, Dynamic_Schedule_Season__c seasonData) {
        
        if (seasonData == null) {
            return 8.333;
        }
        
        Decimal weight;
        switch on month {
            when '01' { weight = seasonData.X01_JAN_Weight__c != null ? seasonData.X01_JAN_Weight__c : 8.333; }
            when '02' { weight = seasonData.X02_FEB_Weight__c != null ? seasonData.X02_FEB_Weight__c : 8.333; }
            when '03' { weight = seasonData.X03_MAR_Weight__c != null ? seasonData.X03_MAR_Weight__c : 8.333; }
            when '04' { weight = seasonData.X04_APR_Weight__c != null ? seasonData.X04_APR_Weight__c : 8.333; }
            when '05' { weight = seasonData.X05_MAY_Weight__c != null ? seasonData.X05_MAY_Weight__c : 8.333; }
            when '06' { weight = seasonData.X06_JUN_Weight__c != null ? seasonData.X06_JUN_Weight__c : 8.333; }
            when '07' { weight = seasonData.X07_JUL_Weight__c != null ? seasonData.X07_JUL_Weight__c : 8.333; }
            when '08' { weight = seasonData.X08_AUG_Weight__c != null ? seasonData.X08_AUG_Weight__c : 8.333; }
            when '09' { weight = seasonData.X09_SEP_Weight__c != null ? seasonData.X09_SEP_Weight__c : 8.333; }
            when '10' { weight = seasonData.X10_OCT_Weight__c != null ? seasonData.X10_OCT_Weight__c : 8.333; }
            when '11' { weight = seasonData.X11_NOV_Weight__c != null ? seasonData.X11_NOV_Weight__c : 8.333; }
            when '12' { weight = seasonData.X12_DEC_Weight__c != null ? seasonData.X12_DEC_Weight__c : 8.333; }
            when else { weight = 8.333; } // Default to even distribution (1/12)
        }
        
        return weight;
    }
    
    /**
     * Fire platform event (simulating the subflow in the original flow)
     * This method is maintained for backward compatibility but not used in bulk processing
     */
    public void firePlatformEvent(OpportunityLineItem newRecord, OpportunityLineItem oldRecord) {
        // Call the subflow class that handles the platform event
        OpportunityProductDynamicSubflow.fireEvent(newRecord, oldRecord);
    }
    
    /**
     * Create evenly distributed schedules based on the new algorithm
     * FIXED: Now properly calculates total quantity for multi-year terms
     */
    public List<Dynamic_Schedule__c> createEvenlyDistributedSchedules(
        OpportunityLineItem oli, 
        Date startDate, 
        Integer termMonths, 
        Integer everyNMonths
    ) {
        
        
        // Calculate total quantity for the entire term
        Decimal totalQuantityForTerm = calculateTotalQuantityForTerm(oli, termMonths);
        
        // Use the ScheduleDistributionUtil to create evenly distributed schedules
        List<ScheduleDistributionUtil.ScheduleItem> scheduleItems = 
            ScheduleDistributionUtil.createEvenlyDistributedSchedules(
                Integer.valueOf(totalQuantityForTerm), 
                startDate, 
                termMonths, 
                everyNMonths
            );
        
        
        // Convert to Dynamic_Schedule__c records
        List<Dynamic_Schedule__c> schedules = new List<Dynamic_Schedule__c>();
        
        for (ScheduleDistributionUtil.ScheduleItem item : scheduleItems) {
            Dynamic_Schedule__c schedule = new Dynamic_Schedule__c(
                CurrencyIsoCode = oli.CurrencyIsoCode,
                Date__c = item.scheduleDate,
                Name = formatScheduleName(item.scheduleDate, startDate, item.interval),
                Opportunity_Product__c = oli.Id,
                Qty_Kits_or_Assets__c = item.quantity
            );
            
            
            schedules.add(schedule);
        }
        
        return schedules;
    }
    
    /**
     * Update existing schedules with proper weighting when only quantity changes
     * FIXED: Now handles multi-year terms correctly
     */
    public List<Dynamic_Schedule__c> updateExistingSchedulesWithWeighting(
        OpportunityLineItem newOli, 
        OpportunityLineItem oldOli, 
        List<Dynamic_Schedule__c> existingSchedules
    ) {
        
        List<Dynamic_Schedule__c> schedulesToUpdate = new List<Dynamic_Schedule__c>();
        
        if (oldOli.Quantity == 0 || oldOli.Quantity <1) {
            System.debug('OpportunityProductDynamicScheduleHandler: Old quantity was 0, using even distribution');
            // Cannot calculate weight if old quantity was 0, use even distribution instead
            return createEvenlyDistributedSchedules(
                newOli, 
                getDeliveryDate(newOli, null), 
                getTermMonths(newOli), 
                Integer.valueOf(newOli.Every_n_Months__c)
            );
        }
        
        // Sort schedules by date
        existingSchedules.sort();
        
        // Calculate total of old quantities
        Decimal oldTotal = 0;
        for (Dynamic_Schedule__c schedule : existingSchedules) {
            oldTotal += schedule.Qty_Kits_or_Assets__c;
            
        }
        
        
        // If old total was 0, use even distribution
        if (oldTotal == 0) {
            
            return createEvenlyDistributedSchedules(
                newOli, 
                getDeliveryDate(newOli, null), 
                getTermMonths(newOli), 
                Integer.valueOf(newOli.Every_n_Months__c)
            );
        }
        
        // Calculate the new total quantity for the entire term
        Decimal newTotalQuantity = calculateTotalQuantityForTerm(newOli, getTermMonths(newOli));
        
        
        // Calculate proportional weights and new quantities
        List<Decimal> weights = new List<Decimal>();
        List<Decimal> newQtys = new List<Decimal>();
        
        for (Dynamic_Schedule__c schedule : existingSchedules) {
            Decimal weight = schedule.Qty_Kits_or_Assets__c / oldTotal;
            weights.add(weight);
            Decimal newQty = weight * newTotalQuantity;
            newQtys.add(newQty);
            
            
        }
        
        // Round quantities to integers while preserving total
        List<Integer> roundedQtys = roundQuantities(newQtys, Integer.valueOf(newTotalQuantity));
        
        // Update schedules with new quantities
        for (Integer i = 0; i < existingSchedules.size(); i++) {
            Dynamic_Schedule__c schedule = existingSchedules[i];
            schedule.Qty_Kits_or_Assets__c = roundedQtys[i];
            
            schedulesToUpdate.add(schedule);
        }
        
        return schedulesToUpdate;
    }
    
    /**
     * Round decimal quantities to integers while preserving the total
     */
    public List<Integer> roundQuantities(List<Decimal> quantities, Integer targetTotal) {
        
        
        List<Integer> result = new List<Integer>();
        Integer currentTotal = 0;
        
        // First pass: round down and track total
        for (Decimal qty : quantities) {
            Integer rounded = Math.floor(qty).intValue();
            result.add(rounded);
            currentTotal += rounded;
        }
        
        
        
        // Second pass: distribute remainder
        Integer remainder = targetTotal - currentTotal;
        
        
        if (remainder > 0) {
            // Sort indices by fractional part (descending)
            List<IndexedValue> indexedValues = new List<IndexedValue>();
            
            for (Integer i = 0; i < quantities.size(); i++) {
                Decimal fractionalPart = quantities[i] - Math.floor(quantities[i]);
                indexedValues.add(new IndexedValue(i, fractionalPart));
                
            }
            
            // Sort by fractional part (descending)
            indexedValues.sort();
            
            // Distribute remainder to indices with highest fractional parts
            for (Integer i = 0; i < remainder && i < indexedValues.size(); i++) {
                result[indexedValues[i].index]++;
                
            }
        }
        
        
        return result;
    }
    
    /**
     * Helper class for sorting indices by value
     */
    public class IndexedValue implements Comparable {
        public Integer index;
        public Decimal value;
        
        public IndexedValue(Integer idx, Decimal val) {
            this.index = idx;
            this.value = val;
        }
        
        // Implement the compareTo method for sorting (descending order)
        public Integer compareTo(Object compareTo) {
            IndexedValue compareToValue = (IndexedValue)compareTo;
            
            if (this.value > compareToValue.value) {
                return -1; // This value is greater, so comes first (descending)
            } else if (this.value < compareToValue.value) {
                return 1; // This value is less, so comes after
            } else {
                return 0; // Values are equal
            }
        }
    }
    
    public List<Dynamic_Schedule__c> createSeasonalDistributedSchedules(
        OpportunityLineItem oli, 
        Date startDate, 
        Integer termMonths, 
        Integer everyNMonths,
        Map<Id, Opportunity> opportunityMap,
        Map<Id, Product2> productMap,
        Map<String, Dynamic_Schedule_Season__c> seasonalDataMap
    ) {
        List<Dynamic_Schedule__c> schedules = new List<Dynamic_Schedule__c>();
        
        // Get seasonal data for this opportunity and product
        Opportunity opp = opportunityMap.get(oli.OpportunityId);
        Product2 product = productMap.get(oli.Product2Id);
        Dynamic_Schedule_Season__c seasonData = null;
        
        
        if (opp != null && product != null && 
            String.isNotBlank(opp.Account_Geography__c) && 
            String.isNotBlank(product.GPR_Product_Target__c)) {
            String key = opp.Account_Geography__c + '_' + product.GPR_Product_Target__c;
            seasonData = seasonalDataMap.get(key);
            
        }
        
        // Check if we should use seasonal distribution
        Boolean useSeasonalData = 
            !oli.Bypass_Seasonal_Scheduling__c && 
            termMonths >= 12 && 
            everyNMonths == 1 && 
            seasonData != null;
        
        
        
        if (useSeasonalData) {
            // Use seasonal distribution
            
            return createSeasonalSchedulesWithEndAdjustment(oli, startDate, termMonths, everyNMonths, seasonData);
        } else {
            // Use even distribution (call the existing method that works)
            
            return createEvenlyDistributedSchedules(oli, startDate, termMonths, everyNMonths);
        }
    }
    
    /**
     * Create schedules using seasonal weighting
     * FIXED: Now properly handles multi-year terms with seasonal distribution
     */
    /**
     * Create schedules using seasonal weighting
     * FIXED: Now properly handles multi-year terms with seasonal distribution
     */
    public List<Dynamic_Schedule__c> createSeasonalSchedulesWithEndAdjustment(
    OpportunityLineItem oli, 
    Date startDate, 
    Integer termMonths, 
    Integer everyNMonths,
    Dynamic_Schedule_Season__c seasonData
) {
    
    
    List<Dynamic_Schedule__c> schedules = new List<Dynamic_Schedule__c>();
    
    // Calculate total quantity for the entire term
    Decimal totalQuantityForTerm = calculateTotalQuantityForTerm(oli, termMonths);
    
    
    // Calculate number of schedules
    Decimal rowCountDecimal = Math.ceil(Decimal.valueOf(termMonths) / everyNMonths);
    Integer rowCount = Integer.valueOf(rowCountDecimal);
    
    Date currentScheduleDate = startDate;
    List<Decimal> decimalQuantities = new List<Decimal>();
    List<Date> scheduleDates = new List<Date>();
    
    // First pass: calculate all quantities with seasonal weights
    for (Integer i = 0; i < rowCount; i++) {
        String monthStr = (currentScheduleDate.month() < 10) ? 
            '0' + currentScheduleDate.month() : 
            String.valueOf(currentScheduleDate.month());
        
        Decimal weight = getMonthWeight(monthStr, seasonData) / 100;
        
        // Calculate quantity for this schedule
        Decimal scheduleQty;
        if (termMonths <= 12) {
            // For single year, distribute total quantity
            scheduleQty = totalQuantityForTerm * weight;
        } else {
            // For multi-year, use annual quantity with weight
            scheduleQty = oli.Incremental_Line_Qty_Formula__c * weight * everyNMonths;
        }
        
        decimalQuantities.add(scheduleQty);
        scheduleDates.add(currentScheduleDate);
        
        if (i < rowCount - 1) {
            currentScheduleDate = addMonths(currentScheduleDate, everyNMonths);
        }
    }
    
    // Round all quantities while preserving total
    List<Integer> roundedQuantities = roundQuantities(
        decimalQuantities, 
        Integer.valueOf(totalQuantityForTerm)
    );
    
    // Create schedules with rounded quantities
    for (Integer i = 0; i < scheduleDates.size(); i++) {
        Dynamic_Schedule__c schedule = new Dynamic_Schedule__c();
        schedule.CurrencyIsoCode = oli.CurrencyIsoCode;
        schedule.Date__c = scheduleDates[i];
        schedule.Name = formatScheduleName(scheduleDates[i], startDate, i + 1);
        schedule.Opportunity_Product__c = oli.Id;
        schedule.Qty_Kits_or_Assets__c = roundedQuantities[i];
        
        schedules.add(schedule);
    }
    
    return schedules;}
}