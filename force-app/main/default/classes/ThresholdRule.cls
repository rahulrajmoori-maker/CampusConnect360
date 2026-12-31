public virtual class ThresholdRule implements IEligibilityRule {
    protected Decimal resolveThreshold(Eligibility_Rule_Config__mdt config, Decimal fallback) {
        return (config != null && config.Threshold_Value__c != null) ? config.Threshold_Value__c : fallback;
    }

    protected String resolveId(Eligibility_Rule_Config__mdt config, String fallback) {
        return (config != null && String.isNotBlank(config.Rule_Identifier__c)) ? config.Rule_Identifier__c : fallback;
    }

    protected String resolveMessage(Eligibility_Rule_Config__mdt config, String fallback) {
        return (config != null && String.isNotBlank(config.Error_Message__c)) ? config.Error_Message__c : fallback;
    }

    public virtual void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        // Subclasses implement specific threshold comparisons
    }
}
