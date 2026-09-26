import 'package:flutter/material.dart';

class TaskTile extends StatelessWidget {
  final String title;
  final bool completed;
  final VoidCallback? onTap;

  const TaskTile({
    super.key,
    required this.title,
    required this.completed,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // THEME
    // ==========================================================

    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    final Color cardColor = theme.cardColor;

    final Color textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? Colors.white : Colors.black87);

    final Color secondaryTextColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    // ==========================================================
    // TASK TILE
    // ==========================================================

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      decoration: BoxDecoration(
        color: cardColor,

        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? .25 : .04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),

        // ======================================================
        // COMPLETION ICON
        // ======================================================
        leading: AnimatedContainer(
          duration: const Duration(milliseconds: 250),

          height: 28,
          width: 28,

          decoration: BoxDecoration(
            shape: BoxShape.circle,

            color: completed
                ? Colors.green
                : isDark
                ? Colors.grey.shade700
                : Colors.grey.shade300,
          ),

          child: Icon(
            completed ? Icons.check : Icons.circle_outlined,

            color: completed
                ? Colors.white
                : isDark
                ? Colors.grey.shade400
                : Colors.grey.shade600,

            size: 18,
          ),
        ),

        // ======================================================
        // TASK TITLE
        // ======================================================
        title: Text(
          title,

          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,

            decoration: completed ? TextDecoration.lineThrough : null,

            color: completed ? secondaryTextColor : textColor,
          ),
        ),

        // ======================================================
        // STATUS
        // ======================================================
        subtitle: Text(
          completed ? "Completed" : "Pending",

          style: TextStyle(
            color: completed ? Colors.green : secondaryTextColor,

            fontWeight: FontWeight.w500,
          ),
        ),

        // ======================================================
        // ARROW
        // ======================================================
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 18,
          color: secondaryTextColor,
        ),

        // ======================================================
        // TAP
        // ======================================================
        onTap: onTap,
      ),
    );
  }
}
