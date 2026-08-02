import 'package:flutter/material.dart';

class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> certificates = [
      {
        "title": "AWS Cloud Practitioner",
        "issuer": "Amazon Web Services",
        "date": "Completed",
        "color": Colors.orange,
        "icon": Icons.cloud_done_rounded,
      },
      {
        "title": "Docker Essentials",
        "issuer": "Docker Inc.",
        "date": "Completed",
        "color": Colors.blue,
        "icon": Icons.inventory_2_rounded,
      },
      {
        "title": "Linux Fundamentals",
        "issuer": "Linux Foundation",
        "date": "Completed",
        "color": Colors.green,
        "icon": Icons.terminal_rounded,
      },
    ];

    return SizedBox(
      height: 185,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: certificates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final certificate = certificates[index];

          return Container(
            width: 260,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //----------------------------------------
                // Top Row
                //----------------------------------------
                Row(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: (certificate["color"] as Color).withOpacity(.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        certificate["icon"] as IconData,
                        color: certificate["color"] as Color,
                        size: 30,
                      ),
                    ),

                    const Spacer(),

                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.amber,
                      size: 30,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                //----------------------------------------
                // Title
                //----------------------------------------
                Text(
                  certificate["title"] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  certificate["issuer"] as String,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),

                const Spacer(),

                //----------------------------------------
                // Status
                //----------------------------------------
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: certificate["color"] as Color,
                      size: 18,
                    ),

                    const SizedBox(width: 6),

                    Text(
                      certificate["date"] as String,
                      style: TextStyle(
                        color: certificate["color"] as Color,
                        fontWeight: FontWeight.w600,
                      ),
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
