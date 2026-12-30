public interface IEligibilityRule {
    void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result);
}
