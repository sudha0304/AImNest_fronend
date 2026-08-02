import 'dart:convert';
import 'package:flutter/material.dart';

class WorkspaceModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String priority;
  final double progress;
  final Color color;
  final int members;
  final int tasks;
  final int completed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isCompleted;

  const WorkspaceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.priority,
    required this.progress,
    required this.color,
    required this.members,
    required this.tasks,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
    this.startDate,
    this.endDate,
    this.isCompleted = false,
  });

  WorkspaceModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? priority,
    double? progress,
    Color? color,
    int? members,
    int? tasks,
    int? completed,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCompleted,
  }) {
    return WorkspaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      progress: progress ?? this.progress,
      color: color ?? this.color,
      members: members ?? this.members,
      tasks: tasks ?? this.tasks,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "category": category,
      "priority": priority,
      "progress": progress,
      "color": color.value,
      "members": members,
      "tasks": tasks,
      "completed": completed,
      "createdAt": createdAt.millisecondsSinceEpoch,
      "updatedAt": updatedAt.millisecondsSinceEpoch,
      "startDate": startDate?.millisecondsSinceEpoch,
      "endDate": endDate?.millisecondsSinceEpoch,
      "isCompleted": isCompleted,
    };
  }

  factory WorkspaceModel.fromMap(Map<String, dynamic> map) {
    return WorkspaceModel(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      description: map["description"] ?? "",
      category: map["category"] ?? "",
      priority: map["priority"] ?? "",
      progress: (map["progress"] ?? 0).toDouble(),
      color: Color(map["color"] ?? Colors.blue.value),
      members: map["members"] ?? 0,
      tasks: map["tasks"] ?? 0,
      completed: map["completed"] ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map["createdAt"] ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map["updatedAt"] ?? 0,
      ),
      startDate: map["startDate"] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map["startDate"]),
      endDate: map["endDate"] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map["endDate"]),
      isCompleted: map["isCompleted"] ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory WorkspaceModel.fromJson(String source) {
    return WorkspaceModel.fromMap(
      jsonDecode(source),
    );
  }
}
