public class EligibilityContext {
    public Application__c application { get; set; }
    public Contact applicant { get; set; }
    public Programme__c programme { get; set; }
    public String recordTypeDeveloperName { get; set; }

    public EligibilityContext(
        Application__c application,
        Contact applicant,
        Programme__c programme,
        String recordTypeDeveloperName
    ) {
        this.application = application;
        this.applicant = applicant;
        this.programme = programme;
        this.recordTypeDeveloperName = recordTypeDeveloperName;
    }
}
