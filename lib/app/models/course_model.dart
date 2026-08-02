import 'dart:convert';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String image;
  final double progress;
  final int completedLessons;
  final int totalLessons;
  final int remainingMinutes;

  const CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.progress,
    required this.completedLessons,
    required this.totalLessons,
    required this.remainingMinutes,
  });

  CourseModel copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    double? progress,
    int? completedLessons,
    int? totalLessons,
    int? remainingMinutes,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      progress: progress ?? this.progress,
      completedLessons: completedLessons ?? this.completedLessons,
      totalLessons: totalLessons ?? this.totalLessons,
      remainingMinutes: remainingMinutes ?? this.remainingMinutes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'progress': progress,
      'completedLessons': completedLessons,
      'totalLessons': totalLessons,
      'remainingMinutes': remainingMinutes,
    };
  }

  factory CourseModel.fromMap(Map<String, dynamic> map) {
    return CourseModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      image: map['image'] ?? '',
      progress: (map['progress'] ?? 0).toDouble(),
      completedLessons: map['completedLessons'] ?? 0,
      totalLessons: map['totalLessons'] ?? 0,
      remainingMinutes: map['remainingMinutes'] ?? 0,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory CourseModel.fromJson(String source) =>
      CourseModel.fromMap(jsonDecode(source));
}
