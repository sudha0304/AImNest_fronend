import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../models/course_model.dart';
import '../../models/quick_action_model.dart';
import '../../models/user_model.dart';

/// ============================================================
/// CURRENT USER
/// ============================================================

const UserModel currentUser = UserModel(
  id: "USR001",
  name: "Sudhakar",
  email: "sudhakar@aimnest.com",
  profileImage: "",
  streak: 18,
  level: 5,
);

/// ============================================================
/// CURRENT COURSE
/// ============================================================

const CourseModel currentCourse = CourseModel(
  id: "COURSE001",
  title: "AWS DevOps",
  description: "Continue where you left off",
  image: "",
  progress: 0.74,
  completedLessons: 18,
  totalLessons: 24,
  remainingMinutes: 35,
);

/// ============================================================
/// MY COURSES
/// ============================================================

const List<CourseModel> courses = [
  CourseModel(
    id: "AWS001",
    title: "AWS DevOps",
    description: "Master AWS Cloud & DevOps",
    image: "",
    progress: 0.74,
    completedLessons: 18,
    totalLessons: 24,
    remainingMinutes: 35,
  ),
  CourseModel(
    id: "K8S001",
    title: "Kubernetes",
    description: "Container Orchestration",
    image: "",
    progress: 0.42,
    completedLessons: 8,
    totalLessons: 20,
    remainingMinutes: 55,
  ),
  CourseModel(
    id: "FL001",
    title: "Flutter",
    description: "Build Beautiful Mobile Apps",
    image: "",
    progress: 0.21,
    completedLessons: 5,
    totalLessons: 24,
    remainingMinutes: 80,
  ),
  CourseModel(
    id: "PY001",
    title: "Python",
    description: "Programming Fundamentals",
    image: "",
    progress: 0.89,
    completedLessons: 27,
    totalLessons: 30,
    remainingMinutes: 12,
  ),
];

/// ============================================================
/// QUICK ACTIONS
/// ============================================================

const List<QuickActionModel> quickActions = [
  QuickActionModel(
    title: "Learning",
    subtitle: "Continue Courses",
    icon: Icons.menu_book_rounded,
    color: Colors.blue,
  ),
  QuickActionModel(
    title: "Workspace",
    subtitle: "Manage Projects",
    icon: Icons.workspaces_rounded,
    color: Colors.green,
  ),
  QuickActionModel(
    title: "Goals",
    subtitle: "Track Progress",
    icon: Icons.flag_rounded,
    color: Colors.orange,
  ),
  QuickActionModel(
    title: "Analytics",
    subtitle: "View Reports",
    icon: Icons.bar_chart_rounded,
    color: Colors.deepPurple,
  ),
];

/// ============================================================
/// RECENT ACTIVITIES
/// ============================================================

final List<ActivityModel> activities = [
  ActivityModel(
    icon: Icons.check_circle_rounded,
    color: Colors.green,
    title: "Completed Linux Fundamentals",
    subtitle: "Module 8 completed successfully",
    time: "10 min ago",
  ),
  ActivityModel(
    icon: Icons.cloud_done_rounded,
    color: Colors.blue,
    title: "AWS DevOps Progress Updated",
    subtitle: "Current progress is now 74%",
    time: "1 hour ago",
  ),
  ActivityModel(
    icon: Icons.workspace_premium_rounded,
    color: Colors.deepPurple,
    title: "Workspace Created",
    subtitle: "DevOps Roadmap 2026",
    time: "Yesterday",
  ),
  ActivityModel(
    icon: Icons.smart_toy_rounded,
    color: Colors.orange,
    title: "AI Study Plan Generated",
    subtitle: "30 Day Kubernetes Roadmap",
    time: "2 days ago",
  ),
  ActivityModel(
    icon: Icons.emoji_events_rounded,
    color: Colors.amber,
    title: "Achievement Unlocked",
    subtitle: "18 Day Learning Streak",
    time: "3 days ago",
  ),
];

/// ============================================================
/// DASHBOARD STATISTICS
/// ============================================================

const int totalCourses = 12;
const int completedCourses = 4;
const int certificates = 3;
const int studyHours = 168;

/// ============================================================
/// AI SUGGESTIONS
/// ============================================================

const List<String> aiSuggestions = [
  "Create DevOps Roadmap",
  "Generate Interview Questions",
  "Review My Resume",
  "Plan Today's Learning",
  "Explain Kubernetes",
  "Teach Docker",
  "Mock Interview",
  "Linux Commands",
];

/// ============================================================
/// TODAY GOALS
/// ============================================================

const List<String> todayGoals = [
  "Complete Docker Module",
  "Practice Linux Commands",
  "Finish AWS Quiz",
  "Read Kubernetes Notes",
];

/// ============================================================
/// USER PROGRESS
/// ============================================================

const int learningStreak = 18;
const int currentLevel = 5;
const int currentXP = 1280;
const int nextLevelXP = 1500;
