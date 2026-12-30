public with sharing class EligibilityInvocable {
    public class Request {
        @InvocableVariable(required=true label='Application Id')
        public Id applicationId;
    }

    public class Response {
        @InvocableVariable(label='Application Id')
        public Id applicationId;
        @InvocableVariable(label='Is Eligible')
        public Boolean isEligible;
        @InvocableVariable(label='Summary')
        public String summary;
    }

    @InvocableMethod(label='Evaluate Application Eligibility' description='Bulk-evaluates Application__c eligibility using EligibilityEngine.')
    public static List<Response> evaluate(List<Request> requests) {
        List<Response> responses = new List<Response>();
        if (requests == null || requests.isEmpty()) {
            return responses;
        }
        Set<Id> appIds = new Set<Id>();
        for (Request req : requests) {
            if (req != null && req.applicationId != null) {
                appIds.add(req.applicationId);
            }
        }
        Map<Id, EligibilityResult> results = EligibilityEngine.evaluateApplications(appIds);
        for (Request req : requests) {
            Response resp = new Response();
            resp.applicationId = (req != null) ? req.applicationId : null;
            EligibilityResult res = (resp.applicationId != null) ? results.get(resp.applicationId) : null;
            if (res == null) {
                resp.isEligible = false;
                resp.summary = 'Application not found or inaccessible.';
            } else {
                resp.isEligible = res.isEligible;
                resp.summary = res.toSummaryString();
            }
            responses.add(resp);
        }
        return responses;
    }
}
