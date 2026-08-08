import 'package:flutter/material.dart';

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          // =====================================================
          // TITLE
          // =====================================================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Workspaces',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.headlineSmall?.color,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Manage your projects efficiently',
                  style: TextStyle(
                    color: isDarkMode
                        ? Colors.grey.shade400
                        : Colors.grey.shade600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          // =====================================================
          // FILTER BUTTON
          // =====================================================
          Container(
            height: 50,
            width: 50,

            decoration: BoxDecoration(
              // Light: white
              // Dark: theme card color
              color: theme.cardColor,

              borderRadius: BorderRadius.circular(16),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDarkMode ? 0.25 : 0.05,
                  ),

                  blurRadius: 15,

                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Filter Coming Soon')),
                );
              },

              icon: Icon(
                Icons.tune_rounded,

                color: isDarkMode
                    ? const Color(0xffB9A7FF)
                    : const Color(0xff2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
