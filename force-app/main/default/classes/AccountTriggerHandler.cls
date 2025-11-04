/*
* Class Name: AccountTriggerHandler
* Description: Optimized AccountTriggerHandler class for Account Trigger 
* Performance Improvements:
* - Cached metadata queries
* - Bulkified SOQL operations
* - Consolidated geography logic
* - Separated DML operations
* - Eliminated nested loops
*/
public without sharing class AccountTriggerHandler extends TriggerHandler{
    
    // Static caches to avoid repeated queries
    private static Map<String, AccountTeamCreationPerGeography__mdt> geoAccountTeamMdtMap;
    private static Map<String, Country_Mapping_Setting__mdt> countryMappingCache;
    private static List<User> systemAdminUsers;
    
    public static Set<Id> setReassignAccsEUR = new Set<Id>();
    
    /*******************************************************************************************************
    * @description : All before Insert methods needs to be called from this method
    */
    public override void beforeInsert(){
        countryMappingMethod();
        updateAccountOwner();
        updateKORRegion();
        populateRegionFromCountryMapping(Trigger.new);
        //updateSalesRepCM();
    }
    
    /*******************************************************************************************************
    * @description : All before Update methods needs to be called from this method
    */
    public override void beforeUpdate(){
        updateAccountTerritoryInfo();
        updateKORRegion();
        //updateSalesRepCM();
        // Process region mapping for accounts with changed billing countries
        List<Account> changedCountryAccounts = getAccountsWithChangedBillingCountry();
        if (!changedCountryAccounts.isEmpty()) {
            populateRegionFromCountryMapping(changedCountryAccounts);
        }
        
        // Process account team reassignments in bulk
        processAccountTeamReassignments();
    }
    
    /*******************************************************************************************************
    * @description : All Before delete methods needs to be called from this method
    */
    public override void beforeDelete(){
        mergeDuplicateAccountIds(trigger.old);  
    }
    
    public override void afterDelete(){
        concatenateMergedAccounts(trigger.old);   
    }
    
    /*******************************************************************************************************
    * @description : All after Insert methods needs to be called from this method
    */
    public override void afterInsert(){
        processAccountTeamCreation(true);
        processSpecialAccountTypes();
    }
    
    /*******************************************************************************************************
    * @description : All after Update methods needs to be called from this method
    */
    public override void afterUpdate(){
        processAccountTeamCreation(false);
        processSpecialAccountTypes();
    }
    
    /*******************************************************************************************************
    * @description : Optimized method to create account team members in bulk
    */
    private void processAccountTeamCreation(Boolean isInsert) {
        // Get geography metadata once
        Map<String, AccountTeamCreationPerGeography__mdt> geoMdtMap = getGeographyMetadata();
        
        // Group accounts by geography
        Map<String, List<Account>> accountsByGeography = groupAccountsByGeography(geoMdtMap, isInsert);
        
        if (accountsByGeography.isEmpty()) {
            return;
        }
        
        // Collect all filter values for bulk query
        Set<String> allFilterValues = collectFilterValues(accountsByGeography);
        
        // Get all team members in one query
        Map<String, List<Team_Member__c>> teamMembersByFilter = getTeamMembersByFilter(allFilterValues);
        
        // Process each geography
        List<AccountTeamMember> teamMembersToInsert = new List<AccountTeamMember>();
        List<AccountTeamMember> teamMembersToDelete = new List<AccountTeamMember>();
        
        for (String geography : accountsByGeography.keySet()) {
            processGeographyAccounts(
                accountsByGeography.get(geography),
                teamMembersByFilter,
                geography,
                isInsert,
                teamMembersToInsert,
                teamMembersToDelete
            );
        }
        
        // Perform DML operations
        performAccountTeamDML(teamMembersToDelete, teamMembersToInsert);
    }
    
    /*******************************************************************************************************
    * @description : Groups accounts by geography for bulk processing
    */
    private Map<String, List<Account>> groupAccountsByGeography(Map<String, AccountTeamCreationPerGeography__mdt> geoMdtMap, Boolean isInsert) {
        Map<String, List<Account>> accountsByGeography = new Map<String, List<Account>>();
        
        for (Account acc : (List<Account>) Trigger.new) {
            Account oldAcc = isInsert ? null : (Account) Trigger.oldMap.get(acc.Id);
            
            // Check if account should be processed for team creation
            if (shouldProcessAccountForTeamCreation(acc, oldAcc, geoMdtMap, isInsert)) {
                String geography = acc.Geography__c;
                
                if (!accountsByGeography.containsKey(geography)) {
                    accountsByGeography.put(geography, new List<Account>());
                }
                accountsByGeography.get(geography).add(acc);
            }
        }
        
        return accountsByGeography;
    }
    
    /*******************************************************************************************************
    * @description : Determines if account should be processed for team creation
    */
    private Boolean shouldProcessAccountForTeamCreation(Account acc, Account oldAcc, Map<String, AccountTeamCreationPerGeography__mdt> geoMdtMap, Boolean isInsert) {
        // Check if geography has team creation enabled
        if (String.isBlank(acc.Geography__c) || 
            !geoMdtMap.containsKey(acc.Geography__c) || 
            !geoMdtMap.get(acc.Geography__c).CreateAccountTeam__c) {
            return false;
        }
        
        // For EUR geography, check if reassignment is needed
        if (acc.Geography__c == 'EUR' && acc.Reassign_Account_Team__c) {
            setReassignAccsEUR.add(acc.Id);
        }
        
        // Check lock status and reassignment flag for updates
        if (!isInsert && (acc.Lock_Account_Team__c || !acc.Reassign_Account_Team__c)) {
            return false;
        }
        
        // For inserts, check lock status only
        if (isInsert && acc.Lock_Account_Team__c) {
            return false;
        }
        
        // For updates, check if relevant fields changed
        if (!isInsert) {
            return hasRelevantFieldsChanged(acc, oldAcc);
        }
        
        return true;
    }
    
    /*******************************************************************************************************
    * @description : Checks if fields relevant to team assignment have changed
    */
    private Boolean hasRelevantFieldsChanged(Account acc, Account oldAcc) {
        return (acc.BillingCountry != oldAcc.BillingCountry ||
                acc.Sales_Organization__c != oldAcc.Sales_Organization__c ||
                acc.City_Code__c != oldAcc.City_Code__c ||
                acc.ID_Region__c != oldAcc.ID_Region__c ||
                acc.CM_Region__c != oldAcc.CM_Region__c ||
                acc.BillingState != oldAcc.BillingState ||
                acc.Account_Region__c != oldAcc.Account_Region__c);
    }
    
    /*******************************************************************************************************
    * @description : Collects all filter values needed for team member query
    */
    private Set<String> collectFilterValues(Map<String, List<Account>> accountsByGeography) {
        Set<String> filterValues = new Set<String>();
        
        for (String geography : accountsByGeography.keySet()) {
            for (Account acc : accountsByGeography.get(geography)) {
                addFilterValuesForGeography(acc, geography, filterValues);
            }
        }
        
        return filterValues;
    }
    
    /*******************************************************************************************************
    * @description : Adds filter values based on geography
    */
    private void addFilterValuesForGeography(Account acc, String geography, Set<String> filterValues) {
        switch on geography {
            when 'EUR' {
                if (String.isNotBlank(acc.Sales_Organization__c)) {
                    filterValues.add(acc.Sales_Organization__c);
                }
            }
            when 'JPN' {
                if (String.isNotBlank(acc.City_Code__c)) {
                    filterValues.add(acc.City_Code__c);
                }
            }
            when 'LAM', 'AFR', 'RME' {
                if (String.isNotBlank(acc.BillingCountry)) {
                    filterValues.add(acc.BillingCountry.toLowerCase());
                }
            }
            when 'APAC', 'IND' {
                addAPACINDFilterValues(acc, filterValues);
            }
            when 'CHN' {
                if (String.isNotBlank(acc.BillingState)) {
                    filterValues.add(acc.BillingState);
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Adds filter values for APAC and IND geographies
    */
    private void addAPACINDFilterValues(Account acc, Set<String> filterValues) {
        if (String.isNotBlank(acc.ID_Region__c)) {
            filterValues.add(acc.ID_Region__c);
        }
        if (String.isNotBlank(acc.CM_Region__c)) {
            filterValues.add(acc.CM_Region__c);
        }
        if (String.isNotBlank(acc.BillingState)) {
            filterValues.add(acc.BillingState);
        }
        if (String.isNotBlank(acc.Account_Region__c)) {
            filterValues.add(acc.Account_Region__c);
        }
    }
    
    /*******************************************************************************************************
    * @description : Gets team members by filter values in one query
    */
    private Map<String, List<Team_Member__c>> getTeamMembersByFilter(Set<String> filterValues) {
        Map<String, List<Team_Member__c>> teamMembersByFilter = new Map<String, List<Team_Member__c>>();
        
        for (Team_Member__c tm : [
            SELECT Id, Member__c, Active__c, Territory_Map__r.Africa_Regions__c, Team_Role__c, 
                   Account_Access__c, Case_Access__c, Contact_Access__c, Opportunity_Access__c,
                   Territory_Map__r.Sales_Organization__c, Territory_Map__r.Geography__c, 
                   Territory_Map__r.City_Code__c, Territory_Map__r.Country_Code__c, 
                   Territory_Map__r.State_Province__c, Territory_Map__r.ID_Region__c,
                   Territory_Map__r.CM_Region__c, Territory_Map__r.CHN_Province__c
            FROM Team_Member__c 
            WHERE Active__c = true 
            AND (Territory_Map__r.Sales_Organization__c IN :filterValues 
                 OR Territory_Map__r.Country_Code__c IN :filterValues 
                 OR Territory_Map__r.City_Code__c IN :filterValues 
                 OR Territory_Map__r.Africa_Regions__c IN :filterValues 
                 OR Territory_Map__r.CM_Region__c IN :filterValues 
                 OR Territory_Map__r.ID_Region__c IN :filterValues 
                 OR Territory_Map__r.State_Province__c IN :filterValues 
                 OR Territory_Map__r.CHN_Province__c IN :filterValues)
        ]) {
            addTeamMemberToFilterMap(tm, teamMembersByFilter);
        }
        
        return teamMembersByFilter;
    }
    
    /*******************************************************************************************************
    * @description : Adds team member to filter map based on territory fields
    */
    private void addTeamMemberToFilterMap(Team_Member__c tm, Map<String, List<Team_Member__c>> teamMembersByFilter) {
        List<String> filterKeys = new List<String>();
        
        // Add all possible filter keys for this team member
        if (String.isNotBlank(tm.Territory_Map__r.Sales_Organization__c)) {
            filterKeys.add(tm.Territory_Map__r.Sales_Organization__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.City_Code__c)) {
            filterKeys.add(tm.Territory_Map__r.City_Code__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.Country_Code__c)) {
            filterKeys.add(tm.Territory_Map__r.Country_Code__c.toLowerCase());
        }
        if (String.isNotBlank(tm.Territory_Map__r.Africa_Regions__c)) {
            filterKeys.add(tm.Territory_Map__r.Africa_Regions__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.CM_Region__c)) {
            filterKeys.add(tm.Territory_Map__r.CM_Region__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.ID_Region__c)) {
            filterKeys.add(tm.Territory_Map__r.ID_Region__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.State_Province__c)) {
            filterKeys.add(tm.Territory_Map__r.State_Province__c);
        }
        if (String.isNotBlank(tm.Territory_Map__r.CHN_Province__c)) {
            filterKeys.add(tm.Territory_Map__r.CHN_Province__c);
        }
        
        // Add to map for each filter key
        for (String key : filterKeys) {
            if (!teamMembersByFilter.containsKey(key)) {
                teamMembersByFilter.put(key, new List<Team_Member__c>());
            }
            teamMembersByFilter.get(key).add(tm);
        }
    }
    
    /*******************************************************************************************************
    * @description : Process accounts for a specific geography
    */
    private void processGeographyAccounts(List<Account> accounts, Map<String, List<Team_Member__c>> teamMembersByFilter, 
                                        String geography, Boolean isInsert, List<AccountTeamMember> teamMembersToInsert,
                                        List<AccountTeamMember> teamMembersToDelete) {
        
        // Get existing team members for updates
        Map<Id, List<AccountTeamMember>> existingTeamMembers = new Map<Id, List<AccountTeamMember>>();
        if (!isInsert) {
            existingTeamMembers = getExistingTeamMembers(accounts);
        }
        
        for (Account acc : accounts) {
            List<Team_Member__c> relevantTeamMembers = getRelevantTeamMembers(acc, geography, teamMembersByFilter);
            
            // Create new team members
            for (Team_Member__c tm : relevantTeamMembers) {
                if (tm.Active__c && shouldCreateTeamMember(acc, tm, geography)) {
                    teamMembersToInsert.add(setupAccountTeamMembers(acc, tm));
                }
            }
            
            // Handle team member removal for updates
            if (!isInsert && existingTeamMembers.containsKey(acc.Id)) {
                Account oldAcc = (Account) Trigger.oldMap.get(acc.Id);
                addTeamMembersForRemoval(acc, oldAcc, geography, teamMembersByFilter, 
                                       existingTeamMembers.get(acc.Id), teamMembersToDelete);
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Gets relevant team members for an account
    */
    private List<Team_Member__c> getRelevantTeamMembers(Account acc, String geography, Map<String, List<Team_Member__c>> teamMembersByFilter) {
        List<Team_Member__c> relevantTeamMembers = new List<Team_Member__c>();
        
        switch on geography {
            when 'EUR' {
                if (String.isNotBlank(acc.Sales_Organization__c) && teamMembersByFilter.containsKey(acc.Sales_Organization__c)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(acc.Sales_Organization__c));
                }
            }
            when 'JPN' {
                if (String.isNotBlank(acc.City_Code__c) && teamMembersByFilter.containsKey(acc.City_Code__c)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(acc.City_Code__c));
                }
            }
            when 'LAM', 'AFR', 'RME' {
                if (String.isNotBlank(acc.BillingCountry)) {
                    String countryKey = acc.BillingCountry.toLowerCase();
                    if (teamMembersByFilter.containsKey(countryKey)) {
                        relevantTeamMembers.addAll(teamMembersByFilter.get(countryKey));
                    }
                }
            }
            when 'APAC', 'IND' {
                relevantTeamMembers.addAll(getAPACINDTeamMembers(acc, teamMembersByFilter));
            }
            when 'CHN' {
                if (String.isNotBlank(acc.BillingState) && teamMembersByFilter.containsKey(acc.BillingState)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(acc.BillingState));
                }
            }
        }
        
        return relevantTeamMembers;
    }
    
    /*******************************************************************************************************
    * @description : Gets team members for APAC and IND geographies
    */
    private List<Team_Member__c> getAPACINDTeamMembers(Account acc, Map<String, List<Team_Member__c>> teamMembersByFilter) {
        List<Team_Member__c> teamMembers = new List<Team_Member__c>();
        
        if (String.isNotBlank(acc.ID_Region__c) && teamMembersByFilter.containsKey(acc.ID_Region__c)) {
            teamMembers.addAll(teamMembersByFilter.get(acc.ID_Region__c));
        }
        if (String.isNotBlank(acc.CM_Region__c) && teamMembersByFilter.containsKey(acc.CM_Region__c)) {
            teamMembers.addAll(teamMembersByFilter.get(acc.CM_Region__c));
        }
        if (String.isNotBlank(acc.BillingState) && teamMembersByFilter.containsKey(acc.BillingState)) {
            teamMembers.addAll(teamMembersByFilter.get(acc.BillingState));
        }
        if (String.isNotBlank(acc.Account_Region__c) && teamMembersByFilter.containsKey(acc.Account_Region__c)) {
            teamMembers.addAll(teamMembersByFilter.get(acc.Account_Region__c));
        }
        
        return teamMembers;
    }
    
    /*******************************************************************************************************
    * @description : Determines if team member should be created for account
    */
    private Boolean shouldCreateTeamMember(Account acc, Team_Member__c tm, String geography) {
        if (!tm.Active__c || tm.Territory_Map__r.Geography__c != geography) {
            return false;
        }
        
        switch on geography {
            when 'EUR' {
                return tm.Territory_Map__r.Sales_Organization__c == acc.Sales_Organization__c;
            }
            when 'JPN' {
                return tm.Territory_Map__r.City_Code__c == acc.City_Code__c;
            }
            when 'LAM', 'AFR', 'RME' {
                return tm.Territory_Map__r.Country_Code__c == acc.BillingCountry;
            }
            when 'APAC', 'IND' {
                return (tm.Territory_Map__r.ID_Region__c == acc.ID_Region__c ||
                        tm.Territory_Map__r.CM_Region__c == acc.CM_Region__c ||
                        tm.Territory_Map__r.State_Province__c == acc.BillingState ||
                        tm.Territory_Map__r.Africa_Regions__c == acc.Account_Region__c);
            }
            when 'CHN' {
                return (tm.Territory_Map__r.State_Province__c == acc.BillingState ||
                        tm.Territory_Map__r.CHN_Province__c == acc.BillingState);
            }
        }
        
        return false;
    }
    
    /*******************************************************************************************************
    * @description : Gets existing team members for accounts
    */
    private Map<Id, List<AccountTeamMember>> getExistingTeamMembers(List<Account> accounts) {
        Map<Id, List<AccountTeamMember>> existingTeamMembers = new Map<Id, List<AccountTeamMember>>();
        Set<Id> accountIds = new Map<Id, Account>(accounts).keySet();
        
        for (AccountTeamMember atm : [
            SELECT Id, UserId, User.IsActive, AccountId, Account.Sales_Organization__c, 
                   Account.BillingCountry, Account.Geography__c, Account.City_Code__c, 
                   Account.Account_Region__c, Account.ID_Region__c, Account.CM_Region__c, 
                   Account.BillingState 
            FROM AccountTeamMember 
            WHERE AccountId IN :accountIds
        ]) {
            if (!existingTeamMembers.containsKey(atm.AccountId)) {
                existingTeamMembers.put(atm.AccountId, new List<AccountTeamMember>());
            }
            existingTeamMembers.get(atm.AccountId).add(atm);
        }
        
        return existingTeamMembers;
    }
    
    /*******************************************************************************************************
    * @description : Adds team members for removal based on old values
    */
    private void addTeamMembersForRemoval(Account acc, Account oldAcc, String geography, 
                                        Map<String, List<Team_Member__c>> teamMembersByFilter,
                                        List<AccountTeamMember> existingMembers,
                                        List<AccountTeamMember> teamMembersToDelete) {
        
        Set<Id> userIdsToRemove = new Set<Id>();
        
        // Get team members that should be removed based on old values
        List<Team_Member__c> oldTeamMembers = getOldRelevantTeamMembers(oldAcc, geography, teamMembersByFilter);
        
        for (Team_Member__c tm : oldTeamMembers) {
            userIdsToRemove.add(tm.Member__c);
        }
        
        // Add existing team members that match users to remove
        for (AccountTeamMember atm : existingMembers) {
            if (userIdsToRemove.contains(atm.UserId)) {
                teamMembersToDelete.add(atm);
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Gets team members based on old account values
    */
    private List<Team_Member__c> getOldRelevantTeamMembers(Account oldAcc, String geography, Map<String, List<Team_Member__c>> teamMembersByFilter) {
        List<Team_Member__c> relevantTeamMembers = new List<Team_Member__c>();
        
        switch on geography {
            when 'EUR' {
                if (String.isNotBlank(oldAcc.Sales_Organization__c) && teamMembersByFilter.containsKey(oldAcc.Sales_Organization__c)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(oldAcc.Sales_Organization__c));
                }
            }
            when 'JPN' {
                if (String.isNotBlank(oldAcc.City_Code__c) && teamMembersByFilter.containsKey(oldAcc.City_Code__c)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(oldAcc.City_Code__c));
                }
            }
            when 'LAM', 'AFR', 'RME' {
                if (String.isNotBlank(oldAcc.BillingCountry)) {
                    String countryKey = oldAcc.BillingCountry.toLowerCase();
                    if (teamMembersByFilter.containsKey(countryKey)) {
                        relevantTeamMembers.addAll(teamMembersByFilter.get(countryKey));
                    }
                }
            }
            when 'APAC', 'IND' {
                relevantTeamMembers.addAll(getAPACINDTeamMembers(oldAcc, teamMembersByFilter));
            }
            when 'CHN' {
                if (String.isNotBlank(oldAcc.BillingState) && teamMembersByFilter.containsKey(oldAcc.BillingState)) {
                    relevantTeamMembers.addAll(teamMembersByFilter.get(oldAcc.BillingState));
                }
            }
        }
        
        return relevantTeamMembers;
    }
    
    /*******************************************************************************************************
    * @description : Performs DML operations for account team members
    */
    private void performAccountTeamDML(List<AccountTeamMember> teamMembersToDelete, List<AccountTeamMember> teamMembersToInsert) {
        // Delete team members first
        if (!teamMembersToDelete.isEmpty()) {
            try {
                Database.DeleteResult[] deleteResults = Database.delete(teamMembersToDelete, false);
                logDMLErrors(deleteResults, 'Delete');
            } catch (Exception ex) {
                System.debug('Exception deleting team members: ' + ex.getMessage());
            }
        }
        
        // Insert new team members
        if (!teamMembersToInsert.isEmpty()) {
            try {
                Database.SaveResult[] saveResults = Database.insert(teamMembersToInsert, false);
                logDMLErrors(saveResults, 'Insert');
            } catch (Exception ex) {
                System.debug('Exception inserting team members: ' + ex.getMessage());
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Logs DML errors
    */
    private void logDMLErrors(Object[] results, String operation) {
        if (results instanceof Database.SaveResult[]) {
            for (Database.SaveResult sr : (Database.SaveResult[]) results) {
                if (!sr.isSuccess()) {
                    for (Database.Error error : sr.getErrors()) {
                        System.debug(operation + ' Error: ' + error.getMessage());
                    }
                }
            }
        } else if (results instanceof Database.DeleteResult[]) {
            for (Database.DeleteResult dr : (Database.DeleteResult[]) results) {
                if (!dr.isSuccess()) {
                    for (Database.Error error : dr.getErrors()) {
                        System.debug(operation + ' Error: ' + error.getMessage());
                    }
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Process special account types (USA and Europe)
    */
    private void processSpecialAccountTypes() {
        List<Account> usaAccountList = new List<Account>();
        List<Account> newEUAccountList = new List<Account>();
        Map<Id, Account> oldMapAccount = new Map<Id, Account>();
        
        for (Account acc : (List<Account>) Trigger.new) {
            if (acc.Sales_Organization__c == '1087') {
                usaAccountList.add(acc);
                if (Trigger.isUpdate) {
                    oldMapAccount.put(acc.Id, (Account) Trigger.oldMap.get(acc.Id));
                }
            }
            
            if (isEuropeAccount(acc)) {
                newEUAccountList.add(acc);
                if (Trigger.isUpdate) {
                    oldMapAccount.put(acc.Id, (Account) Trigger.oldMap.get(acc.Id));
                }
            }
        }
        
        // Process USA accounts
        if (!usaAccountList.isEmpty()) {
            Account_Team_Reassignment_2Handler reassignmentHandler = new Account_Team_Reassignment_2Handler();
            reassignmentHandler.usaAccountTeamAssignment(usaAccountList, oldMapAccount, Trigger.isUpdate);
        }
        
        // Process Europe accounts
        if (!newEUAccountList.isEmpty()) {
            Account_Team_Reassignment_2Handler reassignmentHandler = new Account_Team_Reassignment_2Handler();
            reassignmentHandler.usaAccountTeamAssignment(newEUAccountList, oldMapAccount, Trigger.isUpdate);
        }
    }
    
    /*******************************************************************************************************
    * @description : Checks if account is a Europe account
    */
    private Boolean isEuropeAccount(Account acc) {
        Set<String> europeOrgs = new Set<String>{'1027', '1044', '1048', '1049', '1054', '1057', '1067', '1075'};
        return europeOrgs.contains(acc.Sales_Organization__c);
    }
    
    /*******************************************************************************************************
    * @description : Process account team reassignments in bulk for beforeUpdate
    */
    private void processAccountTeamReassignments() {
        Map<String, AccountTeamCreationPerGeography__mdt> geoMdtMap = getGeographyMetadata();
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account acc : (List<Account>) Trigger.new) {
            if (shouldProcessForReassignment(acc, geoMdtMap)) {
                accountsToUpdate.add(acc);
                
                // Reset reassignment flag for non-Europe accounts
                if (!isEligibleForReassignment(acc)) {
                    acc.Reassign_Account_Team__c = false;
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Checks if account should be processed for reassignment
    */
    private Boolean shouldProcessForReassignment(Account acc, Map<String, AccountTeamCreationPerGeography__mdt> geoMdtMap) {
        Set<String> validGeographies = new Set<String>{'EUR', 'JPN', 'LAM', 'AFR', 'RME', 'APAC', 'IND', 'CHN'};
        
        return validGeographies.contains(acc.Geography__c) && 
               acc.Reassign_Account_Team__c && 
               geoMdtMap.containsKey(acc.Geography__c) &&
               geoMdtMap.get(acc.Geography__c).CreateAccountTeam__c;
    }
    
    /*******************************************************************************************************
    * @description : Checks if account is eligible for reassignment flag
    */
    private Boolean isEligibleForReassignment(Account acc) {
        Set<String> eligibleOrgs = new Set<String>{'1057', '1027', '1044', '1048', '1049', '1054', '1067', '1075'};
        return eligibleOrgs.contains(acc.Sales_Organization__c);
    }
    
    /*******************************************************************************************************
    * @description : Gets accounts with changed billing country
    */
    private List<Account> getAccountsWithChangedBillingCountry() {
        List<Account> changedAccounts = new List<Account>();
        
        for (Account acc : (List<Account>) Trigger.new) {
            Account oldAcc = (Account) Trigger.oldMap.get(acc.Id);
            if (acc.BillingCountry != oldAcc.BillingCountry) {
                changedAccounts.add(acc);
            }
        }
        
        return changedAccounts;
    }
    
    /*******************************************************************************************************
    * @description : Gets cached geography metadata
    */
    private static Map<String, AccountTeamCreationPerGeography__mdt> getGeographyMetadata() {
        if (geoAccountTeamMdtMap == null) {
            geoAccountTeamMdtMap = new Map<String, AccountTeamCreationPerGeography__mdt>();
            for (AccountTeamCreationPerGeography__mdt mdt : [
                SELECT CreateAccountTeam__c, Geography__c 
                FROM AccountTeamCreationPerGeography__mdt
            ]) {
                geoAccountTeamMdtMap.put(mdt.Geography__c, mdt);
            }
        }
        return geoAccountTeamMdtMap;
    }
    
    /*******************************************************************************************************
    * @description : Gets cached country mapping metadata
    */
    private static Map<String, Country_Mapping_Setting__mdt> getCountryMappingMetadata() {
        if (countryMappingCache == null) {
            countryMappingCache = Country_Mapping_Setting__mdt.getAll();
        }
        return countryMappingCache;
    }
    
    /*******************************************************************************************************
    * @description : Gets cached system admin users
    */
    private static List<User> getSystemAdminUsers() {
        if (systemAdminUsers == null) {
            systemAdminUsers = [
                SELECT Id 
                FROM User 
                WHERE User.Name = :Label.Default_Account_Owner_Name 
                LIMIT 1
            ];
        }
        return systemAdminUsers;
    }
    
    /*******************************************************************************************************
    * @description : Method used to populate Geography based on the Country provided.
    */
    public void countryMappingMethod() {
        Profile userProfile = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        
        if (userProfile.Name != Label.Integration_Profile_Name) {
            return;
        }
        
        try {
            Map<String, Country_Mapping_Setting__mdt> countryMappings = getCountryMappingMetadata();
            Map<String, String> countryCodePerCountryNameMap = new Map<String, String>();
            
            for (Country_Mapping_Setting__mdt mapping : countryMappings.values()) {
                countryCodePerCountryNameMap.put(mapping.Country_Name__c, mapping.Country_Code__c);
            }
            
            for (Account acc : (List<Account>) Trigger.new) {
                if (String.isBlank(acc.Geography__c)) {
                    if (countryCodePerCountryNameMap.containsKey(acc.BillingCountry)) {
                        acc.Geography__c = countryCodePerCountryNameMap.get(acc.BillingCountry);
                    } else {
                        acc.Geography__c = 'UNK';
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception in countryMappingMethod: ' + e.getMessage());
        }
    }
    
    /*******************************************************************************************************
    * @description : Method used to populate Region based on the Country provided.
    */
    public void populateRegionFromCountryMapping(List<Account> accounts) {
        if (accounts.isEmpty()) {
            return;
        }
        
        // Collect all unique BillingCountries from the provided accounts
        Set<String> countries = new Set<String>();
        for (Account acc : accounts) {
            if (String.isNotBlank(acc.BillingCountry)) {
                countries.add(acc.BillingCountry.toUpperCase());
            }
        }
        
        if (countries.isEmpty()) {
            return;
        }
        
        // Initialize the mapping dictionary
        Map<String, String> countryToRegionMapping = new Map<String, String>();
        Map<String, Country_Mapping_Setting__mdt> countryMappings = getCountryMappingMetadata();
        
        // Populate the mapping dictionary
        for (Country_Mapping_Setting__mdt mapping : countryMappings.values()) {
            addToCountryMapping(countryToRegionMapping, mapping.Country_Name__c, mapping.Id_Region_Bucket__c);
            addToCountryMapping(countryToRegionMapping, mapping.Alpha_2_codes__c, mapping.Id_Region_Bucket__c);
            addToCountryMapping(countryToRegionMapping, mapping.Alpha_3_codes__c, mapping.Id_Region_Bucket__c);
        }
        
        // Assign region bucket to accounts based on country mapping
        for (Account acc : accounts) {
            String billingCountryKey = String.isNotBlank(acc.BillingCountry) ? acc.BillingCountry.toUpperCase() : null;
            if (billingCountryKey != null && countryToRegionMapping.containsKey(billingCountryKey)) {
                acc.Id_Region_Bucket__c = countryToRegionMapping.get(billingCountryKey);
            }
        }
    }
    
    private void addToCountryMapping(Map<String, String> countryToRegionMapping, String countryCode, String regionBucket) {
        if (String.isNotBlank(countryCode)) {
            countryToRegionMapping.put(countryCode.toUpperCase(), regionBucket);
        }
    }
    
    /*******************************************************************************************************
    * @description : Method will update the territory info on account
    */
    public void updateAccountTerritoryInfo() {
        Map<String, Territory_Map__c> countryTerritoryMap = new Map<String, Territory_Map__c>();
        
        for (Territory_Map__c tMap : [
            SELECT Id, Country_Code__c, Sales_Organization__c, Geography__c, UpdateTerritoryInfo__c
            FROM Territory_Map__c 
            WHERE UpdateTerritoryInfo__c = true
        ]) {
            countryTerritoryMap.put(tMap.Country_Code__c, tMap);
        }
        
        for (Account acc : (List<Account>) Trigger.new) {
            if (countryTerritoryMap.containsKey(acc.BillingCountry)) {
                Territory_Map__c territoryMap = countryTerritoryMap.get(acc.BillingCountry);
                // Check for Geography. If EUR then populate Sales_Organization__c.
                if (territoryMap.Geography__c == 'EUR') {
                    acc.Sales_Organization__c = territoryMap.Sales_Organization__c;
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Method to set up Account Team Members
    */
    public AccountTeamMember setupAccountTeamMembers(Account accObj, Team_Member__c teamMember) {
        AccountTeamMember accTeamMember = new AccountTeamMember();
        accTeamMember.AccountId = accObj.Id;
        accTeamMember.AccountAccessLevel = teamMember.Account_Access__c;
        accTeamMember.TeamMemberRole = teamMember.Team_Role__c;
        accTeamMember.UserId = teamMember.Member__c;
        accTeamMember.CaseAccessLevel = teamMember.Case_Access__c;
        accTeamMember.OpportunityAccessLevel = teamMember.Opportunity_Access__c;
        return accTeamMember;
    }
    
    /*******************************************************************************************************
    * @description : Method to Update the account Owner to generic System Admin User
    */
    public void updateAccountOwner() {
        List<User> systemAdminUserList = getSystemAdminUsers();
        
        if (!systemAdminUserList.isEmpty()) {
            Id systemAdminUserId = systemAdminUserList[0].Id;
            
            for (Account acc : (List<Account>) Trigger.new) {
                // If Geography is EUR or RME then update the owner to generic System Admin User
                if (acc.Geography__c == 'EUR' || acc.Geography__c == 'RME') {
                    acc.OwnerId = systemAdminUserId;
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Method to update KOR and IND regions
    */
    public void updateKORRegion() {
        try {
            List<String> cityList = new List<String>();
            List<String> stateList = new List<String>();
            List<String> indStateList = new List<String>();
            List<String> indCityList = new List<String>();
            
            // Collect cities and states for KOR and IND accounts
            for (Account acc : (List<Account>) Trigger.new) {
                if (shouldProcessKORINDRegion(acc)) {
                    if (acc.Geography__c == 'KOR') {
                        if (String.isNotBlank(acc.BillingCity)) cityList.add(acc.BillingCity);
                        if (String.isNotBlank(acc.BillingState)) stateList.add(acc.BillingState);
                    } else if (acc.Geography__c == 'IND') {
                        if (String.isNotBlank(acc.BillingState)) indStateList.add(acc.BillingState);
                        if (String.isNotBlank(acc.BillingCity)) indCityList.add(acc.BillingCity);
                    }
                }
            }
            
            // Process KOR territory mapping
            if (!cityList.isEmpty() && !stateList.isEmpty()) {
                processKORTerritoryMapping(cityList, stateList);
            }
            
            // Process IND territory mapping
            if (!indStateList.isEmpty()) {
                processINDTerritoryMapping(indStateList, indCityList);
            }
            
        } catch (Exception e) {
            System.debug('Exception in updateKORRegion: ' + e.getMessage() + ' at line ' + e.getLineNumber());
        }
    }
    
    /*******************************************************************************************************
    * @description : Checks if account should be processed for KOR/IND region update
    */
    private Boolean shouldProcessKORINDRegion(Account acc) {
        if (Trigger.isUpdate) {
            Account oldAcc = (Account) Trigger.oldMap.get(acc.Id);
            return (acc.BillingCity != oldAcc.BillingCity || acc.BillingState != oldAcc.BillingState) &&
                   (acc.Geography__c == 'KOR' || acc.Geography__c == 'IND');
        } else {
            return acc.Geography__c == 'KOR' || acc.Geography__c == 'IND';
        }
    }
    
    /*******************************************************************************************************
    * @description : Process KOR territory mapping
    */
    private void processKORTerritoryMapping(List<String> cityList, List<String> stateList) {
        Map<String, Territory_Map__c> territoryMapPerCityAndStateMap = new Map<String, Territory_Map__c>();
        
        for (Territory_Map__c ter : [
            SELECT City__c, State_Province__c, ID_Region__c, CM_Region__c 
            FROM Territory_Map__c
            WHERE City__c IN :cityList AND State_Province__c IN :stateList
            AND RecordType.DeveloperName = 'KOR_Territory_Map'
        ]) {
            String city = ter.City__c.toLowerCase();
            String state = ter.State_Province__c.toLowerCase();
            String idOrCm = ter.ID_Region__c != null ? 'id' : 'cm';
            String key = city + '-' + state + '-' + idOrCm;
            territoryMapPerCityAndStateMap.put(key, ter);
        }
        
        // Update accounts with KOR region data
        for (Account acc : (List<Account>) Trigger.new) {
            if (acc.Geography__c == 'KOR' && String.isNotBlank(acc.BillingCity) && String.isNotBlank(acc.BillingState)) {
                String city = acc.BillingCity.toLowerCase();
                String state = acc.BillingState.toLowerCase();
                String cityAndState = city + '-' + state;
                
                String idKey = cityAndState + '-id';
                if (territoryMapPerCityAndStateMap.containsKey(idKey)) {
                    acc.ID_Region__c = territoryMapPerCityAndStateMap.get(idKey).ID_Region__c;
                } else {
                    acc.ID_Region__c = '';
                }
                
                String cmKey = cityAndState + '-cm';
                if (territoryMapPerCityAndStateMap.containsKey(cmKey)) {
                    acc.CM_Region__c = territoryMapPerCityAndStateMap.get(cmKey).CM_Region__c;
                } else {
                    acc.CM_Region__c = '';
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Process IND territory mapping
    */
    private void processINDTerritoryMapping(List<String> indStateList, List<String> indCityList) {
        Map<String, Territory_Map__c> territoryMapPerStateMap = new Map<String, Territory_Map__c>();
        Map<String, Territory_Map__c> territoryMapPerCityAndStateMap = new Map<String, Territory_Map__c>();
        
        for (Territory_Map__c ter : [
            SELECT City__c, State_Province__c, ID_Region__c, CM_Region__c, State_Code__c 
            FROM Territory_Map__c
            WHERE (City__c IN :indCityList OR State_Code__c IN :indStateList OR State_Province__c IN :indStateList)
            AND RecordType.DeveloperName = 'IND_Territory_Map'
        ]) {
            if (String.isNotBlank(ter.State_Code__c)) {
                territoryMapPerStateMap.put(ter.State_Code__c.toLowerCase(), ter);
            }
            
            if (String.isNotBlank(ter.City__c) && String.isNotBlank(ter.State_Province__c)) {
                String city = ter.City__c.toLowerCase();
                String state = ter.State_Province__c.toLowerCase();
                String idOrCm = ter.ID_Region__c != null ? 'id' : 'cm';
                String key = city + '-' + state + '-' + idOrCm;
                territoryMapPerCityAndStateMap.put(key, ter);
            }
        }
        
        // Update accounts with IND region data
        for (Account acc : (List<Account>) Trigger.new) {
            if (acc.Geography__c == 'IND' && String.isNotBlank(acc.BillingState)) {
                String state = acc.BillingState.toLowerCase();
                
                // Update BillingState if mapping exists
                if (territoryMapPerStateMap.containsKey(state)) {
                    acc.BillingState = territoryMapPerStateMap.get(state).State_Province__c;
                }
                
                if (String.isNotBlank(acc.BillingCity)) {
                    String city = acc.BillingCity.toLowerCase();
                    String normalizedState = acc.BillingState.toLowerCase();
                    String cityAndState = city + '-' + normalizedState;
                    
                    String idKey = cityAndState + '-id';
                    if (territoryMapPerCityAndStateMap.containsKey(idKey)) {
                        acc.ID_Region__c = territoryMapPerCityAndStateMap.get(idKey).ID_Region__c;
                    }
                    
                    String cmKey = cityAndState + '-cm';
                    if (territoryMapPerCityAndStateMap.containsKey(cmKey)) {
                        acc.CM_Region__c = territoryMapPerCityAndStateMap.get(cmKey).CM_Region__c;
                    }
                }
            }
        }
    }
    
    /*******************************************************************************************************
    * @description : Method to remove line break from the string
    */
    public String cleanString(String valueToClean) {
        if (String.isNotBlank(valueToClean)) {
            valueToClean = '"' + valueToClean.replaceAll('[\\n\\r]', '').trim() + '"';
        }
        return valueToClean;
    }
    
    /*******************************************************************************************************
    * @description : Method to track deleted accounts for merging
    */
    public void mergeDuplicateAccountIds(List<Account> accList) {
        for (Account a : accList) {
            System.debug('Deleting account: ' + a.Name);
        }
    }
    
    /*******************************************************************************************************
    * @description : Concatenate merged account IDs into the Master Account
    */
    public void concatenateMergedAccounts(List<Account> oldAccounts) {
        List<Account> mergedAccounts = new List<Account>();
        Set<Id> masterAccountsSet = new Set<Id>();
        Map<Account, Id> mergedAccountsMap = new Map<Account, Id>();
        
        for (Account a : oldAccounts) {
            if (a.MasterRecordId != null) {
                mergedAccountsMap.put(a, a.MasterRecordId);
                masterAccountsSet.add(a.MasterRecordId);
            }
        }
        
        if (masterAccountsSet.isEmpty()) {
            return;
        }
        
        List<Account> updatedAccounts = [
            SELECT Id, Merged_Account_IDs__c 
            FROM Account 
            WHERE Id IN :masterAccountsSet
        ];
        
        Map<Id, String> futureAccountMap = new Map<Id, String>();
        
        for (Account a : updatedAccounts) {
            String mergedAccountIdsString = String.isBlank(a.Merged_Account_IDs__c) ? '' : a.Merged_Account_IDs__c;
            String lastCharacter = mergedAccountIdsString.endsWith(',') ? ' ' : ',';
            
            for (Account mergedAccount : mergedAccountsMap.keySet()) {
                if (mergedAccountsMap.get(mergedAccount) == a.Id && String.isNotBlank(mergedAccount.Merged_Account_IDs__c)) {
                    mergedAccountIdsString += lastCharacter + mergedAccount.Merged_Account_IDs__c;
                }
            }
            
            futureAccountMap.put(a.Id, mergedAccountIdsString);
        }
        
        // CRITICAL FIX: Check if running in batch context before calling future method
        if (System.isBatch()) {
            System.debug('Running in batch context - updating accounts synchronously');
            updateMergedAccountIdsSynchronously(futureAccountMap);
        } else {
            System.debug('Not in batch context - using future method');
            accountMerge(futureAccountMap);
        }
    }
    
    /*******************************************************************************************************
    * @description : Update merged account IDs synchronously for batch context
    */
    private void updateMergedAccountIdsSynchronously(Map<Id, String> accountUpdatesMap) {
        try {
            List<Account> accList = new List<Account>();
            for (Id accountId : accountUpdatesMap.keySet()) {
                Account acc = new Account(
                    Id = accountId, 
                    Merged_Account_IDs__c = accountUpdatesMap.get(accountId)
                );
                accList.add(acc);
            }
            
            if (!accList.isEmpty()) {
                Database.SaveResult[] results = Database.update(accList, false);
                
                // Log any errors
                for (Integer i = 0; i < results.size(); i++) {
                    if (!results[i].isSuccess()) {
                        for (Database.Error error : results[i].getErrors()) {
                            System.debug('Error updating merged account IDs: ' + error.getMessage());
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception in updateMergedAccountIdsSynchronously: ' + e.getMessage());
        }
    }
    
    /*******************************************************************************************************
    * @description : Future method to update merged account IDs
    */
    @future
    public static void accountMerge(Map<Id, String> futureAccountMap) {
        List<Account> accList = new List<Account>();
        for (Id accountId : futureAccountMap.keySet()) {
            Account acc = new Account(
                Id = accountId, 
                Merged_Account_IDs__c = futureAccountMap.get(accountId)
            );
            accList.add(acc);
        }
        
        if (!accList.isEmpty()) {
            try {
                update accList;
            } catch (Exception e) {
                System.debug('Exception in accountMerge future method: ' + e.getMessage());
            }
        }
    }

    /*
* @MethodComments
* @MethodName: updateSalesRepCM
* @MethodDescription: Updates SalesRepCM__c field based on Zip_Code_Mapping__c object matches
* @MethodParam: NA
* @returnType: Void
*/
public void updateSalesRepCM() {
        // Collect filter values from all accounts
        Set<String> zipCodes = new Set<String>();
        Set<String> salesOrgs = new Set<String>();
        Set<String> territories = new Set<String>();
        
        for (Account acc : (List<Account>)Trigger.new) {
            if (String.isNotBlank(acc.BillingPostalCode)) {
                zipCodes.add(acc.BillingPostalCode);
            }
            if (String.isNotBlank(acc.Sales_Organization__c)) {
                salesOrgs.add(acc.Sales_Organization__c);
            }
            if (String.isNotBlank(acc.ID_Sales_Territory__c)) {
                territories.add(acc.ID_Sales_Territory__c);
            }
        }
        
        // Single query for all potential matches
        Map<String, String> mappingToSalesRep = new Map<String, String>();
        
        if (!zipCodes.isEmpty() || !salesOrgs.isEmpty() || !territories.isEmpty()) {
            for (Zip_Code_Mapping__c mapping : [
                SELECT Zip_Code__c, Sales_Organization__c, ID_Sales_Territory__c, SalesRepCM__c
                FROM Zip_Code_Mapping__c 
                WHERE (Zip_Code__c IN :zipCodes OR Sales_Organization__c IN :salesOrgs OR ID_Sales_Territory__c IN :territories)
                AND SalesRepCM__c != null
            ]) {
                // Create lookup key: zip|salesorg|territory
                String key = String.valueOf(mapping.Zip_Code__c) + '|' + 
                            String.valueOf(mapping.Sales_Organization__c) + '|' + 
                            String.valueOf(mapping.ID_Sales_Territory__c);
                mappingToSalesRep.put(key, mapping.SalesRepCM__c);
            }
        }
        
        // Update accounts with matching SalesRepCM
        for (Account acc : (List<Account>)Trigger.new) {
            String accountKey = String.valueOf(acc.BillingPostalCode) + '|' + 
                            String.valueOf(acc.Sales_Organization__c) + '|' + 
                            String.valueOf(acc.ID_Sales_Territory__c);
            
            if (mappingToSalesRep.containsKey(accountKey)) {
                acc.SalesRepCM__c = mappingToSalesRep.get(accountKey);
            }
        }
    }
}