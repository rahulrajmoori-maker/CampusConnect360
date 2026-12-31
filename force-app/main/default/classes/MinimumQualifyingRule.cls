public class MinimumQualifyingRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'MIN_QUALIFYING');
        Decimal minPct = resolveThreshold(config, 60.0);
        if (ctx.programme != null && ctx.programme.Minimum_Qualifying_Percentage__c != null) {
            minPct = ctx.programme.Minimum_Qualifying_Percentage__c;
        }
        Decimal actual = (ctx.application != null) ? ctx.application.Qualifying_Exam_Percentage__c : null;
        if (actual == null) {
            result.addOutcome(ruleId, false, 'Qualifying exam percentage is missing.');
            return;
        }
        Boolean passed = actual >= minPct;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Qualifying exam percentage is below the programme minimum.')
        );
    }
}
