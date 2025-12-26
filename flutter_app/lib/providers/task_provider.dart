import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/api_service.dart';

/// API Service provider
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// Task state class
class TaskState {
  final List<Task> tasks;
  final bool isLoading;
  final String? error;
  final String? statusFilter;
  final String? categoryFilter;
  final String? priorityFilter;
  final String searchQuery;
  final int totalTasks;
  final bool hasMore;

  const TaskState({
    this.tasks = const [],
    this.isLoading = false,
    this.error,
    this.statusFilter,
    this.categoryFilter,
    this.priorityFilter,
    this.searchQuery = '',
    this.totalTasks = 0,
    this.hasMore = false,
  });

  TaskState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? error,
    String? statusFilter,
    String? categoryFilter,
    String? priorityFilter,
    String? searchQuery,
    int? totalTasks,
    bool? hasMore,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      statusFilter: statusFilter ?? this.statusFilter,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      priorityFilter: priorityFilter ?? this.priorityFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      totalTasks: totalTasks ?? this.totalTasks,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  int get pendingCount => tasks.where((t) => t.status == 'pending').length;
  int get inProgressCount =>
      tasks.where((t) => t.status == 'in_progress').length;
  int get completedCount => tasks.where((t) => t.status == 'completed').length;
}

/// Task notifier using modern Riverpod Notifier API
class TaskNotifier extends Notifier<TaskState> {
  @override
  TaskState build() => const TaskState();

  ApiService get _apiService => ref.read(apiServiceProvider);

  /// Load tasks with current filters
  Future<void> loadTasks({bool refresh = false}) async {
    if (state.isLoading && !refresh) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _apiService.getTasks(
        status: state.statusFilter,
        category: state.categoryFilter,
        priority: state.priorityFilter,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );

      state = state.copyWith(
        tasks: result.tasks,
        totalTasks: result.total,
        hasMore: result.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Create a new task
  Future<({Task? task, ClassificationResult? classification, String? error})>
      createTask(CreateTaskRequest request) async {
    try {
      final result = await _apiService.createTask(request);
      await loadTasks(refresh: true);
      return (
        task: result.task,
        classification: result.classification,
        error: null
      );
    } catch (e) {
      return (task: null, classification: null, error: e.toString());
    }
  }

  /// Update a task
  Future<String?> updateTask(String id, UpdateTaskRequest request) async {
    try {
      await _apiService.updateTask(id, request);
      await loadTasks(refresh: true);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Delete a task
  Future<String?> deleteTask(String id) async {
    try {
      await _apiService.deleteTask(id);
      await loadTasks(refresh: true);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void setStatusFilter(String? status) {
    state = state.copyWith(statusFilter: status);
    loadTasks(refresh: true);
  }

  void setCategoryFilter(String? category) {
    state = state.copyWith(categoryFilter: category);
    loadTasks(refresh: true);
  }

  void setPriorityFilter(String? priority) {
    state = state.copyWith(priorityFilter: priority);
    loadTasks(refresh: true);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadTasks(refresh: true);
  }

  void clearFilters() {
    state = TaskState(tasks: state.tasks, totalTasks: state.totalTasks);
    loadTasks(refresh: true);
  }
}

/// Task provider using NotifierProvider
final taskProvider =
    NotifierProvider<TaskNotifier, TaskState>(() => TaskNotifier());

/// Connectivity provider (simple - always online)
final isOnlineProvider = Provider<bool>((ref) => true);
