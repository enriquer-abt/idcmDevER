trigger ContractProductTrigger on Contract_Product__c(before insert, before delete, after delete, before update) {
    /** ARID-7791 **/
    Id profileId = UserInfo.getProfileId();
    String loggedUserRoleId = UserInfo.getUserRoleId();

    String profileName = [SELECT Id, Name FROM Profile WHERE Id =: profileId].Name;
    String roleName = [SELECT Id, Name FROM UserRole WHERE Id =: loggedUserRoleId].Name;
    System.debug('roleName: ' + roleName);

    /*List < Contract_Product__c > ContractProductList = [SELECT Id, Contract__c, Contract__r.Status FROM Contract_Product__c WHERE Id =: Trigger.new];
    System.debug('contractProductList: ' + ContractProductList);
    Contract contract = [SELECT Id, Status FROM Contract WHERE Id =: ContractProductList[0].Contract__c LIMIT 1][0];
    System.debug('contract: ' + contract);
    System.debug('contract status: ' + contract.Status);
    Set < Id > contractProductsSet = new Set < Id > ();*/
    
    if (roleName.contains('Sales Support') && roleName.contains('EUR') || profileName.contains('EUR')) {
        if (Trigger.isBefore && Trigger.isInsert) {        
            Map<Id,Contract> contractMap = new Map<Id,Contract>();
            Map<Id,Id> cpMap = new Map<Id,Id>();
            
            for (Contract_Product__c c: Trigger.new) {   
                cpMap.put(c.Contract__c,c.id); 
            } 
            
            if (cpMap.size() > 0) {
                for (Contract conList : [SELECT Id, Status FROM Contract WHERE Id in: cpMap.keySet()]) {
                    contractMap.put(cpMap.get(conList.id),conList);         
                }
            }
            
            for (Contract_Product__c cp: Trigger.new) {
                System.debug('cp: contract status: ' + contractMap.get(cp.id).status);
                // disable adding of contracted product if EUR Role not contains Sales Support    
                if (!roleName.contains('Sales Support') && roleName.contains('EUR')) {
                    if (contractMap.get(cp.id).status == 'Activated') {
                        System.debug('activated');
                        //cp.addError('Your Role is an not EUR Sales Support. When the contract is in Activated Status, Adding a Contract Product is not allowed.');
                    }
                }
            }
        }

        if (Trigger.isBefore && !Trigger.isInsert && !Trigger.isDelete) {        
            Map<Id,Contract> contractMap = new Map<Id,Contract>();
            Map<Id,Id> cpMap = new Map<Id,Id>();
        
            for (Contract_Product__c c: Trigger.new) {   
                cpMap.put(c.Contract__c,c.id); 
            } 
            
            if (cpMap.size() > 0) {
                for (Contract conList : [SELECT Id, Status FROM Contract WHERE Id in: cpMap.keySet()]) {
                    contractMap.put(cpMap.get(conList.id),conList);         
                }
            }    

            for (Contract_Product__c cp: Trigger.new) {
                System.debug('looping');
                System.debug('cp: contract status: ' + cp.Contract__r.Status);
                // disable edit of contracted product if EUR Role contains Sales Support
                if (roleName.contains('Sales Support') && roleName.contains('EUR')) {
                    System.debug('EUR Sales Support');
                    if (contractMap.get(cp.id).status == 'Activated') {
                        System.debug('EUR Sales Support');
                        // No additional restrictions for Sales Support users - they can edit on Activated contracts
                    }

                } else if (!roleName.contains('Sales Support') && roleName.contains('EUR')) {
                    if (contractMap.get(cp.id).status == 'Activated' || contractMap.get(cp.id).status == 'Draft') {
                        System.debug('activated');
                        cp.addError('Your Role is an not EUR Sales Support. When the contract is in Activated or Draft Status, Updating Contract Products is not allowed.');
                    }
                }
            }
        }

        if (Trigger.isBefore && Trigger.isDelete) {
            List <Contract_Product__c> ContractProductList = [SELECT Id, Contract__c, Contract__r.Status FROM Contract_Product__c WHERE Id =: Trigger.old];
            System.debug('contractProductList: ' + ContractProductList);
            Contract contract = [SELECT Id, Status FROM Contract WHERE Id =: ContractProductList[0].Contract__c LIMIT 1][0];
            
            for (Contract_Product__c cp: Trigger.old) {
                System.debug('cp: contract status: ' +contract .status);
                // disable delete of contracted product if EUR Role contains Sales Support
                if (roleName.contains('Sales Support') && roleName.contains('EUR')) {
                    System.debug('EUR Sales Support');
                    if (contract.status == 'Activated') {
                        System.debug('activated');
                        cp.addError('Your Role is an EUR Sales Support profile. When the contract is in Activated Status, Deleting Contract Products is not allowed.');
                    }

                } else if (!roleName.contains('Sales Support') && roleName.contains('EUR')) {
                    if (contract.status == 'Activated' || contract.status == 'Draft') {
                        System.debug('activated');
                       cp.addError('Your Role is an not EUR Sales Support. When the contract is in Activated or Draft Status, Deleting Contract Products is not allowed.');
                    }
                }
            }
        }
    }
}