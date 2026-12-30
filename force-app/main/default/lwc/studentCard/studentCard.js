import { LightningElement, api } from 'lwc';

export default class StudentCard extends LightningElement {
    @api student;
    @api selected = false;

    get selectLabel() {
        return this.student ? `Select ${this.student.studentName}` : 'Select student';
    }

    handleToggle(event) {
        this.dispatchEvent(
            new CustomEvent('selectionchange', {
                detail: {
                    studentId: this.student.studentId,
                    selected: event.target.checked
                }
            })
        );
    }
}
