public with sharing class DriveBoardController {
    public class DriveSummaryDTO {
        @AuraEnabled public Id driveId;
        @AuraEnabled public String driveNumber;
        @AuraEnabled public String companyName;
        @AuraEnabled public String jobRole;
        @AuraEnabled public Decimal ctc;
        @AuraEnabled public Date driveDate;
        @AuraEnabled public Decimal minCgpa;
        @AuraEnabled public Decimal maxBacklogs;
        @AuraEnabled public String status;
        @AuraEnabled public List<String> eligibleProgrammes;
    }

    public class StudentEligibilityDTO {
        @AuraEnabled public Id studentId;
        @AuraEnabled public String studentName;
        @AuraEnabled public String studentCode;
        @AuraEnabled public Id programmeId;
        @AuraEnabled public String programmeName;
        @AuraEnabled public Decimal cgpa;
        @AuraEnabled public Decimal activeBacklogs;
        @AuraEnabled public Id driveApplicationId;
        @AuraEnabled public String applicationStatus;
        @AuraEnabled public Boolean isEligible;
    }

    public class ShortlistResultDTO {
        @AuraEnabled public Integer successCount;
        @AuraEnabled public Integer skippedCount;
        @AuraEnabled public List<String> errors;

        public ShortlistResultDTO() {
            this.successCount = 0;
            this.skippedCount = 0;
            this.errors = new List<String>();
        }
    }

    @AuraEnabled(cacheable=true)
    public static DriveSummaryDTO getDriveSummary(Id driveId) {
        if (driveId == null) {
            throw new AuraHandledException('Placement Drive ID is required.');
        }
        List<Placement_Drive__c> drives = [
            SELECT Id, Name, Company__r.Name, Job_Role__c, CTC__c, Drive_Date__c,
                   Minimum_CGPA__c, Maximum_Active_Backlogs__c, Status__c
            FROM Placement_Drive__c
            WHERE Id = :driveId
            WITH SYSTEM_MODE
            LIMIT 1
        ];
        if (drives.isEmpty()) {
            throw new AuraHandledException('Placement Drive not found or inaccessible.');
        }
        Placement_Drive__c pd = drives[0];
        DriveSummaryDTO dto = new DriveSummaryDTO();
        dto.driveId = pd.Id;
        dto.driveNumber = pd.Name;
        dto.companyName = (pd.Company__r != null) ? pd.Company__r.Name : 'Not Assigned';
        dto.jobRole = pd.Job_Role__c;
        dto.ctc = pd.CTC__c;
        dto.driveDate = pd.Drive_Date__c;
        dto.minCgpa = pd.Minimum_CGPA__c;
        dto.maxBacklogs = pd.Maximum_Active_Backlogs__c;
        dto.status = pd.Status__c;
        dto.eligibleProgrammes = new List<String>();
        for (Drive_Programme__c dp : [
            SELECT Programme__r.Name
            FROM Drive_Programme__c
            WHERE Placement_Drive__c = :driveId
            WITH SYSTEM_MODE
        ]) {
            if (dp.Programme__r != null && String.isNotBlank(dp.Programme__r.Name)) {
                dto.eligibleProgrammes.add(dp.Programme__r.Name);
            }
        }
        return dto;
    }

    @AuraEnabled(cacheable=true)
    public static List<StudentEligibilityDTO> getEligibleStudents(Id driveId) {
        if (driveId == null) {
            throw new AuraHandledException('Placement Drive ID is required.');
        }
        List<Placement_Drive__c> drives = [
            SELECT Id, Minimum_CGPA__c, Maximum_Active_Backlogs__c, Status__c
            FROM Placement_Drive__c
            WHERE Id = :driveId
            WITH SYSTEM_MODE
            LIMIT 1
        ];
        if (drives.isEmpty()) {
            throw new AuraHandledException('Placement Drive not found or inaccessible.');
        }
        Placement_Drive__c drive = drives[0];
        Decimal minCgpa = (drive.Minimum_CGPA__c != null) ? drive.Minimum_CGPA__c : 0;
        Decimal maxBacklogs = (drive.Maximum_Active_Backlogs__c != null) ? drive.Maximum_Active_Backlogs__c : 999;

        Set<Id> allowedProgrammeIds = new Set<Id>();
        for (Drive_Programme__c dp : [
            SELECT Programme__c
            FROM Drive_Programme__c
            WHERE Placement_Drive__c = :driveId
            WITH SYSTEM_MODE
        ]) {
            if (dp.Programme__c != null) {
                allowedProgrammeIds.add(dp.Programme__c);
            }
        }
        if (allowedProgrammeIds.isEmpty()) {
            return new List<StudentEligibilityDTO>();
        }

        // Exclude students who already accepted a placement offer on any drive
        Set<Id> placedStudentIds = new Set<Id>();
        for (Drive_Application__c accepted : [
            SELECT Student__c
            FROM Drive_Application__c
            WHERE Offer_Status__c = 'Accepted'
            WITH SYSTEM_MODE
        ]) {
            if (accepted.Student__c != null) {
                placedStudentIds.add(accepted.Student__c);
            }
        }

        List<Contact> candidates = [
            SELECT Id, Name, Student_ID__c, Programme__c, Programme__r.Name, CGPA__c, Active_Backlogs__c
            FROM Contact
            WHERE Programme__c IN :allowedProgrammeIds
              AND CGPA__c >= :minCgpa
              AND Active_Backlogs__c <= :maxBacklogs
              AND Id NOT IN :placedStudentIds
            WITH SYSTEM_MODE
            ORDER BY CGPA__c DESC, Name ASC
        ];

        Map<Id, Drive_Application__c> existingByStudent = new Map<Id, Drive_Application__c>();
        for (Drive_Application__c da : [
            SELECT Id, Student__c, Status__c
            FROM Drive_Application__c
            WHERE Placement_Drive__c = :driveId
              AND Student__c IN :candidates
            WITH SYSTEM_MODE
        ]) {
            existingByStudent.put(da.Student__c, da);
        }

        List<StudentEligibilityDTO> results = new List<StudentEligibilityDTO>();
        for (Contact c : candidates) {
            StudentEligibilityDTO dto = new StudentEligibilityDTO();
            dto.studentId = c.Id;
            dto.studentName = c.Name;
            dto.studentCode = c.Student_ID__c;
            dto.programmeId = c.Programme__c;
            dto.programmeName = (c.Programme__r != null) ? c.Programme__r.Name : '';
            dto.cgpa = c.CGPA__c;
            dto.activeBacklogs = c.Active_Backlogs__c;
            dto.isEligible = true;
            Drive_Application__c existing = existingByStudent.get(c.Id);
            if (existing != null) {
                dto.driveApplicationId = existing.Id;
                dto.applicationStatus = existing.Status__c;
            } else {
                dto.applicationStatus = 'Not Applied';
            }
            results.add(dto);
        }
        return results;
    }

    @AuraEnabled
    public static ShortlistResultDTO bulkShortlist(Id driveId, List<Id> studentIds) {
        ShortlistResultDTO summary = new ShortlistResultDTO();
        if (driveId == null) {
            throw new AuraHandledException('Placement Drive ID is required.');
        }
        if (studentIds == null || studentIds.isEmpty()) {
            return summary;
        }
        Set<Id> uniqueStudentIds = new Set<Id>(studentIds);
        List<StudentEligibilityDTO> eligibleList = getEligibleStudents(driveId);
        Map<Id, StudentEligibilityDTO> eligibleByStudent = new Map<Id, StudentEligibilityDTO>();
        for (StudentEligibilityDTO dto : eligibleList) {
            eligibleByStudent.put(dto.studentId, dto);
        }

        List<Drive_Application__c> toInsert = new List<Drive_Application__c>();
        List<Drive_Application__c> toUpdate = new List<Drive_Application__c>();
        for (Id sId : uniqueStudentIds) {
            StudentEligibilityDTO dto = eligibleByStudent.get(sId);
            if (dto == null) {
                summary.skippedCount++;
                summary.errors.add('Student ' + String.valueOf(sId) + ' is not eligible for this drive.');
                continue;
            }
            if (dto.driveApplicationId == null) {
                toInsert.add(new Drive_Application__c(
                    Placement_Drive__c = driveId,
                    Student__c = sId,
                    Status__c = 'Shortlisted'
                ));
            } else if (dto.applicationStatus == 'Applied') {
                toUpdate.add(new Drive_Application__c(
                    Id = dto.driveApplicationId,
                    Status__c = 'Shortlisted'
                ));
            } else {
                // Protect Shortlisted / Round 1 Cleared / Selected / Rejected statuses
                summary.skippedCount++;
            }
        }

        if (!toInsert.isEmpty()) {
            Database.SaveResult[] insResults = Database.insert(toInsert, false, AccessLevel.SYSTEM_MODE);
            for (Database.SaveResult sr : insResults) {
                if (sr.isSuccess()) {
                    summary.successCount++;
                } else {
                    summary.skippedCount++;
                    summary.errors.add(sr.getErrors()[0].getMessage());
                }
            }
        }
        if (!toUpdate.isEmpty()) {
            Database.SaveResult[] updResults = Database.update(toUpdate, false, AccessLevel.SYSTEM_MODE);
            for (Database.SaveResult sr : updResults) {
                if (sr.isSuccess()) {
                    summary.successCount++;
                } else {
                    summary.skippedCount++;
                    summary.errors.add(sr.getErrors()[0].getMessage());
                }
            }
        }
        return summary;
    }
}
