import { z } from 'zod';

// Task categories
export const CategoryEnum = z.enum(['scheduling', 'finance', 'technical', 'safety', 'general']);
export type Category = z.infer<typeof CategoryEnum>;

// Task priorities
export const PriorityEnum = z.enum(['high', 'medium', 'low']);
export type Priority = z.infer<typeof PriorityEnum>;

// Task statuses
export const StatusEnum = z.enum(['pending', 'in_progress', 'completed']);
export type Status = z.infer<typeof StatusEnum>;

// Create task request schema
export const CreateTaskSchema = z.object({
    title: z.string().min(1, 'Title is required').max(200, 'Title too long'),
    description: z.string().max(2000, 'Description too long').optional(),
    category: CategoryEnum.optional(), // Will be auto-classified if not provided
    priority: PriorityEnum.optional(), // Will be auto-classified if not provided
    assigned_to: z.string().max(100).optional(),
    due_date: z.string().datetime().optional(),
});
export type CreateTaskInput = z.infer<typeof CreateTaskSchema>;

// Update task request schema
export const UpdateTaskSchema = z.object({
    title: z.string().min(1).max(200).optional(),
    description: z.string().max(2000).optional(),
    category: CategoryEnum.optional(),
    priority: PriorityEnum.optional(),
    status: StatusEnum.optional(),
    assigned_to: z.string().max(100).optional(),
    due_date: z.string().datetime().optional(),
}).refine(data => Object.keys(data).length > 0, {
    message: 'At least one field must be provided for update',
});
export type UpdateTaskInput = z.infer<typeof UpdateTaskSchema>;

// Query parameters for listing tasks
export const TaskQuerySchema = z.object({
    status: StatusEnum.optional(),
    category: CategoryEnum.optional(),
    priority: PriorityEnum.optional(),
    search: z.string().optional(),
    limit: z.coerce.number().min(1).max(100).default(20),
    offset: z.coerce.number().min(0).default(0),
});
export type TaskQueryInput = z.infer<typeof TaskQuerySchema>;

// Task response interface
export interface Task {
    id: string;
    title: string;
    description: string | null;
    category: Category;
    priority: Priority;
    status: Status;
    assigned_to: string | null;
    due_date: string | null;
    extracted_entities: Record<string, unknown>;
    suggested_actions: string[];
    created_at: string;
    updated_at: string;
}

// Task history entry interface
export interface TaskHistory {
    id: string;
    task_id: string;
    action: 'created' | 'updated' | 'status_changed' | 'completed';
    old_value: Record<string, unknown> | null;
    new_value: Record<string, unknown> | null;
    changed_by: string;
    changed_at: string;
}
