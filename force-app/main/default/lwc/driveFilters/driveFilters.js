import { LightningElement, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import DRIVE_FILTER_CHANNEL from '@salesforce/messageChannel/DriveFilterChannel__c';

export default class DriveFilters extends LightningElement {
    programme = '';
    minCgpa = null;
    maxBacklogs = null;
    applicationStatus = '';

    @wire(MessageContext)
    messageContext;

    get statusOptions() {
        return [
            { label: 'All Statuses', value: '' },
            { label: 'Not Applied', value: 'Not Applied' },
            { label: 'Applied', value: 'Applied' },
            { label: 'Shortlisted', value: 'Shortlisted' },
            { label: 'Round 1 Cleared', value: 'Round 1 Cleared' },
            { label: 'Selected', value: 'Selected' },
            { label: 'Rejected', value: 'Rejected' }
        ];
    }

    handleProgrammeChange(event) {
        this.programme = event.target.value;
    }

    handleMinCgpaChange(event) {
        this.minCgpa = event.target.value !== '' ? Number(event.target.value) : null;
    }

    handleMaxBacklogsChange(event) {
        this.maxBacklogs = event.target.value !== '' ? Number(event.target.value) : null;
    }

    handleStatusChange(event) {
        this.applicationStatus = event.detail.value;
    }

    handleApply() {
        publish(this.messageContext, DRIVE_FILTER_CHANNEL, {
            programme: this.programme || '',
            minCgpa: this.minCgpa,
            maxBacklogs: this.maxBacklogs,
            applicationStatus: this.applicationStatus || ''
        });
    }

    handleReset() {
        this.programme = '';
        this.minCgpa = null;
        this.maxBacklogs = null;
        this.applicationStatus = '';
        this.handleApply();
    }
}
