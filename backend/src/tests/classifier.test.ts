import {
    classifyCategory,
    classifyPriority,
    extractEntities,
    getSuggestedActions,
    classifyTask,
} from '../services/classifier';

describe('Auto-Classification Service', () => {

    describe('classifyCategory', () => {
        it('should classify scheduling tasks', () => {
            expect(classifyCategory('Schedule a meeting with the team')).toBe('scheduling');
            expect(classifyCategory('Call the client tomorrow')).toBe('scheduling');
            expect(classifyCategory('Book appointment with dentist')).toBe('scheduling');
        });

        it('should classify finance tasks', () => {
            expect(classifyCategory('Pay the invoice for supplies')).toBe('finance');
            expect(classifyCategory('Review budget allocation')).toBe('finance');
            expect(classifyCategory('Process expense report')).toBe('finance');
        });

        it('should classify technical tasks', () => {
            expect(classifyCategory('Fix the login bug')).toBe('technical');
            expect(classifyCategory('Install new software')).toBe('technical');
            expect(classifyCategory('Debug the error in production')).toBe('technical');
        });

        it('should classify safety tasks', () => {
            expect(classifyCategory('Conduct safety inspection')).toBe('safety');
            expect(classifyCategory('Check PPE compliance')).toBe('safety');
            expect(classifyCategory('Report the hazard')).toBe('safety');
        });

        it('should default to general for unrecognized tasks', () => {
            expect(classifyCategory('Do something random')).toBe('general');
            expect(classifyCategory('Complete the task')).toBe('general');
        });
    });

    describe('classifyPriority', () => {
        it('should detect high priority tasks', () => {
            expect(classifyPriority('This is urgent!')).toBe('high');
            expect(classifyPriority('Need this ASAP')).toBe('high');
            expect(classifyPriority('Complete today please')).toBe('high');
            expect(classifyPriority('Critical issue needs attention')).toBe('high');
        });

        it('should detect medium priority tasks', () => {
            expect(classifyPriority('This is important')).toBe('medium');
            expect(classifyPriority('Finish this week')).toBe('medium');
            expect(classifyPriority('Needed soon')).toBe('medium');
        });

        it('should detect low priority tasks', () => {
            expect(classifyPriority('No rush on this')).toBe('low');
            expect(classifyPriority('Do this whenever possible')).toBe('low');
            expect(classifyPriority('Low priority item')).toBe('low');
        });

        it('should default to medium for unrecognized priority', () => {
            expect(classifyPriority('Just a regular task')).toBe('medium');
        });
    });

    describe('extractEntities', () => {
        it('should extract dates', () => {
            const result = extractEntities('Meeting tomorrow at 3pm');
            expect(result.dates).toContain('tomorrow');
        });

        it('should extract people names', () => {
            const result = extractEntities('Schedule meeting with John Smith');
            expect(result.people).toContain('John Smith');
        });

        it('should extract locations', () => {
            const result = extractEntities('Meeting at Conference Room A');
            expect(result.locations.length).toBeGreaterThan(0);
        });

        it('should extract action verbs', () => {
            const result = extractEntities('Schedule, review, and complete the task');
            expect(result.actionVerbs).toContain('schedule');
            expect(result.actionVerbs).toContain('review');
            expect(result.actionVerbs).toContain('complete');
        });
    });

    describe('getSuggestedActions', () => {
        it('should return scheduling actions for scheduling category', () => {
            const actions = getSuggestedActions('scheduling');
            expect(actions).toContain('Block calendar');
            expect(actions).toContain('Send invite');
        });

        it('should return finance actions for finance category', () => {
            const actions = getSuggestedActions('finance');
            expect(actions).toContain('Check budget');
            expect(actions).toContain('Get approval');
        });

        it('should return general actions for unknown category', () => {
            const actions = getSuggestedActions('unknown');
            expect(actions).toContain('Review task');
        });
    });

    describe('classifyTask (integration)', () => {
        it('should classify a complete task correctly', () => {
            const result = classifyTask(
                'Schedule urgent meeting with John today',
                'Discuss budget allocation at Conference Room B'
            );

            expect(result.category).toBe('scheduling');
            expect(result.priority).toBe('high');
            expect(result.extractedEntities.dates).toContain('today');
            expect(result.extractedEntities.people).toContain('John');
            expect(result.suggestedActions).toContain('Block calendar');
        });

        it('should handle tasks with minimal information', () => {
            const result = classifyTask('Complete the report');

            expect(result.category).toBe('general');
            expect(result.priority).toBe('medium');
            expect(result.suggestedActions.length).toBeGreaterThan(0);
        });
    });
});
