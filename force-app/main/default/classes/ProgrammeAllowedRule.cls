public class ProgrammeAllowedRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'PROG_ALLOWED');
        if (ctx.programme == null) {
            result.addOutcome(ruleId, false, 'Programme is missing.');
            return;
        }
        Boolean passed = ctx.programme.Is_Active__c == true;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Selected programme is inactive or unavailable for admission.')
        );
    }
}
