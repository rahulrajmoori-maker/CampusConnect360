public class BacklogRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'MAX_BACKLOGS');
        Decimal maxBacklogs = resolveThreshold(config, 2);
        if (ctx.applicant == null || ctx.applicant.Active_Backlogs__c == null) {
            return;
        }
        Boolean passed = ctx.applicant.Active_Backlogs__c <= maxBacklogs;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Active backlogs exceed the maximum permitted limit.')
        );
    }
}
