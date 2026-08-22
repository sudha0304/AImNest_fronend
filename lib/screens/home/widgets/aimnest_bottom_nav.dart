import 'package:flutter/material.dart';

class AImNestBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AImNestBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // =========================================================
          // WAVE NAVIGATION BACKGROUND
          // =========================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SizedBox(
              height: 78,
              child: ClipPath(
                clipper: _WaveNavClipper(),
                child: Container(
                  decoration: BoxDecoration(
                    // =================================================
                    // WAVE COLOR
                    // =================================================
                    color: isDark
                        ? const Color(0xff20203A)
                        : const Color(0xffE7E5F5),

                    // =================================================
                    // WAVE SHADOW
                    // =================================================
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? const Color(0xff6C3BFF).withValues(alpha: 0.18)
                            : const Color(0xff6C3BFF).withValues(alpha: 0.22),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),

                  // =================================================
                  // NAVIGATION ITEMS
                  // =================================================
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 8,
                      right: 8,
                      top: 18,
                      bottom: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // =================================================
                        // HOME
                        // =================================================
                        Expanded(
                          child: _NavItem(
                            icon: Icons.home_rounded,
                            label: 'Home',
                            selected: currentIndex == 0,
                            onTap: () => onTap(0),
                          ),
                        ),

                        // =================================================
                        // GOALS
                        // =================================================
                        Expanded(
                          child: _NavItem(
                            icon: Icons.track_changes_rounded,
                            label: 'Goals',
                            selected: currentIndex == 1,
                            onTap: () => onTap(1),
                          ),
                        ),

                        // =================================================
                        // CENTER SPACE FOR AI
                        // =================================================
                        const SizedBox(width: 76),

                        // =================================================
                        // WORKSPACE
                        // =================================================
                        Expanded(
                          child: _NavItem(
                            icon: Icons.grid_view_rounded,
                            label: 'Workspace',
                            selected: currentIndex == 3,
                            onTap: () => onTap(3),
                          ),
                        ),

                        // =================================================
                        // PROFILE
                        // =================================================
                        Expanded(
                          child: _NavItem(
                            icon: Icons.person_outline_rounded,
                            label: 'Profile',
                            selected: currentIndex == 4,
                            onTap: () => onTap(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // =========================================================
          // CENTER AI BUTTON
          // =========================================================
          Positioned(
            top: -7,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // =================================================
                    // AIMNEST LOGO CIRCLE
                    // =================================================
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),

                      width: currentIndex == 2 ? 72 : 68,
                      height: currentIndex == 2 ? 72 : 68,

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        color: isDark ? const Color(0xff18182B) : Colors.white,

                        border: Border.all(
                          color: const Color(
                            0xff6C3BFF,
                          ).withValues(alpha: 0.20),
                          width: 2,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xff6C3BFF,
                            ).withValues(alpha: 0.32),
                            blurRadius: currentIndex == 2 ? 22 : 16,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      // =================================================
                      // ACTUAL AIMNEST LOGO
                      // =================================================
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Image.asset(
                          'assets/images/ai_logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    const SizedBox(height: 1),

                    // =================================================
                    // AI LABEL
                    // =================================================
                    Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: currentIndex == 2
                            ? const Color(0xff5B3FD4)
                            : isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // =================================================
                    // ACTIVE INDICATOR
                    // =================================================
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),

                      width: currentIndex == 2 ? 30 : 0,
                      height: 3,

                      decoration: BoxDecoration(
                        color: const Color(0xff6C3BFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// NAVIGATION ITEM
// ===================================================================

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    const Color activeColor = Color(0xff2563EB);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // =======================================================
            // ICON
            // =======================================================
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),

              width: selected ? 52 : 42,
              height: 30,

              decoration: BoxDecoration(
                color: selected
                    ? activeColor.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),

              alignment: Alignment.center,

              child: Icon(
                icon,
                size: 22,
                color: selected
                    ? activeColor
                    : isDark
                    ? Colors.grey.shade300
                    : Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 1),

            // =======================================================
            // LABEL
            // =======================================================
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.1,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? activeColor
                    : isDark
                    ? Colors.grey.shade300
                    : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
// WAVE CLIPPER
// ===================================================================

class _WaveNavClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();

    // ===============================================================
    // START
    // ===============================================================

    path.moveTo(0, 15);

    // ===============================================================
    // LEFT WAVE
    // ===============================================================

    path.cubicTo(
      size.width * 0.12,
      0,
      size.width * 0.23,
      0,
      size.width * 0.32,
      14,
    );

    // ===============================================================
    // WAVE TOWARD AI
    // ===============================================================

    path.cubicTo(
      size.width * 0.39,
      25,
      size.width * 0.43,
      0,
      size.width * 0.50,
      0,
    );

    // ===============================================================
    // WAVE FROM AI
    // ===============================================================

    path.cubicTo(
      size.width * 0.57,
      0,
      size.width * 0.61,
      25,
      size.width * 0.68,
      14,
    );

    // ===============================================================
    // RIGHT WAVE
    // ===============================================================

    path.cubicTo(size.width * 0.77, 0, size.width * 0.88, 0, size.width, 15);

    // ===============================================================
    // BOTTOM
    // ===============================================================

    path.lineTo(size.width, size.height);

    path.lineTo(0, size.height);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
