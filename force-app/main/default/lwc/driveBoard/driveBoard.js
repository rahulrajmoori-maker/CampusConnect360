import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import DRIVE_FILTER_CHANNEL from '@salesforce/messageChannel/DriveFilterChannel__c';
import getDriveSummary from '@salesforce/apex/DriveBoardController.getDriveSummary';
import getEligibleStudents from '@salesforce/apex/DriveBoardController.getEligibleStudents';
import bulkShortlist from '@salesforce/apex/DriveBoardController.bulkShortlist';

export default class DriveBoard extends LightningElement {
    @api recordId;

    driveSummary;
    students = [];
    selectedIds = new Set();
    filters = { programme: '', minCgpa: null, maxBacklogs: null, applicationStatus: '' };
    isLoading = false;
    isProcessing = false;
    errorMessage;
    subscription = null;
    wiredStudentsResult;

    @wire(MessageContext)
    messageContext;

    @wire(getDriveSummary, { driveId: '$recordId' })
    wiredSummary({ data, error }) {
        if (data) {
            this.driveSummary = data;
        } else if (error) {
            this.errorMessage = this.extractError(error);
        }
    }

    @wire(getEligibleStudents, { driveId: '$recordId' })
    wiredStudents(result) {
        this.wiredStudentsResult = result;
        const { data, error } = result;
        if (data) {
            this.students = data;
            this.errorMessage = undefined;
            this.isLoading = false;
        } else if (error) {
            this.students = [];
            this.errorMessage = this.extractError(error);
            this.isLoading = false;
        }
    }

    connectedCallback() {
        if (!this.subscription) {
            this.subscription = subscribe(this.messageContext, DRIVE_FILTER_CHANNEL, (message) => {
                if (message && typeof message === 'object') {
                    this.filters = {
                        programme: (message.programme || '').toLowerCase(),
                        minCgpa: message.minCgpa !== undefined ? message.minCgpa : null,
                        maxBacklogs: message.maxBacklogs !== undefined ? message.maxBacklogs : null,
                        applicationStatus: message.applicationStatus || ''
                    };
                }
            });
        }
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    get filteredStudents() {
        return this.students.filter((s) => {
            if (this.filters.programme && !(s.programmeName || '').toLowerCase().includes(this.filters.programme)) {
                return false;
            }
            if (this.filters.minCgpa !== null && (s.cgpa == null || s.cgpa < this.filters.minCgpa)) {
                return false;
            }
            if (this.filters.maxBacklogs !== null && (s.activeBacklogs == null || s.activeBacklogs > this.filters.maxBacklogs)) {
                return false;
            }
            if (this.filters.applicationStatus && s.applicationStatus !== this.filters.applicationStatus) {
                return false;
            }
            return true;
        });
    }

    get studentCards() {
        return this.filteredStudents.map((s) => ({
            student: s,
            selected: this.selectedIds.has(s.studentId)
        }));
    }

    get hasStudents() {
        return !this.isLoading && !this.errorMessage && this.filteredStudents.length > 0;
    }

    get showEmptyState() {
        return !this.isLoading && !this.errorMessage && this.filteredStudents.length === 0;
    }

    get selectedCount() {
        return this.selectedIds.size;
    }

    get isShortlistDisabled() {
        return this.isProcessing || this.selectedIds.size === 0 || !this.recordId;
    }

    get shortlistButtonLabel() {
        return this.isProcessing ? 'Shortlisting...' : `Shortlist Selected (${this.selectedIds.size})`;
    }

    handleSelectionChange(event) {
        const { studentId, selected } = event.detail;
        const next = new Set(this.selectedIds);
        if (selected) {
            next.add(studentId);
        } else {
            next.delete(studentId);
        }
        this.selectedIds = next;
    }

    async handleBulkShortlist() {
        if (this.isShortlistDisabled) {
            return;
        }
        this.isProcessing = true;
        try {
            const res = await bulkShortlist({
                driveId: this.recordId,
                studentIds: Array.from(this.selectedIds)
            });
            this.selectedIds = new Set();
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Bulk Shortlist Complete',
                    message: `Shortlisted: ${res.successCount}, Skipped: ${res.skippedCount}`,
                    variant: res.errors && res.errors.length > 0 ? 'warning' : 'success'
                })
            );
            await refreshApex(this.wiredStudentsResult);
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Shortlist Failed',
                    message: this.extractError(error),
                    variant: 'error'
                })
            );
        } finally {
            this.isProcessing = false;
        }
    }

    async handleRetry() {
        this.isLoading = true;
        this.errorMessage = undefined;
        await refreshApex(this.wiredStudentsResult);
    }

    extractError(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        }
        return 'Unable to load placement drive data.';
    }
}
