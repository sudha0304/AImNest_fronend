class TicketTask {
  final String id;
  final String title;
  final String description;
  bool isCompleted;

  TicketTask({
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
  final String? dueDate;
  final List<TicketTask> tasks;

  LearningTicket({
    required this.id,
    required this.title,
    required this.category,
    required this.subcategory,
    required this.description,
    required this.learningObjective,
    required this.priority,
    this.dueDate,
    required this.tasks,
  });

  int get completedTasks {
    return tasks.where((task) => task.isCompleted).length;
  }

  int get totalTasks {
    return tasks.length;
  }

  double get progress {
    if (tasks.isEmpty) {
      return 0.0;
    }

    return completedTasks / totalTasks;
  }

  int get progressPercentage {
    return (progress * 100).round();
  }

  bool get isCompleted {
    return tasks.isNotEmpty && completedTasks == totalTasks;
  }

  LearningTicket copyWith({
    String? id,
    String? title,
    String? category,
    String? subcategory,
    String? description,
    String? learningObjective,
    String? priority,
    String? dueDate,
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
      dueDate: dueDate ?? this.dueDate,
      tasks: tasks ?? this.tasks,
    );
  }
}
