public class MinimumCgpaRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'MIN_CGPA');
        Decimal minCgpa = resolveThreshold(config, 6.0);
        if (ctx.applicant == null || ctx.applicant.CGPA__c == null) {
            // Optional for applicants without prior CGPA (e.g. fresh high school entrants)
            return;
        }
        Boolean passed = ctx.applicant.CGPA__c >= minCgpa;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Applicant CGPA is below the minimum required threshold.')
        );
    }
}
