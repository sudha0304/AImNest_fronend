import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> courses = [
      {
        "title": "AWS DevOps",
        "subtitle": "Cloud & CI/CD",
        "progress": 0.74,
        "lessons": "18 / 24 Lessons",
        "icon": Icons.cloud_rounded,
        "color": Colors.orange,
      },
      {
        "title": "Kubernetes",
        "subtitle": "Container Orchestration",
        "progress": 0.42,
        "lessons": "8 / 20 Lessons",
        "icon": Icons.hub_rounded,
        "color": Colors.blue,
      },
      {
        "title": "Flutter",
        "subtitle": "Cross Platform Apps",
        "progress": 0.21,
        "lessons": "5 / 24 Lessons",
        "icon": Icons.phone_android_rounded,
        "color": Colors.cyan,
      },
      {
        "title": "Python",
        "subtitle": "Programming Fundamentals",
        "progress": 0.89,
        "lessons": "27 / 30 Lessons",
        "icon": Icons.code_rounded,
        "color": Colors.green,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(courses.length, (index) {
          final course = courses[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  //--------------------------------
                  // Icon
                  //--------------------------------
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: (course["color"] as Color).withOpacity(.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      course["icon"],
                      size: 34,
                      color: course["color"],
                    ),
                  ),

                  const SizedBox(width: 16),

                  //--------------------------------
                  // Details
                  //--------------------------------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course["title"],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          course["subtitle"],
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 12),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: course["progress"],
                            minHeight: 7,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              course["color"],
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              course["lessons"],
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),

                            Text(
                              "${((course["progress"] as double) * 100).toInt()}%",
                              style: TextStyle(
                                color: course["color"],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  //--------------------------------
                  // Arrow
                  //--------------------------------
                  const SizedBox(width: 12),

                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xff2563EB),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
