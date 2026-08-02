import 'package:flutter/material.dart';

import 'member_avatar.dart';
import 'progress_card.dart';

class WorkspaceCard extends StatelessWidget {
  final String title;
  final String description;
  final double progress;
  final int members;
  final int tasks;
  final int completed;
  final Color color;

  final VoidCallback? onTap;

  const WorkspaceCard({
    super.key,
    required this.title,
    required this.description,
    required this.progress,
    required this.members,
    required this.tasks,
    required this.completed,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //------------------------------------------------
                  // Top Row
                  //------------------------------------------------
                  Row(
                    children: [
                      Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: color.withOpacity(.12),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.workspaces_rounded,
                          color: color,
                          size: 30,
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              description,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),

                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 18,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  //------------------------------------------------
                  // Progress
                  //------------------------------------------------
                  ProgressCard(progress: progress, color: color),

                  const SizedBox(height: 24),

                  //------------------------------------------------
                  // Members + Tasks
                  //------------------------------------------------
                  Row(
                    children: [
                      MemberAvatar(members: members),

                      const Spacer(),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(.08),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.task_alt_rounded,
                              size: 20,
                              color: color,
                            ),

                            const SizedBox(width: 8),

                            Text(
                              "$completed / $tasks",
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  //------------------------------------------------
                  // Status
                  //------------------------------------------------
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: progress >= .75
                              ? Colors.green.withOpacity(.12)
                              : progress >= .40
                              ? Colors.orange.withOpacity(.12)
                              : Colors.red.withOpacity(.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          progress >= .75
                              ? "Almost Done"
                              : progress >= .40
                              ? "In Progress"
                              : "Getting Started",
                          style: TextStyle(
                            color: progress >= .75
                                ? Colors.green
                                : progress >= .40
                                ? Colors.orange
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const Spacer(),

                      Icon(
                        Icons.schedule_rounded,
                        color: Colors.grey.shade500,
                        size: 18,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        "Updated Today",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  //------------------------------------------------
                  // Button
                  //------------------------------------------------
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text(
                        "Open Workspace",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
