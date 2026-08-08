import 'package:flutter/material.dart';

class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),

      child: Row(
        children: [
          // =====================================================
          // MENU BUTTON
          // =====================================================
          Container(
            height: 48,
            width: 48,

            decoration: BoxDecoration(
              color: theme.cardColor,

              borderRadius: BorderRadius.circular(14),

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
              onPressed: () {},

              icon: Icon(
                Icons.menu_rounded,
                size: 26,

                color: isDarkMode ? Colors.white : const Color(0xff4B5563),
              ),
            ),
          ),

          const Spacer(),

          // =====================================================
          // AIMNEST LOGO
          // =====================================================
          Column(
            children: [
              Image.asset(
                'assets/images/ai_logo.png',

                width: 55,
                height: 55,

                fit: BoxFit.contain,
              ),

              const SizedBox(height: 6),

              Text(
                'AImNest',

                style: TextStyle(
                  fontSize: 18,

                  fontWeight: FontWeight.bold,

                  letterSpacing: 0.5,

                  color: isDarkMode
                      ? const Color(0xffB9A7FF)
                      : const Color(0xff163D7A),
                ),
              ),
            ],
          ),

          const Spacer(),

          // =====================================================
          // NOTIFICATION BUTTON
          // =====================================================
          Stack(
            children: [
              Container(
                height: 48,
                width: 48,

                decoration: BoxDecoration(
                  color: theme.cardColor,

                  borderRadius: BorderRadius.circular(14),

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
                  onPressed: () {},

                  icon: Icon(
                    Icons.notifications_none_rounded,

                    size: 26,

                    color: isDarkMode ? Colors.white : const Color(0xff4B5563),
                  ),
                ),
              ),

              // =================================================
              // NOTIFICATION DOT
              // =================================================
              Positioned(
                right: 12,
                top: 12,

                child: Container(
                  height: 10,
                  width: 10,

                  decoration: BoxDecoration(
                    color: Colors.red,

                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
