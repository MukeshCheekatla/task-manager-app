/// Task model matching backend API response
class Task {
  final String id;
  final String title;
  final String? description;
  final String category;
  final String priority;
  final String status;
  final String? assignedTo;
  final DateTime? dueDate;
  final Map<String, dynamic>? extractedEntities;
  final List<String>? suggestedActions;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.assignedTo,
    this.dueDate,
    this.extractedEntities,
    this.suggestedActions,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String? ?? 'general',
      priority: json['priority'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'pending',
      assignedTo: json['assigned_to'] as String?,
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      extractedEntities: json['extracted_entities'] as Map<String, dynamic>?,
      suggestedActions: json['suggested_actions'] != null
          ? List<String>.from(json['suggested_actions'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

/// Classification result from API
class ClassificationResult {
  final String autoCategory;
  final String autoPriority;
  final Map<String, dynamic> extractedEntities;
  final List<String> suggestedActions;

  ClassificationResult({
    required this.autoCategory,
    required this.autoPriority,
    required this.extractedEntities,
    required this.suggestedActions,
  });

  factory ClassificationResult.fromJson(Map<String, dynamic> json) {
    return ClassificationResult(
      autoCategory: json['auto_category'] as String,
      autoPriority: json['auto_priority'] as String,
      extractedEntities: json['extracted_entities'] as Map<String, dynamic>,
      suggestedActions: List<String>.from(json['suggested_actions']),
    );
  }
}

/// Create task request
class CreateTaskRequest {
  final String title;
  final String? description;
  final String? category;
  final String? priority;
  final String? assignedTo;
  final DateTime? dueDate;

  CreateTaskRequest({
    required this.title,
    this.description,
    this.category,
    this.priority,
    this.assignedTo,
    this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (priority != null) 'priority': priority,
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (dueDate != null) 'due_date': dueDate!.toIso8601String(),
    };
  }
}

/// Update task request
class UpdateTaskRequest {
  final String? title;
  final String? description;
  final String? category;
  final String? priority;
  final String? status;
  final String? assignedTo;
  final DateTime? dueDate;

  UpdateTaskRequest({
    this.title,
    this.description,
    this.category,
    this.priority,
    this.status,
    this.assignedTo,
    this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (dueDate != null) 'due_date': dueDate!.toIso8601String(),
    };
  }
}
