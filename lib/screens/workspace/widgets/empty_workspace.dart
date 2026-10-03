import 'package:flutter/material.dart';

import '../create_workspace_screen.dart';

class EmptyWorkspace extends StatelessWidget {
  const EmptyWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ==========================================================
    // THEME COLORS
    // ==========================================================

    final Color titleColor =
        theme.textTheme.titleLarge?.color ??
        (isDarkMode ? Colors.white : Colors.black87);

    final Color descriptionColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    final Color illustrationBackground = isDarkMode
        ? const Color(0xff2563EB).withValues(alpha: 0.18)
        : const Color(0xff2563EB).withValues(alpha: 0.08);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            // ==================================================
            // ILLUSTRATION
            // ==================================================
            Container(
              height: 150,
              width: 150,

              decoration: BoxDecoration(
                color: illustrationBackground,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.workspaces_outlined,
                size: 80,
                color: Color(0xFF2563EB),
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // TITLE
            // ==================================================
            Text(
              'No Workspace Yet',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),

            const SizedBox(height: 14),

            // ==================================================
            // DESCRIPTION
            // ==================================================
            Text(
              'Create your first workspace to organize '
              'projects, learning goals and collaborate '
              'with your team.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: descriptionColor,
              ),
            ),

            const SizedBox(height: 35),

            // ==================================================
            // CREATE WORKSPACE BUTTON
            // ==================================================
            SizedBox(
              width: 220,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateWorkspaceScreen(),
                    ),
                  );
                },

                icon: const Icon(Icons.add),

                label: const Text(
                  'Create Workspace',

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
