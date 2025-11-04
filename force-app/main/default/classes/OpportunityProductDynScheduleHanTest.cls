@isTest
public class OpportunityProductDynScheduleHanTest {
@testSetup
    static void setupTestData() {
        // Create test account
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        
        // Update account with geography
        update testAccount;
        
        List<Product2> products = new List<Product2>();
        
        Product2 prod1 = new Product2(Name = 'Laptop X200', ProductCode = 'XCCC200', Family = 'AFINION',
                MPA_ROI_Addend__c = 10, IsActive = true
                ,Material_Category__c = 'Capital');
        products.add(prod1);
        Product2 prod2 = new Product2(Name = 'Laptop X200', ProductCode = 'XCCC201', Family = 'AFINION',
                MPA_ROI_Addend__c = 10, IsActive = true
                ,Material_Category__c = 'Capital');
       
        products.add(prod2);
        
        insert products;
        
        // Create PricebookEntry
        Id pricebookId = Test.getStandardPricebookId();
        
        List<PricebookEntry> pbes = new List<PricebookEntry>();
        for(Product2 prod : products) {
            pbes.add(new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = prod.Id,
                UnitPrice = 100.00,
                IsActive = true
            ));
        }
        insert pbes;
        
        // Create Opportunity
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = testAccount.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            
            Bypass_Dynamic_Scheduling__c = false
        );
        insert opp;
        
        // Create seasonal data
        Dynamic_Schedule_Season__c seasonData = new Dynamic_Schedule_Season__c(
            Geography__c = 'USA',
            GPR_Product_Target__c = 'Target B',
            X01_JAN_Weight__c = 10.0,
            X02_FEB_Weight__c = 8.0,
            X03_MAR_Weight__c = 9.0,
            X04_APR_Weight__c = 8.0,
            X05_MAY_Weight__c = 7.0,
            X06_JUN_Weight__c = 6.0,
            X07_JUL_Weight__c = 6.0,
            X08_AUG_Weight__c = 7.0,
            X09_SEP_Weight__c = 8.0,
            X10_OCT_Weight__c = 9.0,
            X11_NOV_Weight__c = 10.0,
            X12_DEC_Weight__c = 12.0
        );
        insert seasonData;
    }
    
    // Test 1: Test isNew method
    @isTest
    static void testIsNewMethod() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Test.startTest();
        // Test with null (new record)
        System.assertEquals(true, handler.isNew(null), 'Should return true for new record');
        
        // Test with existing record
        OpportunityLineItem existingOli = new OpportunityLineItem();
        System.assertEquals(false, handler.isNew(existingOli), 'Should return false for existing record');
        Test.stopTest();
    }
    
    // Test 2: Test fieldsChangedRequiringProcessing method
    @isTest
    static void testFieldsChangedRequiringProcessing() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        OpportunityLineItem oldOli = new OpportunityLineItem(
            Term_months__c = '12',
            Delivery_Date__c = Date.today(),
            Every_n_Months__c = 1,
            Quantity = 100,
            staticReschedule__c = false,
            Refresh_Schedules__c = false
        );
        
        OpportunityLineItem newOli = oldOli.clone();
        
        Test.startTest();
        // Test no changes
        System.assertEquals(false, handler.fieldsChangedRequiringProcessing(newOli, oldOli), 
            'Should return false when no fields changed');
        
        // Test Term_months__c change
        newOli.Term_months__c = '24';
        System.assertEquals(true, handler.fieldsChangedRequiringProcessing(newOli, oldOli), 
            'Should return true when Term_months__c changed');
        
        // Reset and test Delivery_Date__c change
        newOli = oldOli.clone();
        newOli.Delivery_Date__c = Date.today().addDays(10);
        System.assertEquals(true, handler.fieldsChangedRequiringProcessing(newOli, oldOli), 
            'Should return true when Delivery_Date__c changed');
        
        // Reset and test Quantity change
        newOli = oldOli.clone();
        newOli.Quantity = 200;
        System.assertEquals(true, handler.fieldsChangedRequiringProcessing(newOli, oldOli), 
            'Should return true when Quantity changed');
        
        // Test with null old record (new record)
        System.assertEquals(true, handler.fieldsChangedRequiringProcessing(newOli, null), 
            'Should return true for new record');
        Test.stopTest();
    }
    
    // Test 3: Test fieldsChangedRequiringReset method
    @isTest
    static void testFieldsChangedRequiringReset() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        OpportunityLineItem oldOli = new OpportunityLineItem(
            Term_months__c = '12',
            Delivery_Date__c = Date.today(),
            Every_n_Months__c = 1,
            Quantity = 100,
            staticReschedule__c = false,
            Refresh_Schedules__c = false
        );
        
        OpportunityLineItem newOli = oldOli.clone();
        
        Test.startTest();
        // Test no changes requiring reset
        System.assertEquals(false, handler.fieldsChangedRequiringReset(newOli, oldOli), 
            'Should return false when no reset fields changed');
        
        // Test quantity change only (should not require reset)
        newOli.Quantity = 200;
        System.assertEquals(false, handler.fieldsChangedRequiringReset(newOli, oldOli), 
            'Should return false when only quantity changed');
        
        // Test Term_months__c change (requires reset)
        newOli = oldOli.clone();
        newOli.Term_months__c = '24';
        System.assertEquals(true, handler.fieldsChangedRequiringReset(newOli, oldOli), 
            'Should return true when Term_months__c changed');
        
        // Test staticReschedule__c flag
        newOli = oldOli.clone();
        newOli.staticReschedule__c = true;
        System.assertEquals(true, handler.fieldsChangedRequiringReset(newOli, oldOli), 
            'Should return true when staticReschedule__c is true');
        
        // Test with null old record
        System.assertEquals(false, handler.fieldsChangedRequiringReset(newOli, null), 
            'Should return false for new record');
        Test.stopTest();
    }
    
    // Test 4: Test getDeliveryDate method
    @isTest
    static void testGetDeliveryDate() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Opportunity opp = [SELECT Id, CloseDate FROM Opportunity LIMIT 1];
        
        Test.startTest();
        // Test with OLI delivery date set
        OpportunityLineItem oli1 = new OpportunityLineItem(
            Delivery_Date__c = Date.today().addDays(15)
        );
        System.assertEquals(Date.today().addDays(15), handler.getDeliveryDate(oli1, opp), 
            'Should return OLI delivery date when set');
        
        // Test with no OLI delivery date, use opportunity close date
        OpportunityLineItem oli2 = new OpportunityLineItem();
        System.assertEquals(opp.CloseDate, handler.getDeliveryDate(oli2, opp), 
            'Should return opportunity close date when OLI delivery date is null');
        
        // Test with both null
        System.assertEquals(Date.today(), handler.getDeliveryDate(oli2, null), 
            'Should return today when both dates are null');
        Test.stopTest();
    }
    
    // Test 5: Test getTermMonths method
    @isTest
    static void testGetTermMonths() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Test.startTest();
        // Test with valid term
        OpportunityLineItem oli1 = new OpportunityLineItem(Term_months__c = '24');
        System.assertEquals(24, handler.getTermMonths(oli1), 'Should return 24 months');
        
        // Test with blank term
        OpportunityLineItem oli2 = new OpportunityLineItem(Term_months__c = '');
        System.assertEquals(12, handler.getTermMonths(oli2), 'Should default to 12 months');
        
        // Test with null term
        OpportunityLineItem oli3 = new OpportunityLineItem();
        System.assertEquals(12, handler.getTermMonths(oli3), 'Should default to 12 months for null');
        Test.stopTest();
    }
    
    // Test 6: Test isCapitalOrBOM method
    @isTest
    static void testIsCapitalOrBOM() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Test.startTest();
        System.assertEquals(true, handler.isCapitalOrBOM('Capital'), 'Should return true for Capital');
        System.assertEquals(true, handler.isCapitalOrBOM('Capital Accessory'), 'Should return true for Capital Accessory');
        System.assertEquals(true, handler.isCapitalOrBOM('Capital BOM'), 'Should return true for Capital BOM');
        System.assertEquals(true, handler.isCapitalOrBOM('Initial Order BOM'), 'Should return true for Initial Order BOM');
        System.assertEquals(true, handler.isCapitalOrBOM('EPP'), 'Should return true for EPP');
        System.assertEquals(false, handler.isCapitalOrBOM('Regular'), 'Should return false for Regular');
        System.assertEquals(false, handler.isCapitalOrBOM(null), 'Should return false for null');
        Test.stopTest();
    }
    
    // Test 7: Test formatScheduleName method
    @isTest
    static void testFormatScheduleName() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Date firstDate = Date.newInstance(2024, 1, 15);
        Date laterDate = Date.newInstance(2024, 3, 1);
        
        Test.startTest();
        // Test first schedule name format
        String firstName = handler.formatScheduleName(firstDate, firstDate, 1);
        System.assertEquals('January 15, 2024', firstName, 'First schedule should have full date format');
        
        // Test subsequent schedule name format
        String laterName = handler.formatScheduleName(laterDate, firstDate, 3);
        System.assertEquals('03/2024', laterName, 'Later schedules should have MM/YYYY format');
        Test.stopTest();
    }
    
    // Test 8: Test addMonths method
    @isTest
    static void testAddMonths() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Test.startTest();
        // Test regular month addition
        Date date1 = Date.newInstance(2024, 5, 15);
        Date result1 = handler.addMonths(date1, 3);
        System.assertEquals(Date.newInstance(2024, 8, 1), result1, 'Should add 3 months correctly');
        
        // Test year boundary
        Date date2 = Date.newInstance(2024, 12, 15);
        Date result2 = handler.addMonths(date2, 1);
        System.assertEquals(Date.newInstance(2025, 1, 1), result2, 'Should handle year boundary correctly');
        
        // Test multiple years
        Date date3 = Date.newInstance(2024, 11, 15);
        Date result3 = handler.addMonths(date3, 14);
        System.assertEquals(Date.newInstance(2026, 1, 1), result3, 'Should handle multiple year addition');
        Test.stopTest();
    }
    
    // Test 9: Test calculateTotalQuantityForTerm method
    // @isTest
    // static void testCalculateTotalQuantityForTerm() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         //Incremental_Line_Qty_Formula__c = 1200 // Annual quantity
    //     );
        
    //     Test.startTest();
    //     // Test single year (12 months)
    //     Decimal qty12 = handler.calculateTotalQuantityForTerm(oli, 12);
    //     System.assertEquals(1200, qty12, 'Should return annual quantity for 12 months');
        
    //     // Test less than a year
    //     Decimal qty6 = handler.calculateTotalQuantityForTerm(oli, 6);
    //     System.assertEquals(1200, qty6, 'Should return annual quantity for terms <= 12 months');
        
    //     // Test multi-year (24 months)
    //     Decimal qty24 = handler.calculateTotalQuantityForTerm(oli, 24);
    //     System.assertEquals(2400, qty24, 'Should return 2x annual quantity for 24 months');
        
    //     // Test multi-year (36 months)
    //     Decimal qty36 = handler.calculateTotalQuantityForTerm(oli, 36);
    //     System.assertEquals(3600, qty36, 'Should return 3x annual quantity for 36 months');
    //     Test.stopTest();
    // }
    
    // Test 10: Test getMonthWeight method
    @isTest
    static void testGetMonthWeight() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Dynamic_Schedule_Season__c seasonData = [SELECT Id, X01_JAN_Weight__c, X02_FEB_Weight__c, 
            X03_MAR_Weight__c, X04_APR_Weight__c, X05_MAY_Weight__c, X06_JUN_Weight__c,
            X07_JUL_Weight__c, X08_AUG_Weight__c, X09_SEP_Weight__c, X10_OCT_Weight__c,
            X11_NOV_Weight__c, X12_DEC_Weight__c FROM Dynamic_Schedule_Season__c LIMIT 1];
        
        Test.startTest();
        // Test each month
        System.assertEquals(10.0, handler.getMonthWeight('01', seasonData), 'January weight should be 10.0');
        System.assertEquals(8.0, handler.getMonthWeight('02', seasonData), 'February weight should be 8.0');
        System.assertEquals(12.0, handler.getMonthWeight('12', seasonData), 'December weight should be 12.0');
        
        // Test with null season data
        System.assertEquals(8.333, handler.getMonthWeight('01', null), 'Should return default 8.333 for null data');
        
        // Test invalid month
        System.assertEquals(8.333, handler.getMonthWeight('13', seasonData), 'Should return default for invalid month');
        Test.stopTest();
    }
    
    // Test 11: Test createSingleSchedule method
    // @isTest
    // static void testCreateSingleSchedule() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     // Create a test OLI first
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 product = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Capital' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :product.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = product.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 100,
    //         UnitPrice = 100
            
    //     );
    //     insert oli;
        
    //     Date deliveryDate = Date.newInstance(2024, 6, 15);
        
    //     Test.startTest();
    //     Dynamic_Schedule__c schedule = handler.createSingleSchedule(oli, deliveryDate);
        
    //     System.assertEquals('USD', schedule.CurrencyIsoCode, 'Currency should match OLI');
    //     System.assertEquals(deliveryDate, schedule.Date__c, 'Date should match delivery date');
    //     System.assertEquals('June 15, 2024', schedule.Name, 'Name should be formatted correctly');
    //     System.assertEquals(oli.Id, schedule.Opportunity_Product__c, 'Should reference OLI');
    //     System.assertEquals(100, schedule.Qty_Kits_or_Assets__c, 'Quantity should match OLI quantity');
    //     Test.stopTest();
    // }
    
    // Test 12: Test roundQuantities method
    @isTest
    static void testRoundQuantities() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Test.startTest();
        // Test case 1: Simple rounding
        List<Decimal> quantities1 = new List<Decimal>{25.3, 25.3, 25.3, 24.1};
        List<Integer> result1 = handler.roundQuantities(quantities1, 100);
        System.assertEquals(100, result1[0] + result1[1] + result1[2] + result1[3], 
            'Total should equal target');
        
        // Test case 2: With fractional distribution
        List<Decimal> quantities2 = new List<Decimal>{33.7, 33.5, 32.8};
        List<Integer> result2 = handler.roundQuantities(quantities2, 100);
        System.assertEquals(100, result2[0] + result2[1] + result2[2], 
            'Total should equal target with fractional distribution');
        System.assertEquals(34, result2[0], 'Highest fraction should get extra');
        
        // Test case 3: Exact integers
        List<Decimal> quantities3 = new List<Decimal>{25.0, 25.0, 25.0, 25.0};
        List<Integer> result3 = handler.roundQuantities(quantities3, 100);
        System.assertEquals(25, result3[0], 'Should handle exact integers');
        System.assertEquals(100, result3[0] + result3[1] + result3[2] + result3[3], 
            'Total should equal target for exact integers');
        Test.stopTest();
    }
    
    // Test 13: Test full process with new Capital product
    @isTest
    static void testHandleAfterSaveCapitalProduct() {
        OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
        Opportunity opp = [SELECT Id, CloseDate FROM Opportunity LIMIT 1];
        Product2 capitalProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Capital' LIMIT 1];
        PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :capitalProduct.Id LIMIT 1];
        
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            Product2Id = capitalProduct.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 10,
            UnitPrice = 100,
            Term_months__c = '1',
            Delivery_Date__c = Date.today().addDays(30)
        );
        
        Test.startTest();
        insert oli;
        
        // Query created schedules
        List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c, Date__c 
            FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
        System.assertEquals(1, schedules.size(), 'Should create single schedule for capital product');
        System.assertEquals(10, schedules[0].Qty_Kits_or_Assets__c, 'Schedule quantity should match OLI quantity');
        System.assertEquals(oli.Delivery_Date__c, schedules[0].Date__c, 'Schedule date should match delivery date');
        Test.stopTest();
    }
    
    // Test 14: Test quantity update with existing schedules
    // @isTest
    // static void testQuantityUpdateWithExistingSchedules() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 120,
    //         UnitPrice = 100,
    //         Term_months__c = '12',
    //         Every_n_Months__c = 1,
    //         //Incremental_Line_Qty_Formula__c = 120,
    //         Bypass_Seasonal_Scheduling__c = true
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Update quantity only
    //     oli.Quantity = 240;
    //     //oli.Incremental_Line_Qty_Formula__c = 240;
    //     update oli;
        
    //     // Query updated schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id ORDER BY Date__c];
        
    //     System.assertNotEquals(0, schedules.size(), 'Should have schedules');
        
    //     // Verify total quantity
    //     Decimal totalQty = 0;
    //     for(Dynamic_Schedule__c schedule : schedules) {
    //         totalQty += schedule.Qty_Kits_or_Assets__c;
    //     }
    //     System.assertEquals(240, totalQty, 'Total schedule quantity should equal new OLI quantity');
    //     Test.stopTest();
    // }
    
    // Test 15: Test refresh schedules flag
    // @isTest
    // static void testRefreshSchedulesFlag() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 120,
    //         UnitPrice = 100,
    //         Term_months__c = '12',
    //         Every_n_Months__c = 1
    //         //Incremental_Line_Qty_Formula__c = 120
    //     );
        
    //     insert oli;
        
    //     Test.startTest();
    //     // Set refresh flag
    //     oli.Refresh_Schedules__c = true;
    //     update oli;
        
    //     // Query updated OLI
    //     OpportunityLineItem updatedOli = [SELECT Id, Refresh_Schedules__c 
    //         FROM OpportunityLineItem WHERE Id = :oli.Id];
        
    //     System.assertEquals(false, updatedOli.Refresh_Schedules__c, 
    //         'Refresh flag should be unchecked after processing');
    //     Test.stopTest();
    // }
    
    // Test 16: Test bypass scheduling
    // @isTest
    // static void testBypassScheduling() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     // Update opportunity to bypass scheduling
    //     opp.Bypass_Dynamic_Scheduling__c = true;
    //     update opp;
        
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 120,
    //         UnitPrice = 100,
    //         Term_months__c = '12'
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id FROM Dynamic_Schedule__c 
    //         WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertEquals(0, schedules.size(), 'Should not create schedules when bypass is true');
    //     Test.stopTest();
    // }
    
    // Test 17: Test multi-year term with seasonal distribution
    // @isTest
    // static void testMultiYearSeasonalDistribution() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 2400,
    //         UnitPrice = 100,
    //         Term_months__c = '24',
    //         Every_n_Months__c = 1,
    //         //Incremental_Line_Qty_Formula__c = 1200, // Annual quantity
    //         Bypass_Seasonal_Scheduling__c = false,
    //         Delivery_Date__c = Date.newInstance(2024, 1, 1)
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c, Date__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id ORDER BY Date__c];
        
    //     System.assertEquals(24, schedules.size(), 'Should create 24 monthly schedules');
        
    //     // Verify total quantity
    //     Decimal totalQty = 0;
    //     for(Dynamic_Schedule__c schedule : schedules) {
    //         totalQty += schedule.Qty_Kits_or_Assets__c;
    //     }
    //     System.assertEquals(2400, totalQty, 'Total schedule quantity should equal 2400 for 2 years');
    //     Test.stopTest();
    // }
    
    // Test 18: Test term 0 handling
    // @isTest
    // static void testTermZeroHandling() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 50,
    //         UnitPrice = 100,
    //         Term_months__c = '0'
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertEquals(1, schedules.size(), 'Should create single schedule for term 0');
    //     System.assertEquals(50, schedules[0].Qty_Kits_or_Assets__c, 'Schedule should have full quantity');
    //     Test.stopTest();
    // }
    
    // Test 19: Test Every N Months functionality
    // @isTest
    // static void testEveryNMonths() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 400,
    //         UnitPrice = 100,
    //         Term_months__c = '12',
    //         Every_n_Months__c = 3, // Quarterly
    //         //Incremental_Line_Qty_Formula__c = 400,
    //         Bypass_Seasonal_Scheduling__c = true
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c, Date__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id ORDER BY Date__c];
        
    //     System.assertEquals(4, schedules.size(), 'Should create 4 quarterly schedules');
        
    //     // Verify each schedule has 100 quantity
    //     for(Dynamic_Schedule__c schedule : schedules) {
    //         System.assertEquals(100, schedule.Qty_Kits_or_Assets__c, 'Each schedule should have 100 quantity');
    //     }
    //     Test.stopTest();
    // }
    
    // Test 20: Test bulk operations
    // @isTest
    // static void testBulkOperations() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     List<OpportunityLineItem> olis = new List<OpportunityLineItem>();
        
    //     // Create multiple OLIs
    //     for(Integer i = 0; i < 10; i++) {
    //         olis.add(new OpportunityLineItem(
    //             OpportunityId = opp.Id,
    //             Product2Id = regularProduct.Id,
    //             PricebookEntryId = pbe.Id,
    //             Quantity = 100 + (i * 10),
    //             UnitPrice = 100,
    //             Term_months__c = '12',
    //             Every_n_Months__c = 1,
    //             //Incremental_Line_Qty_Formula__c = 100 + (i * 10),
    //             Bypass_Seasonal_Scheduling__c = true
    //         ));
    //     }
        
    //     Test.startTest();
    //     insert olis;
        
    //     // Query all schedules
    //     List<Dynamic_Schedule__c> allSchedules = [SELECT Id, Opportunity_Product__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c IN :olis];
        
    //     System.assertEquals(120, allSchedules.size(), 'Should create 12 schedules for each of 10 OLIs');
        
    //     // Verify each OLI has 12 schedules
    //     Map<Id, Integer> scheduleCountMap = new Map<Id, Integer>();
    //     for(Dynamic_Schedule__c schedule : allSchedules) {
    //         if(!scheduleCountMap.containsKey(schedule.Opportunity_Product__c)) {
    //             scheduleCountMap.put(schedule.Opportunity_Product__c, 0);
    //         }
    //         scheduleCountMap.put(schedule.Opportunity_Product__c, 
    //             scheduleCountMap.get(schedule.Opportunity_Product__c) + 1);
    //     }
        
    //     for(Id oliId : scheduleCountMap.keySet()) {
    //         System.assertEquals(12, scheduleCountMap.get(oliId), 'Each OLI should have 12 schedules');
    //     }
    //     Test.stopTest();
    // }
    
    // Test 21: Test handler recursion prevention
    // @isTest
    // static void testHandlerRecursionPrevention() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 100,
    //         UnitPrice = 100,
    //         Term_months__c = '12',
    //         Every_n_Months__c = 1,
    //         //Incremental_Line_Qty_Formula__c = 100,
    //         Bypass_Seasonal_Scheduling__c = true
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Count initial schedules
    //     Integer initialCount = [SELECT COUNT() FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     // Try to update the same record multiple times in same transaction
    //     oli.Quantity = 150;
    //     //oli.Incremental_Line_Qty_Formula__c = 150;
    //     update oli;
        
    //     // Count schedules after update
    //     Integer afterUpdateCount = [SELECT COUNT() FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertEquals(initialCount, afterUpdateCount, 'Schedule count should remain same due to recursion prevention');
    //     Test.stopTest();
    // }
    
    // Test 22: Test skip schedules flag
    // @isTest
    // static void testSkipSchedulesFlag() {
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 100,
    //         UnitPrice = 100,
    //         Term_months__c = '12'
    //     );
        
    //     Test.startTest();
    //     // Set skip flag
    //     OpportunityProductDynamicScheduleHandler.skipSchedules = true;
        
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertEquals(0, schedules.size(), 'Should not create schedules when skipSchedules is true');
        
    //     // Reset flag
    //     OpportunityProductDynamicScheduleHandler.skipSchedules = false;
    //     Test.stopTest();
    // }
    
    // // Test 23: Test BOM product handling
    // @isTest
    // static void testBOMProductHandling() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 bomProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Capital BOM' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :bomProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = bomProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 5,
    //         UnitPrice = 1000,
    //         Term_months__c = '12',
    //         Delivery_Date__c = Date.today().addDays(45)
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query created schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c, Date__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertEquals(1, schedules.size(), 'Should create single schedule for BOM product');
    //     System.assertEquals(5, schedules[0].Qty_Kits_or_Assets__c, 'Schedule quantity should match OLI quantity');
    //     System.assertEquals(oli.Delivery_Date__c, schedules[0].Date__c, 'Schedule date should match delivery date');
    //     Test.stopTest();
    // }
    
    // Test 24: Test seasonal bypass
    // @isTest
    // static void testSeasonalBypass() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 1200,
    //         UnitPrice = 100,
    //         Term_months__c = '12',
    //         Every_n_Months__c = 1,
    //         //Incremental_Line_Qty_Formula__c = 1200,
    //         Bypass_Seasonal_Scheduling__c = true // Bypass seasonal
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id ORDER BY Date__c];
        
    //     System.assertEquals(12, schedules.size(), 'Should create 12 monthly schedules');
        
    //     // Verify even distribution
    //     for(Dynamic_Schedule__c schedule : schedules) {
    //         System.assertEquals(100, schedule.Qty_Kits_or_Assets__c, 'Each schedule should have 100 (even distribution)');
    //     }
    //     Test.stopTest();
    // }
    
    // Test 25: Test null and edge cases
    // @isTest
    // static void testNullAndEdgeCases() {
    //     OpportunityProductDynamicScheduleHandler handler = new OpportunityProductDynamicScheduleHandler();
        
    //     Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
    //     Product2 regularProduct = [SELECT Id FROM Product2 WHERE Material_Category__c = 'Regular' LIMIT 1];
    //     PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id = :regularProduct.Id LIMIT 1];
        
    //     // Test with null delivery date and blank term
    //     OpportunityLineItem oli = new OpportunityLineItem(
    //         OpportunityId = opp.Id,
    //         Product2Id = regularProduct.Id,
    //         PricebookEntryId = pbe.Id,
    //         Quantity = 100,
    //         UnitPrice = 100,
    //         Term_months__c = '', // Blank term
    //         Delivery_Date__c = null, // Null delivery date
    //         Every_n_Months__c = null // Null every n months
    //         //Incremental_Line_Qty_Formula__c = 100
    //     );
        
    //     Test.startTest();
    //     insert oli;
        
    //     // Query the updated OLI
    //     OpportunityLineItem updatedOli = [SELECT Id, Term_months__c, Delivery_Date__c 
    //         FROM OpportunityLineItem WHERE Id = :oli.Id];
        
    //     // Query schedules
    //     List<Dynamic_Schedule__c> schedules = [SELECT Id, Qty_Kits_or_Assets__c 
    //         FROM Dynamic_Schedule__c WHERE Opportunity_Product__c = :oli.Id];
        
    //     System.assertNotEquals(null, updatedOli.Delivery_Date__c, 'Delivery date should be set');
    //     System.assertEquals('12', updatedOli.Term_months__c, 'Term should default to 12');
    //     System.assertEquals(12, schedules.size(), 'Should create 12 schedules with defaults');
    //     Test.stopTest();
    // }
}