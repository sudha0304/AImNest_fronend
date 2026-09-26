import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:almnest_app/app/core/icon_data_resolver.dart';

class QuickActionModel {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const QuickActionModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  QuickActionModel copyWith({
    String? title,
    String? subtitle,
    IconData? icon,
    Color? color,
  }) {
    return QuickActionModel(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'icon': icon.codePoint,
      'color': color.toARGB32(),
    };
  }

  factory QuickActionModel.fromMap(Map<String, dynamic> map) {
    return QuickActionModel(
      title: map['title']?.toString() ?? '',
      subtitle: map['subtitle']?.toString() ?? '',
      icon: materialIconFromCodePoint(map['icon'] as int),
      color: Color(map['color'] as int),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory QuickActionModel.fromJson(String source) {
    return QuickActionModel.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
