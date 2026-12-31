public class InternationalDocumentRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'INTL_DOC_PASSPORT');
        Boolean isInternational = (ctx.recordTypeDeveloperName == 'International')
            || (ctx.application != null && ctx.application.Quota__c == 'International');
        if (!isInternational) {
            return;
        }
        Boolean passed = (ctx.application != null && String.isNotBlank(ctx.application.Passport_Number__c));
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'International applications require a valid Passport Number.')
        );
    }
}
