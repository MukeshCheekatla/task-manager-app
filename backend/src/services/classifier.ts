/**
 * Auto-classification service for task categorization, priority detection,
 * entity extraction, and suggested actions generation.
 */

// Category keywords mapping
const categoryKeywords: Record<string, string[]> = {
    scheduling: ['meeting', 'schedule', 'call', 'appointment', 'deadline', 'calendar', 'reschedule', 'book', 'reserve'],
    finance: ['payment', 'invoice', 'bill', 'budget', 'cost', 'expense', 'money', 'price', 'salary', 'tax', 'receipt'],
    technical: ['bug', 'fix', 'error', 'install', 'repair', 'maintain', 'update', 'upgrade', 'debug', 'code', 'deploy'],
    safety: ['safety', 'hazard', 'inspection', 'compliance', 'ppe', 'accident', 'emergency', 'risk', 'danger'],
};

// Priority keywords mapping
const priorityKeywords: Record<string, string[]> = {
    high: ['urgent', 'asap', 'immediately', 'today', 'critical', 'emergency', 'now', 'right away'],
    medium: ['soon', 'this week', 'important', 'needed', 'tomorrow', 'next few days', 'priority'],
    low: ['whenever', 'eventually', 'low priority', 'when possible', 'no rush'],
};

// Suggested actions by category
const suggestedActionsByCategory: Record<string, string[]> = {
    scheduling: ['Block calendar', 'Send invite', 'Prepare agenda', 'Set reminder'],
    finance: ['Check budget', 'Get approval', 'Generate invoice', 'Update records'],
    technical: ['Diagnose issue', 'Check resources', 'Assign technician', 'Document fix'],
    safety: ['Conduct inspection', 'File report', 'Notify supervisor', 'Update checklist'],
    general: ['Review task', 'Assign responsibility', 'Set deadline', 'Follow up'],
};

/**
 * Classify task category based on keywords in title and description
 */
export function classifyCategory(text: string): string {
    const lowerText = text.toLowerCase();

    for (const [category, keywords] of Object.entries(categoryKeywords)) {
        for (const keyword of keywords) {
            if (lowerText.includes(keyword)) {
                return category;
            }
        }
    }

    return 'general';
}

/**
 * Detect priority level based on urgency keywords
 */
export function classifyPriority(text: string): string {
    const lowerText = text.toLowerCase();

    // Check high priority first
    for (const keyword of priorityKeywords.high) {
        if (lowerText.includes(keyword)) {
            return 'high';
        }
    }

    // Check medium priority
    for (const keyword of priorityKeywords.medium) {
        if (lowerText.includes(keyword)) {
            return 'medium';
        }
    }

    // Check low priority
    for (const keyword of priorityKeywords.low) {
        if (lowerText.includes(keyword)) {
            return 'low';
        }
    }

    return 'medium'; // default
}

/**
 * Extract entities from text (dates, people, locations, action verbs)
 */
export function extractEntities(text: string): {
    dates: string[];
    people: string[];
    locations: string[];
    actionVerbs: string[];
} {
    const entities = {
        dates: [] as string[],
        people: [] as string[],
        locations: [] as string[],
        actionVerbs: [] as string[],
    };

    // Extract dates
    const datePatterns = [
        /\b(today|tomorrow|yesterday)\b/gi,
        /\b(monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b/gi,
        /\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{1,2}/gi,
        /\b\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}\b/g,
        /\b(next|this)\s+(week|month|year)\b/gi,
    ];

    for (const pattern of datePatterns) {
        const matches = text.match(pattern);
        if (matches) {
            entities.dates.push(...matches);
        }
    }

    // Extract people (after "with", "by", "to", "from", "assign")
    const peoplePatterns = [
        /\b(?:with|by|to|from|assign(?:ed)?(?:\s+to)?)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)/g,
        /\b([A-Z][a-z]+)\s+(?:team|group|department)\b/g,
    ];

    for (const pattern of peoplePatterns) {
        let match;
        while ((match = pattern.exec(text)) !== null) {
            if (match[1]) {
                entities.people.push(match[1]);
            }
        }
    }

    // Extract locations (common location indicators)
    const locationPatterns = [
        /\b(?:at|in|near|on)\s+(?:the\s+)?([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*(?:\s+(?:room|office|building|site|floor|street))?)/g,
        /\b(room|office|building|site)\s+[A-Z0-9]+/gi,
    ];

    for (const pattern of locationPatterns) {
        let match;
        while ((match = pattern.exec(text)) !== null) {
            if (match[1] || match[0]) {
                entities.locations.push(match[1] || match[0]);
            }
        }
    }

    // Extract action verbs
    const actionVerbs = [
        'schedule', 'complete', 'review', 'fix', 'update', 'create', 'send', 'call',
        'meet', 'discuss', 'prepare', 'submit', 'check', 'inspect', 'repair', 'install',
        'order', 'approve', 'cancel', 'reschedule', 'assign', 'delegate', 'finalize',
    ];

    for (const verb of actionVerbs) {
        const pattern = new RegExp(`\\b${verb}(?:s|ed|ing)?\\b`, 'gi');
        if (pattern.test(text)) {
            entities.actionVerbs.push(verb);
        }
    }

    // Remove duplicates
    entities.dates = [...new Set(entities.dates)];
    entities.people = [...new Set(entities.people)];
    entities.locations = [...new Set(entities.locations)];
    entities.actionVerbs = [...new Set(entities.actionVerbs)];

    return entities;
}

/**
 * Get suggested actions based on category
 */
export function getSuggestedActions(category: string): string[] {
    return suggestedActionsByCategory[category] || suggestedActionsByCategory.general;
}

/**
 * Main classification function - analyzes task and returns all classification data
 */
export function classifyTask(title: string, description?: string): {
    category: string;
    priority: string;
    extractedEntities: ReturnType<typeof extractEntities>;
    suggestedActions: string[];
} {
    const fullText = `${title} ${description || ''}`;

    const category = classifyCategory(fullText);
    const priority = classifyPriority(fullText);
    const extractedEntities = extractEntities(fullText);
    const suggestedActions = getSuggestedActions(category);

    return {
        category,
        priority,
        extractedEntities,
        suggestedActions,
    };
}
