import 'package:flutter/material.dart';

import '../../../app/routes/app_routes.dart';

class EmptyWorkspace extends StatelessWidget {
  const EmptyWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //------------------------------------------------
            // Illustration
            //------------------------------------------------
            Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspaces_outlined,
                size: 80,
                color: Color(0xFF2563EB),
              ),
            ),

            const SizedBox(height: 30),

            //------------------------------------------------
            // Title
            //------------------------------------------------
            const Text(
              "No Workspace Yet",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            //------------------------------------------------
            // Description
            //------------------------------------------------
            Text(
              "Create your first workspace to organize projects, learning goals and collaborate with your team.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey),
            ),

            const SizedBox(height: 35),

            //------------------------------------------------
            // Button
            //------------------------------------------------
            SizedBox(
              width: 220,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.createWorkspace);
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  "Create Workspace",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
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
    );
  }
}
