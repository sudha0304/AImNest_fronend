import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  final VoidCallback? onTap;

  const MenuButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 62,
        height: 62,

        decoration: BoxDecoration(
          // =====================================================
          // BUTTON BACKGROUND
          // =====================================================
          color: theme.cardColor,

          shape: BoxShape.circle,

          // =====================================================
          // SHADOW
          // =====================================================
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkMode ? 0.30 : 0.08),

              blurRadius: 25,

              spreadRadius: 1,

              offset: const Offset(0, 8),
            ),
          ],
        ),

        child: Icon(
          Icons.menu_rounded,

          color: isDarkMode ? const Color(0xffB9A7FF) : const Color(0xff2B1F8A),

          size: 34,
        ),
      ),
    );
  }
}
