import 'package:dio/dio.dart';
import '../models/task.dart';

/// API Service for communicating with the backend
class ApiService {
  // TODO: Update this URL when deployed to Render
  static const String baseUrl = 'http://localhost:3000';

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  /// Create a new task with auto-classification
  Future<({Task task, ClassificationResult classification})> createTask(
      CreateTaskRequest request) async {
    try {
      final response = await _dio.post('/api/tasks', data: request.toJson());
      final task = Task.fromJson(response.data['task']);
      final classification =
          ClassificationResult.fromJson(response.data['classification']);
      return (task: task, classification: classification);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all tasks with optional filters and pagination
  Future<({List<Task> tasks, int total, bool hasMore})> getTasks({
    String? status,
    String? category,
    String? priority,
    String? search,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      if (status != null) queryParams['status'] = status;
      if (category != null) queryParams['category'] = category;
      if (priority != null) queryParams['priority'] = priority;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response =
          await _dio.get('/api/tasks', queryParameters: queryParams);
      final tasks = (response.data['tasks'] as List)
          .map((json) => Task.fromJson(json))
          .toList();
      final pagination = response.data['pagination'];
      return (
        tasks: tasks,
        total: pagination['total'] as int,
        hasMore: pagination['has_more'] as bool,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get a single task by ID with history
  Future<Task> getTask(String id) async {
    try {
      final response = await _dio.get('/api/tasks/$id');
      return Task.fromJson(response.data['task']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update a task
  Future<Task> updateTask(String id, UpdateTaskRequest request) async {
    try {
      final response =
          await _dio.patch('/api/tasks/$id', data: request.toJson());
      return Task.fromJson(response.data['task']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a task
  Future<void> deleteTask(String id) async {
    try {
      await _dio.delete('/api/tasks/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('error')) {
        return data['error'] as String;
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'Cannot connect to server. Please check if the server is running.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
