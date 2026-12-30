public class AgeLimitRule extends ThresholdRule {
    public override void evaluate(EligibilityContext ctx, Eligibility_Rule_Config__mdt config, EligibilityResult result) {
        String ruleId = resolveId(config, 'MIN_AGE');
        Integer minAge = resolveThreshold(config, 17).intValue();
        Date dob = (ctx.applicant != null) ? ctx.applicant.Date_of_Birth__c : null;
        if (dob == null) {
            result.addOutcome(ruleId, false, 'Applicant date of birth is missing.');
            return;
        }
        Integer age = Date.today().year() - dob.year();
        if (Date.today().month() < dob.month() || (Date.today().month() == dob.month() && Date.today().day() < dob.day())) {
            age--;
        }
        Boolean passed = age >= minAge;
        result.addOutcome(
            ruleId,
            passed,
            passed ? 'OK' : resolveMessage(config, 'Applicant does not meet the minimum age requirement.')
        );
    }
}
