class TicketTask {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  const TicketTask({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  TicketTask copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
  }) {
    return TicketTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class LearningTicket {
  final String id;
  final String title;
  final String category;
  final String subcategory;
  final String description;
  final String learningObjective;
  final String priority;
  final String difficulty;
  final String status;
  final int progressValue;
  final String? dueDate;
  final String? goalId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // The current backend schema has no individual ticket-task collection.
  // Keep this empty for compatibility with existing screens.
  final List<TicketTask> tasks;

  const LearningTicket({
    required this.id,
    required this.title,
    required this.category,
    this.subcategory = '',
    required this.description,
    this.learningObjective = '',
    required this.priority,
    this.difficulty = 'beginner',
    this.status = 'open',
    this.progressValue = 0,
    this.dueDate,
    this.goalId,
    this.createdAt,
    this.updatedAt,
    this.tasks = const [],
  });

  factory LearningTicket.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['progress'];
    final parsedProgress = rawProgress is num
        ? rawProgress.toInt()
        : int.tryParse(rawProgress?.toString() ?? '') ?? 0;

    final rawDueDate = json['due_date'] ?? json['dueDate'];

    return LearningTicket(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled ticket').toString(),
      category: (json['category'] ?? 'General').toString(),
      subcategory: (json['subcategory'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      learningObjective:
          (json['learning_objective'] ?? json['learningObjective'] ?? '')
              .toString(),
      priority: (json['priority'] ?? 'medium').toString(),
      difficulty: (json['difficulty'] ?? 'beginner').toString(),
      status: (json['status'] ?? 'open').toString(),
      progressValue: parsedProgress.clamp(0, 100),
      dueDate: rawDueDate?.toString(),
      goalId: json['goal_id']?.toString(),
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
      tasks: const [],
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  // Fraction from 0.0 to 1.0, useful for LinearProgressIndicator.
  double get progress => progressValue / 100.0;

  int get progressPercentage => progressValue;

  int get completedTasks => 0;

  int get totalTasks => 0;

  bool get isCompleted =>
      status.toLowerCase() == 'completed' || progressValue >= 100;

  LearningTicket copyWith({
    String? id,
    String? title,
    String? category,
    String? subcategory,
    String? description,
    String? learningObjective,
    String? priority,
    String? difficulty,
    String? status,
    int? progressValue,
    String? dueDate,
    String? goalId,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TicketTask>? tasks,
  }) {
    return LearningTicket(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      description: description ?? this.description,
      learningObjective: learningObjective ?? this.learningObjective,
      priority: priority ?? this.priority,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      progressValue: progressValue ?? this.progressValue,
      dueDate: dueDate ?? this.dueDate,
      goalId: goalId ?? this.goalId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tasks: tasks ?? this.tasks,
    );
  }
}
