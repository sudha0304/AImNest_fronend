import 'package:flutter/material.dart';

class WorkspaceModel {
  //------------------------------------------------
  // Basic Info
  //------------------------------------------------

  final String id;
  final String name;
  final String description;
  final String goal;

  //------------------------------------------------
  // Workspace Info
  //------------------------------------------------

  final String category;
  final String priority;

  //------------------------------------------------
  // Dates
  //------------------------------------------------

  final DateTime? startDate;
  final DateTime? endDate;

  //------------------------------------------------
  // Members
  //------------------------------------------------

  final List<String> members;

  //------------------------------------------------
  // Progress
  //------------------------------------------------

  final double progress;

  //------------------------------------------------
  // Created Time
  //------------------------------------------------

  final DateTime createdAt;

  //------------------------------------------------
  // Constructor
  //------------------------------------------------

  const WorkspaceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.category,
    required this.priority,
    this.startDate,
    this.endDate,
    this.members = const [],
    this.progress = 0.0,
    required this.createdAt,
  });

  //------------------------------------------------
  // Copy With
  //------------------------------------------------

  WorkspaceModel copyWith({
    String? id,
    String? name,
    String? description,
    String? goal,
    String? category,
    String? priority,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? members,
    double? progress,
    DateTime? createdAt,
  }) {
    return WorkspaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      goal: goal ?? this.goal,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      members: members ?? this.members,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  //------------------------------------------------
  // To Map
  //------------------------------------------------

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'goal': goal,
      'category': category,
      'priority': priority,
      'startDate': startDate?.millisecondsSinceEpoch,
      'endDate': endDate?.millisecondsSinceEpoch,
      'members': members,
      'progress': progress,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  //------------------------------------------------
  // From Map
  //------------------------------------------------

  factory WorkspaceModel.fromMap(Map<String, dynamic> map) {
    return WorkspaceModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      goal: map['goal'] ?? '',
      category: map['category'] ?? 'General',
      priority: map['priority'] ?? 'Medium',
      startDate: map['startDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startDate'])
          : null,
      endDate: map['endDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['endDate'])
          : null,
      members: List<String>.from(map['members'] ?? []),
      progress: (map['progress'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  //------------------------------------------------
  // To String
  //------------------------------------------------

  @override
  String toString() {
    return 'WorkspaceModel(name: $name, category: $category)';
  }

  //------------------------------------------------
  // Equality
  //------------------------------------------------

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkspaceModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
