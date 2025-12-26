import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

/// Main dashboard screen with task list, filters, and summary cards
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(taskProvider.notifier).loadTasks());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        elevation: 0,
        title: const Text('Smart Task Manager',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        actions: [
          // Offline indicator
          if (!isOnline)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off, color: Colors.red, size: 16),
                  SizedBox(width: 4),
                  Text('Offline',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () =>
                ref.read(taskProvider.notifier).loadTasks(refresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCards(taskState),
          _buildSearchBar(),
          _buildFilterChips(taskState),
          Expanded(child: _buildTaskList(taskState)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTaskSheet(context),
        backgroundColor: const Color(0xFF238636),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Task',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSummaryCards(TaskState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildSummaryCard('Pending', state.pendingCount, Colors.orange),
          const SizedBox(width: 8),
          _buildSummaryCard('In Progress', state.inProgressCount, Colors.blue),
          const SizedBox(width: 8),
          _buildSummaryCard('Completed', state.completedCount, Colors.green),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(title,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        height: 44,
        child: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search tasks...',
            hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
            prefixIcon:
                const Icon(Icons.search, color: Colors.white54, size: 20),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear,
                        color: Colors.white54, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      ref.read(taskProvider.notifier).setSearchQuery('');
                    },
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF161B22),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) =>
              ref.read(taskProvider.notifier).setSearchQuery(value),
        ),
      ),
    );
  }

  Widget _buildFilterChips(TaskState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          _buildFilterChip('All', state.statusFilter == null,
              () => ref.read(taskProvider.notifier).setStatusFilter(null)),
          _buildFilterChip('Pending', state.statusFilter == 'pending',
              () => ref.read(taskProvider.notifier).setStatusFilter('pending')),
          _buildFilterChip(
              'In Progress',
              state.statusFilter == 'in_progress',
              () => ref
                  .read(taskProvider.notifier)
                  .setStatusFilter('in_progress')),
          _buildFilterChip(
              'Completed',
              state.statusFilter == 'completed',
              () =>
                  ref.read(taskProvider.notifier).setStatusFilter('completed')),
          const SizedBox(width: 16),
          _buildCategoryChip('Scheduling', state.categoryFilter == 'scheduling',
              Colors.purple),
          _buildCategoryChip(
              'Finance', state.categoryFilter == 'finance', Colors.teal),
          _buildCategoryChip(
              'Technical', state.categoryFilter == 'technical', Colors.orange),
          _buildCategoryChip(
              'Safety', state.categoryFilter == 'safety', Colors.red),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: const Color(0xFF161B22),
        selectedColor: const Color(0xFF238636),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(
            color: isSelected ? const Color(0xFF238636) : Colors.white24),
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          if (isSelected) {
            ref.read(taskProvider.notifier).setCategoryFilter(null);
          } else {
            ref
                .read(taskProvider.notifier)
                .setCategoryFilter(label.toLowerCase());
          }
        },
        backgroundColor: const Color(0xFF161B22),
        selectedColor: color.withValues(alpha: 0.3),
        labelStyle: TextStyle(
          color: isSelected ? color : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(color: isSelected ? color : Colors.white24),
      ),
    );
  }

  Widget _buildTaskList(TaskState state) {
    if (state.isLoading && state.tasks.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFF238636)));
    }

    if (state.error != null && state.tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(state.error!,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(taskProvider.notifier).loadTasks(refresh: true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF238636)),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (state.tasks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, color: Colors.white24, size: 64),
            SizedBox(height: 16),
            Text('No tasks yet',
                style: TextStyle(color: Colors.white54, fontSize: 18)),
            SizedBox(height: 8),
            Text('Tap the + button to create your first task',
                style: TextStyle(color: Colors.white38, fontSize: 14)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF238636),
      onRefresh: () => ref.read(taskProvider.notifier).loadTasks(refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: state.tasks.length,
        itemBuilder: (context, index) => _TaskCard(task: state.tasks[index]),
      ),
    );
  }

  void _showCreateTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateTaskSheet(),
    );
  }
}

/// Task card widget
class _TaskCard extends ConsumerWidget {
  final Task task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryColors = {
      'scheduling': Colors.purple,
      'finance': Colors.teal,
      'technical': Colors.orange,
      'safety': Colors.red,
      'general': Colors.grey,
    };
    final priorityColors = {
      'high': Colors.red,
      'medium': Colors.orange,
      'low': Colors.green
    };
    final statusColors = {
      'pending': Colors.orange,
      'in_progress': Colors.blue,
      'completed': Colors.green
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showTaskDetails(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildBadge(task.category.toUpperCase(),
                      categoryColors[task.category] ?? Colors.grey),
                  const SizedBox(width: 8),
                  _buildBadge(task.priority.toUpperCase(),
                      priorityColors[task.priority] ?? Colors.grey),
                  const Spacer(),
                  _buildStatusBadge(
                      task.status, statusColors[task.status] ?? Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Text(task.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(task.description!,
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (task.dueDate != null) ...[
                    Icon(Icons.calendar_today,
                        size: 14,
                        color: task.dueDate!.isBefore(DateTime.now())
                            ? Colors.red
                            : Colors.white54),
                    const SizedBox(width: 4),
                    Text(DateFormat('MMM d, y').format(task.dueDate!),
                        style: TextStyle(
                            fontSize: 12,
                            color: task.dueDate!.isBefore(DateTime.now())
                                ? Colors.red
                                : Colors.white54)),
                  ],
                  if (task.assignedTo != null &&
                      task.assignedTo!.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    const Icon(Icons.person, size: 14, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(task.assignedTo!,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    final labels = {
      'pending': 'Pending',
      'in_progress': 'In Progress',
      'completed': 'Done'
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(labels[status] ?? status,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  void _showTaskDetails(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskDetailsSheet(task: task),
    );
  }
}

/// Task details bottom sheet
class TaskDetailsSheet extends ConsumerWidget {
  final Task task;
  const TaskDetailsSheet({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (task.description != null &&
                      task.description!.isNotEmpty) ...[
                    const Text('Description',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(task.description!,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 20),
                  ],
                  if (task.suggestedActions != null &&
                      task.suggestedActions!.isNotEmpty) ...[
                    const Text('Suggested Actions',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: task.suggestedActions!
                          .map((action) => Chip(
                                label: Text(action,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                backgroundColor: const Color(0xFF238636)
                                    .withValues(alpha: 0.2),
                                side: BorderSide(
                                    color: const Color(0xFF238636)
                                        .withValues(alpha: 0.5)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  const Text('Update Status',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _buildStatusButton(context, ref, 'pending',
                              'Pending', Colors.orange)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _buildStatusButton(context, ref, 'in_progress',
                              'In Progress', Colors.blue)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _buildStatusButton(
                              context, ref, 'completed', 'Done', Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final error = await ref
                            .read(taskProvider.notifier)
                            .deleteTask(task.id);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(error ?? 'Task deleted'),
                            backgroundColor:
                                error != null ? Colors.red : Colors.green,
                          ));
                        }
                      },
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete Task',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(BuildContext context, WidgetRef ref, String status,
      String label, Color color) {
    final isActive = task.status == status;
    return ElevatedButton(
      onPressed: isActive
          ? null
          : () async {
              final error = await ref
                  .read(taskProvider.notifier)
                  .updateTask(task.id, UpdateTaskRequest(status: status));
              if (context.mounted) {
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(error), backgroundColor: Colors.red));
                } else {
                  Navigator.pop(context);
                }
              }
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? color : color.withValues(alpha: 0.2),
        foregroundColor: isActive ? Colors.white : color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

/// Create task bottom sheet with classification preview
class CreateTaskSheet extends ConsumerStatefulWidget {
  const CreateTaskSheet({super.key});

  @override
  ConsumerState<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends ConsumerState<CreateTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignedToController = TextEditingController();
  DateTime? _dueDate;
  String? _overrideCategory;
  String? _overridePriority;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assignedToController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Create New Task',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    // Title field
                    _buildTextField(
                        _titleController, 'Title *', 'Enter task title',
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Title is required' : null),
                    const SizedBox(height: 10),
                    // Description field
                    _buildTextField(_descriptionController, 'Description *',
                        'Enter task description',
                        maxLines: 2,
                        validator: (v) => v?.isEmpty ?? true
                            ? 'Description is required'
                            : null),
                    const SizedBox(height: 10),
                    // Due date and Assigned in a row
                    Row(
                      children: [
                        Expanded(child: _buildCompactDatePicker()),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                              _assignedToController, 'Assigned To', 'Assignee'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Category and Priority in a row
                    Row(
                      children: [
                        Expanded(
                          child: _buildCompactDropdown(
                              'Category',
                              _overrideCategory,
                              [
                                'scheduling',
                                'finance',
                                'technical',
                                'safety',
                                'general'
                              ],
                              (v) => setState(() => _overrideCategory = v)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCompactDropdown(
                              'Priority',
                              _overridePriority,
                              ['high', 'medium', 'low'],
                              (v) => setState(() => _overridePriority = v)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF238636),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Create Task',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, String hint,
      {int maxLines = 1, String? Function(String?)? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            filled: true,
            fillColor: const Color(0xFF0D1117),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.red)),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Due Date',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _dueDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) setState(() => _dueDate = date);
          },
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1117),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    color: Colors.white54, size: 16),
                const SizedBox(width: 8),
                Text(
                  _dueDate != null
                      ? DateFormat('MMM d').format(_dueDate!)
                      : 'Select',
                  style: TextStyle(
                      color: _dueDate != null ? Colors.white : Colors.white38,
                      fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactDropdown(String label, String? value,
      List<String> options, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: const Text('Auto',
                  style: TextStyle(color: Colors.white38, fontSize: 13)),
              isExpanded: true,
              dropdownColor: const Color(0xFF161B22),
              style: const TextStyle(color: Colors.white, fontSize: 13),
              items: [
                const DropdownMenuItem(
                    value: null,
                    child:
                        Text('Auto', style: TextStyle(color: Colors.white54))),
                ...options.map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o.toUpperCase(),
                        style: const TextStyle(fontSize: 12)))),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Due Date',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _dueDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) setState(() => _dueDate = date);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1117),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    color: Colors.white54, size: 20),
                const SizedBox(width: 12),
                Text(
                  _dueDate != null
                      ? DateFormat('MMMM d, y').format(_dueDate!)
                      : 'Select due date',
                  style: TextStyle(
                      color: _dueDate != null ? Colors.white : Colors.white38),
                ),
                const Spacer(),
                if (_dueDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear,
                        color: Colors.white38, size: 18),
                    onPressed: () => setState(() => _dueDate = null),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
              color: const Color(0xFF0D1117),
              borderRadius: BorderRadius.circular(10)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: const Text('Auto-detect',
                  style: TextStyle(color: Colors.white38)),
              isExpanded: true,
              dropdownColor: const Color(0xFF161B22),
              style: const TextStyle(color: Colors.white),
              items: [
                const DropdownMenuItem(
                    value: null,
                    child: Text('Auto-detect',
                        style: TextStyle(color: Colors.white54))),
                ...options.map((o) =>
                    DropdownMenuItem(value: o, child: Text(o.toUpperCase()))),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final request = CreateTaskRequest(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _overrideCategory,
      priority: _overridePriority,
      assignedTo: _assignedToController.text.trim().isNotEmpty
          ? _assignedToController.text.trim()
          : null,
      dueDate: _dueDate,
    );

    final result = await ref.read(taskProvider.notifier).createTask(request);

    if (!mounted) return;

    if (result.error != null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error!), backgroundColor: Colors.red));
    } else {
      Navigator.pop(context);
      // Show classification result
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Task created! Category: ${result.classification?.autoCategory ?? "general"}, '
            'Priority: ${result.classification?.autoPriority ?? "medium"}'),
        backgroundColor: const Color(0xFF238636),
        duration: const Duration(seconds: 3),
      ));
    }
  }
}
