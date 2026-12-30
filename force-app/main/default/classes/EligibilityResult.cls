public class EligibilityResult {
    public Boolean isEligible { get; set; }
    public Id applicationId { get; set; }
    public List<RuleOutcome> ruleOutcomes { get; set; }
    public List<String> failureReasons { get; set; }

    public class RuleOutcome {
        public String ruleIdentifier { get; set; }
        public Boolean passed { get; set; }
        public String message { get; set; }

        public RuleOutcome(String ruleIdentifier, Boolean passed, String message) {
            this.ruleIdentifier = ruleIdentifier;
            this.passed = passed;
            this.message = message;
        }
    }

    public EligibilityResult(Id applicationId) {
        this.applicationId = applicationId;
        this.isEligible = true;
        this.ruleOutcomes = new List<RuleOutcome>();
        this.failureReasons = new List<String>();
    }

    public void addOutcome(String ruleIdentifier, Boolean passed, String message) {
        this.ruleOutcomes.add(new RuleOutcome(ruleIdentifier, passed, message));
        if (!passed) {
            this.isEligible = false;
            if (String.isNotBlank(message)) {
                this.failureReasons.add(ruleIdentifier + ': ' + message);
            }
        }
    }

    public String toSummaryString() {
        String header = isEligible ? 'ELIGIBLE' : 'INELIGIBLE';
        if (failureReasons.isEmpty()) {
            return header + ' — All applicable rules passed.';
        }
        String body = header + ' — ' + String.join(failureReasons, '; ');
        return body.length() > 1000 ? body.substring(0, 1000) : body;
    }
}
