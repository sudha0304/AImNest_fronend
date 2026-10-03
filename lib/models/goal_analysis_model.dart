class GoalAnalysisTopic {
  final String title;
  final String reason;
  final String priority;

  GoalAnalysisTopic({
    required this.title,
    required this.reason,
    required this.priority,
  });

  factory GoalAnalysisTopic.fromJson(Map<String, dynamic> json) {
    return GoalAnalysisTopic(
      title: json['title']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'reason': reason, 'priority': priority};
  }
}

class GoalAnalysis {
  final String goalId;
  final String summary;
  final String learnerLevel;
  final List<String> skillGaps;
  final List<GoalAnalysisTopic> topics;
  final String recommendedDifficulty;
  final List<String> learningSequence;
  final String? expectations;

  GoalAnalysis({
    required this.goalId,
    required this.summary,
    required this.learnerLevel,
    required this.skillGaps,
    required this.topics,
    required this.recommendedDifficulty,
    required this.learningSequence,
    this.expectations,
  });

  factory GoalAnalysis.fromJson(Map<String, dynamic> json) {
    return GoalAnalysis(
      goalId: json['goal_id']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      learnerLevel: json['learner_level']?.toString() ?? 'beginner',

      skillGaps: (json['skill_gaps'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),

      topics: (json['topics'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map((item) => GoalAnalysisTopic.fromJson(item))
          .toList(),

      recommendedDifficulty:
          json['recommended_difficulty']?.toString() ?? 'beginner',

      learningSequence: (json['learning_sequence'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),

      expectations: json['expectations']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'goal_id': goalId,
      'summary': summary,
      'learner_level': learnerLevel,
      'skill_gaps': skillGaps,
      'topics': topics.map((topic) => topic.toJson()).toList(),
      'recommended_difficulty': recommendedDifficulty,
      'learning_sequence': learningSequence,
      'expectations': expectations,
    };
  }
}
