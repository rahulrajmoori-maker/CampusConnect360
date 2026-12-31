public class EntranceScoreRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'MIN_ENTRANCE');
        Decimal minScore = resolveThreshold(config, 50.0);
        Decimal actual = (ctx.application != null) ? ctx.application.Entrance_Score__c : null;
        if (actual == null) {
            result.addOutcome(ruleId, false, 'Entrance score is missing.');
            return;
        }
        Boolean passed = actual >= minScore;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Entrance score is below the required minimum threshold.')
        );
    }
}
