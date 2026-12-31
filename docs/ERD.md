# CampusConnect 360 — Entity Relationship Diagram

```mermaid
erDiagram
    Campus__c ||--o{ Programme__c : "Master-Detail (Campus__c)"
    User ||--o{ Campus__c : "Lookup (Campus_Director__c)"
    Contact ||--o{ Application__c : "Lookup (Applicant__c, Req)"
    Programme__c ||--o{ Application__c : "Lookup (Programme__c)"
    Application__c ||--o{ Application_Document__c : "Master-Detail"
    Document_Type__c ||--o{ Application_Document__c : "Master-Detail"
    Application__c ||--o{ Interview__c : "Master-Detail"
    User ||--o{ Interview__c : "Lookup (Interviewer__c)"
    Application__c ||--o{ Scholarship__c : "Master-Detail"
    Account ||--o{ Placement_Drive__c : "Lookup (Company__c)"
    Campus__c ||--o{ Placement_Drive__c : "Lookup (Campus__c)"
    Placement_Drive__c ||--o{ Drive_Programme__c : "Master-Detail (Junction)"
    Programme__c ||--o{ Drive_Programme__c : "Master-Detail (Junction)"
    Placement_Drive__c ||--o{ Drive_Application__c : "Master-Detail"
    Contact ||--o{ Drive_Application__c : "Lookup (Student__c, Req)"
    Programme__c ||--o{ Contact : "Lookup (Programme__c)"
```

> `Application__c.Programme__c` is intentionally a **Lookup** (not Master-Detail) to support independent ownership, `Private` OWD, and campus-based Apex managed sharing.
