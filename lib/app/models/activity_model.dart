import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:almnest_app/app/core/icon_data_resolver.dart';

class ActivityModel {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  const ActivityModel({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  ActivityModel copyWith({
    IconData? icon,
    Color? color,
    String? title,
    String? subtitle,
    String? time,
  }) {
    return ActivityModel(
      icon: icon ?? this.icon,
      color: color ?? this.color,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'icon': icon.codePoint,
      'color': color.toARGB32(),
      'title': title,
      'subtitle': subtitle,
      'time': time,
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      icon: materialIconFromCodePoint(map['icon'] as int),
      color: Color(map['color']),
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      time: map['time'] ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ActivityModel.fromJson(String source) =>
      ActivityModel.fromMap(jsonDecode(source));
}
