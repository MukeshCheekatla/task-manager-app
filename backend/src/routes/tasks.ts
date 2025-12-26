import { Router, Request, Response, NextFunction } from 'express';
import { v4 as uuidv4 } from 'uuid';
import { ZodError } from 'zod';
import { supabase } from '../db/supabase';
import { classifyTask } from '../services/classifier';
import {
    CreateTaskSchema,
    UpdateTaskSchema,
    TaskQuerySchema,
    Task,
} from '../schemas/task';

const router = Router();

// Async handler wrapper
const asyncHandler = (fn: (req: Request, res: Response, next: NextFunction) => Promise<void>) =>
    (req: Request, res: Response, next: NextFunction) => fn(req, res, next).catch(next);

/**
 * POST /api/tasks - Create a new task with auto-classification
 */
router.post('/', asyncHandler(async (req: Request, res: Response) => {
    const validated = CreateTaskSchema.parse(req.body);

    // Run auto-classification
    const classification = classifyTask(validated.title, validated.description);

    const taskId = uuidv4();
    const now = new Date().toISOString();

    const taskData = {
        id: taskId,
        title: validated.title,
        description: validated.description || null,
        category: validated.category || classification.category,
        priority: validated.priority || classification.priority,
        status: 'pending',
        assigned_to: validated.assigned_to || null,
        due_date: validated.due_date || null,
        extracted_entities: classification.extractedEntities,
        suggested_actions: classification.suggestedActions,
        created_at: now,
        updated_at: now,
    };

    const { data, error } = await supabase.from('tasks').insert(taskData).select().single();

    if (error) {
        res.status(500).json({ error: 'Failed to create task', details: error.message });
        return;
    }

    // Log to history
    await supabase.from('task_history').insert({
        id: uuidv4(),
        task_id: taskId,
        action: 'created',
        old_value: null,
        new_value: taskData,
        changed_by: 'system',
        changed_at: now,
    });

    res.status(201).json({
        message: 'Task created successfully',
        task: data,
        classification: {
            auto_category: classification.category,
            auto_priority: classification.priority,
            extracted_entities: classification.extractedEntities,
            suggested_actions: classification.suggestedActions,
        },
    });
}));

/**
 * GET /api/tasks - List all tasks with filters and pagination
 */
router.get('/', asyncHandler(async (req: Request, res: Response) => {
    const query = TaskQuerySchema.parse(req.query);

    let dbQuery = supabase
        .from('tasks')
        .select('*', { count: 'exact' })
        .order('created_at', { ascending: false })
        .range(query.offset, query.offset + query.limit - 1);

    if (query.status) dbQuery = dbQuery.eq('status', query.status);
    if (query.category) dbQuery = dbQuery.eq('category', query.category);
    if (query.priority) dbQuery = dbQuery.eq('priority', query.priority);
    if (query.search) dbQuery = dbQuery.or(`title.ilike.%${query.search}%,description.ilike.%${query.search}%`);

    const { data, error, count } = await dbQuery;

    if (error) {
        res.status(500).json({ error: 'Failed to fetch tasks', details: error.message });
        return;
    }

    res.json({
        tasks: data,
        pagination: {
            total: count || 0,
            limit: query.limit,
            offset: query.offset,
            has_more: (query.offset + query.limit) < (count || 0),
        },
    });
}));

/**
 * GET /api/tasks/:id - Get task details with history
 */
router.get('/:id', asyncHandler(async (req: Request, res: Response) => {
    const { id } = req.params;

    const { data: task, error: taskError } = await supabase
        .from('tasks')
        .select('*')
        .eq('id', id)
        .single();

    if (taskError || !task) {
        res.status(404).json({ error: 'Task not found' });
        return;
    }

    const { data: history } = await supabase
        .from('task_history')
        .select('*')
        .eq('task_id', id)
        .order('changed_at', { ascending: false });

    res.json({ task, history: history || [] });
}));

/**
 * PATCH /api/tasks/:id - Update task
 */
router.patch('/:id', asyncHandler(async (req: Request, res: Response) => {
    const { id } = req.params;
    const validated = UpdateTaskSchema.parse(req.body);

    // Get existing task
    const { data: existingTask, error: fetchError } = await supabase
        .from('tasks')
        .select('*')
        .eq('id', id)
        .single();

    if (fetchError || !existingTask) {
        res.status(404).json({ error: 'Task not found' });
        return;
    }

    const now = new Date().toISOString();
    const updateData = { ...validated, updated_at: now };

    const { data: updatedTask, error: updateError } = await supabase
        .from('tasks')
        .update(updateData)
        .eq('id', id)
        .select()
        .single();

    if (updateError) {
        res.status(500).json({ error: 'Failed to update task', details: updateError.message });
        return;
    }

    // Determine action type for history
    const action = validated.status && validated.status !== existingTask.status
        ? (validated.status === 'completed' ? 'completed' : 'status_changed')
        : 'updated';

    await supabase.from('task_history').insert({
        id: uuidv4(),
        task_id: id,
        action,
        old_value: existingTask,
        new_value: updatedTask,
        changed_by: 'system',
        changed_at: now,
    });

    res.json({ message: 'Task updated successfully', task: updatedTask });
}));

/**
 * DELETE /api/tasks/:id - Delete task
 */
router.delete('/:id', asyncHandler(async (req: Request, res: Response) => {
    const { id } = req.params;

    const { error } = await supabase.from('tasks').delete().eq('id', id);

    if (error) {
        res.status(500).json({ error: 'Failed to delete task', details: error.message });
        return;
    }

    res.json({ message: 'Task deleted successfully' });
}));

// Zod validation error handler
router.use((err: unknown, req: Request, res: Response, next: NextFunction) => {
    if (err instanceof ZodError) {
        return res.status(400).json({
            error: 'Validation failed',
            details: err.issues.map(e => ({
                field: e.path.join('.'),
                message: e.message,
            })),
        });
    }
    next(err);
});

export default router;
