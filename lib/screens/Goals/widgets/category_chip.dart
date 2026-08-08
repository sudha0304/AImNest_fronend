import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {
  final String title;
  final bool selected;

  const CategoryChip({super.key, required this.title, this.selected = false});

  // ============================================================
  // CATEGORY ICON
  // ============================================================

  IconData _getIcon() {
    switch (title.toLowerCase()) {
      case 'aws':
        return Icons.cloud_rounded;

      case 'docker':
        return Icons.inventory_2_rounded;

      case 'linux':
        return Icons.terminal_rounded;

      case 'kubernetes':
        return Icons.hub_rounded;

      case 'flutter':
        return Icons.phone_android_rounded;

      case 'python':
        return Icons.code_rounded;

      default:
        return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ============================================================
    // COLORS
    // ============================================================

    final Color backgroundColor = selected
        ? const Color(0xff2563EB)
        : theme.cardColor;

    final Color borderColor = selected
        ? const Color(0xff2563EB)
        : isDarkMode
        ? const Color(0xff3A3B4A)
        : Colors.grey.shade300;

    final Color iconColor = selected
        ? Colors.white
        : isDarkMode
        ? const Color(0xff6C9CFF)
        : const Color(0xff2563EB);

    final Color textColor = selected
        ? Colors.white
        : theme.textTheme.bodyLarge?.color ??
              (isDarkMode ? Colors.white : Colors.black87);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),

      decoration: BoxDecoration(
        color: backgroundColor,

        borderRadius: BorderRadius.circular(30),

        border: Border.all(color: borderColor),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.20 : 0.04),

            blurRadius: 8,

            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          // ======================================================
          // ICON
          // ======================================================
          Icon(_getIcon(), size: 18, color: iconColor),

          const SizedBox(width: 8),

          // ======================================================
          // TITLE
          // ======================================================
          Text(
            title,

            style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
          ),
        ],
      ),
    );
  }
}
