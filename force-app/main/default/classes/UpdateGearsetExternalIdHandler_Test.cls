@isTest
public class UpdateGearsetExternalIdHandler_Test {
@testSetup static void setup(){
        SBQQ__PriceRule__c priceRule = new SBQQ__PriceRule__c();
        
        // Populate the fields based on the provided sample data
        priceRule.Description__c = 'Set the EUA Product box to True if product code is 190000, 195000, 195260, 195264, or 192000.';
        priceRule.SBQQ__Active__c = true;
        priceRule.SBQQ__ConditionsMet__c = 'Any';
        priceRule.SBQQ__ConfiguratorEvaluationEvent__c = 'Save';
        priceRule.SBQQ__EvaluationEvent__c = 'On Calculate;After Calculate';
        priceRule.SBQQ__EvaluationOrder__c = 900.0;
        priceRule.SBQQ__TargetObject__c = 'Calculator';

        insert priceRule;
        
        SBQQ__ProductRule__c productRule = new SBQQ__ProductRule__c(Name = 'price rule test', SBQQ__ConditionsMet__c = 'All', 
        SBQQ__Scope__c = 'Quote', SBQQ__Type__c = 'Selection', SBQQ__EvaluationEvent__c = 'Always');
        insert productRule;
        
        Product2 product = new Product2(Name = 'ID Now Instrument', isActive = true);
        insert product;
    }

    @isTest static void validateCPQTermPricingInsert() {
        system.debug('test');
        CPQ_Term_Pricing__c cp= new CPQ_Term_Pricing__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCustomActionConditionInsert() {
        SBQQ__CustomAction__c cp= new SBQQ__CustomAction__c(Name = 'Custom Action', SBQQ__DisplayOrder__c = 1);
        insert cp;
        SBQQ__CustomActionCondition__c cac= new SBQQ__CustomActionCondition__c(SBQQ__CustomAction__c = cp.Id, Name = 'test');
         try{
            insert cac;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCPQApprovalThresholdsInsert() {
        CPQ_Approval_Thresholds__c cp= new CPQ_Approval_Thresholds__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateLookupQueryInsert() {
        SBQQ__LookupQuery__c cp= new SBQQ__LookupQuery__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void insertErrorConditionInsert() {
        SBQQ__ErrorCondition__c cp= new SBQQ__ErrorCondition__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateOptionInsert() {
        Product2 optionalsku = new Product2(Name = 'ID Now Instrument', isActive = true);
        insert optionalsku;
        Product2 configuredsku = new Product2(Name = 'BOM', isActive = true);
        insert configuredsku;
        SBQQ__ProductOption__c cp= new SBQQ__ProductOption__c(SBQQ__Number__c = 1, SBQQ__OptionalSKU__c = optionalsku.Id, SBQQ__ConfiguredSKU__c = configuredsku.Id);
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validatePriceRuleInsert() {
        SBQQ__PriceRule__c priceRule = new SBQQ__PriceRule__c();
        insert priceRule;
        SBQQ__PriceCondition__c cp= new SBQQ__PriceCondition__c(SBQQ__Rule__c = priceRule.Id, SBQQ__Object__c = 'Quote', SBQQ__Operator__c = 'equals', SBQQ__FilterType__c = 'Value', SBQQ__Field__c = 'SBQQ__ProductCode__c');
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void vlidateCPQGroupPricingInsert() {
        CPQ_Group_Pricing__c cp= new CPQ_Group_Pricing__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCPQMultiAssayDiscountInsert() {
        CPQ_Multi_Assay_Discount__c cp= new CPQ_Multi_Assay_Discount__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void vlidateLookupDataInsert() {
        SBQQ__LookupData__c cp= new SBQQ__LookupData__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateSummaryVariableInsert() {
        SBQQ__SummaryVariable__c sv= new SBQQ__SummaryVariable__c(Name = 'sumvar', SBQQ__AggregateFunction__c = 'Sum', SBQQ__TargetObject__c = 'Quote Line', 
                                        SBQQ__Operator__c = 'equals', SBQQ__AggregateField__c = 'Quantity');
         try{
            insert sv;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateDistributorPricingInsert() {
        Distributor_Pricing__c cp= new Distributor_Pricing__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCPQUtilizationPricingInsert() {
        CPQ_Utilization_Pricing__c cp= new CPQ_Utilization_Pricing__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateEPVariableInsert() {
        Economic_Profitability_Variable__c cp= new Economic_Profitability_Variable__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void insertCPQVolumeDiscountInsert() {
        CPQ_Volume_Discount__c cp= new CPQ_Volume_Discount__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void insertProductRuleInsert() {
        SBQQ__ProductRule__c cp= new SBQQ__ProductRule__c(id='a347e000000T1LoAAK');
        
         try{
            update cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateProductRuleInsert() {
        SBQQ__ProductRule__c cp= new SBQQ__ProductRule__c(id='a347e000000T1LoAAK');
        
         try{
            delete cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    
    @isTest static void validateCustomActionInsert() {
        SBQQ__CustomAction__c cp= new SBQQ__CustomAction__c(Name = 'Custom Action', SBQQ__DisplayOrder__c = 1);
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateConfigurationRuleInsert() {
        Test.startTest();
        SBQQ__ProductRule__c productRule = new SBQQ__ProductRule__c(Name = 'price rule test', SBQQ__ConditionsMet__c = 'All', 
        SBQQ__Scope__c = 'Product', SBQQ__Type__c = 'Selection', SBQQ__EvaluationEvent__c = 'Always');
        insert productRule;
        
        Product2 product = new Product2(Name = 'ID Now Instrument', isActive = true);
        insert product;
        
        SBQQ__ConfigurationRule__c cp= new SBQQ__ConfigurationRule__c(SBQQ__ProductRule__c = productRule.Id, SBQQ__Product__c = product.Id);
        
         try{
            insert cp;
            update cp;
        }catch(Exception ex){
            System.debug(ex);
        }
        Test.stopTest();
    }
    @isTest static void validateSearchFilterInsert() {
        SBQQ__SearchFilter__c cp= new SBQQ__SearchFilter__c(Name = 'Filter', SBQQ__TargetObject__c = 'Product', SBQQ__Operator__c = 'equals');
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCustomScriptInsert() {
        SBQQ__CustomScript__c cp= new SBQQ__CustomScript__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCPQRegionalPricingInsert() {
        CPQ_Regional_Pricing__c cp= new CPQ_Regional_Pricing__c();
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void ValidatePriceActionInsert() {
        SBQQ__PriceRule__c priceRule = new SBQQ__PriceRule__c(Name = 'test price rule', SBQQ__ConditionsMet__c = 'All', SBQQ__TargetObject__c = 'Calculator');
        insert priceRule;
        SBQQ__PriceAction__c cp= new SBQQ__PriceAction__c(SBQQ__Rule__c = priceRule.Id, SBQQ__TargetObject__c = 'SBQQ__QuoteLine__c', SBQQ__Field__c = 'SBQQ__SpecialPrice__c');
         try{
            insert cp;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateProductActionInsert() {
        SBQQ__ProductRule__c productRule = new SBQQ__ProductRule__c(Name = 'price rule test', SBQQ__ConditionsMet__c = 'All', 
        SBQQ__Scope__c = 'Product', SBQQ__Type__c = 'Selection', SBQQ__EvaluationEvent__c = 'Always');
        insert productRule;
        SBQQ__ProductAction__c ca= new SBQQ__ProductAction__c(SBQQ__Rule__c = productRule.Id, SBQQ__Type__c = 'Add');
         try{
            insert ca;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateCPQChannelPriceInsert() {
    Product2 product = new Product2(Name = 'ID Now Instrument', isActive = true);
        insert product;
        CPQ_Channel_Price_Floor__c cpf = new CPQ_Channel_Price_Floor__c(Product__c = product.id);
         try{
            insert cpf;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
    @isTest static void validateErrorConditionInsert() {
        SBQQ__ProductRule__c productRule = new SBQQ__ProductRule__c(Name = 'price rule test', SBQQ__ConditionsMet__c = 'All', 
        SBQQ__Scope__c = 'Quote', SBQQ__Type__c = 'Validation', SBQQ__EvaluationEvent__c = 'Always', SBQQ__ErrorMessage__c = 'test message');
        insert productRule;
        SBQQ__SummaryVariable__c sv= new SBQQ__SummaryVariable__c(Name = 'sumvar', SBQQ__AggregateFunction__c = 'Sum', SBQQ__TargetObject__c = 'Quote Line', 
                                        SBQQ__Operator__c = 'equals', SBQQ__AggregateField__c = 'Quantity');
        SBQQ__ErrorCondition__c ec = new SBQQ__ErrorCondition__c (SBQQ__Rule__c = productRule.Id, SBQQ__TestedObject__c = 'Quote Line', SBQQ__TestedVariable__c = sv.Id, 
                                     SBQQ__Operator__c = 'equals', SBQQ__FilterType__c = 'Value');
         try{
            ec.SBQQ__TestedVariable__c = sv.Id;
            //insert ec;
        }catch(Exception ex){
            System.debug(ex);
        }
    }
}