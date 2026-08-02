import 'package:flutter/material.dart';

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final recommendations = [
      {
        "title": "Terraform",
        "subtitle": "Infrastructure as Code",
        "icon": Icons.account_tree_rounded,
        "color": Colors.deepPurple,
      },
      {
        "title": "Jenkins",
        "subtitle": "CI / CD Pipeline",
        "icon": Icons.settings_suggest_rounded,
        "color": Colors.orange,
      },
      {
        "title": "GitHub Actions",
        "subtitle": "Automation",
        "icon": Icons.code_rounded,
        "color": Colors.black87,
      },
      {
        "title": "Ansible",
        "subtitle": "Configuration Mgmt",
        "icon": Icons.dns_rounded,
        "color": Colors.red,
      },
      {
        "title": "Azure DevOps",
        "subtitle": "Cloud Platform",
        "icon": Icons.cloud_circle_rounded,
        "color": Colors.blue,
      },
      {
        "title": "Prometheus",
        "subtitle": "Monitoring",
        "icon": Icons.monitor_heart_rounded,
        "color": Colors.green,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recommendations.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,

          // Increased height to avoid overflow
          childAspectRatio: 0.82,
        ),
        itemBuilder: (context, index) {
          final item = recommendations[index];

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.05),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //---------------------------------
                // Icon
                //---------------------------------
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: (item["color"] as Color).withOpacity(.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    item["icon"] as IconData,
                    color: item["color"] as Color,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 16),

                //---------------------------------
                // Title
                //---------------------------------
                Text(
                  item["title"] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                //---------------------------------
                // Subtitle
                //---------------------------------
                Text(
                  item["subtitle"] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 18),

                //---------------------------------
                // Bottom Button
                //---------------------------------
                Row(
                  children: const [
                    Expanded(
                      child: Text(
                        "Start Learning",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xff2563EB),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Color(0xff2563EB),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
