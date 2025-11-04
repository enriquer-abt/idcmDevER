@IsTest
private class LVCMemberEndDateTest {
    @IsTest
    static void testLargeLVCChange() {
        
        Account testAcct = new Account(
            Name = 'Test Account'
        );
        insert testAcct;

        LVC__c lvc = new LVC__c(
            Name = 'Test LVC',
            Account__c= testAcct.Id,
            End_Date__c = Date.today().addDays(30)
        );
        insert lvc;
        Test.setCreatedDate(testAcct.Id, DateTime.now().addDays(-1));
        Test.setCreatedDate(lvc.Id, DateTime.now().addDays(-1));
        // 2. Create 160 members
        List<LVC_Member_Site__c> members = new List<LVC_Member_Site__c>();
        for (Integer i = 0; i < 160; i++) {
            LVC_Member_Site__c member = new LVC_Member_Site__c(
                Alere_LVC_Number__c = lvc.Id,
                Account__c = testAcct.Id,
                EDI_Member_Status__c = (i == 0) ? 'A' // first record is A
                                     : (i == 1) ? 'C' // second is C
                                     : (i == 2) ? 'D' // third is D
                                     : 'A' // remainder can be 'A' for simplicity
               
            );
            members.add(member);
        }
        insert members;
        
        // To simulate "next day" in a test, we cannot literally wait.
        // Instead, we can do an @testSetup or a second test method
        // that queries the records. But for illustration:
        
        Test.startTest();
            // 3. Update the LVC's End Date to a new day
            lvc.End_Date__c = Date.today().addDays(60);
            update lvc;
        Test.stopTest();
        
        // 4. Query members and confirm:
        //    A/C have new End Date, D does not.
        
        List<LVC_Member_Site__c> updatedMembers = [
            SELECT Id, EDI_Member_Status__c, Member_End_Date__c
            FROM LVC_Member_Site__c
            WHERE Alere_LVC_Number__c = :lvc.Id
        ];
        
        Date expectedNewDate = Date.today().addDays(60);
        for (LVC_Member_Site__c m : updatedMembers) {
            if (m.EDI_Member_Status__c == 'A' || m.EDI_Member_Status__c == 'C') {
                System.assertEquals(
                    expectedNewDate,
                    m.Member_End_Date__c,
                    'A/C should have been updated.'
                );
            } else if (m.EDI_Member_Status__c == 'D') {
                System.assertNotEquals(
                    expectedNewDate,
                    m.Member_End_Date__c,
                    'D should not have updated.'
                );
            }
        }
    }
}