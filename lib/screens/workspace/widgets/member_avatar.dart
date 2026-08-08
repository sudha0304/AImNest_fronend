import 'package:flutter/material.dart';

class MemberAvatar extends StatelessWidget {
  final int members;

  const MemberAvatar({super.key, required this.members});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    const double avatarSize = 36;
    const double overlap = 22;

    final int visibleMembers = members > 4 ? 4 : members;

    // ==========================================================
    // OUTER AVATAR BORDER
    // ==========================================================

    final Color outerColor = isDarkMode
        ? const Color(0xff25263D)
        : Colors.white;

    // ==========================================================
    // EMPTY MEMBER CASE
    // ==========================================================

    if (members <= 0) {
      return const SizedBox(height: avatarSize, width: avatarSize);
    }

    return SizedBox(
      height: avatarSize,

      width: members > 4
          ? (visibleMembers * overlap) + avatarSize + 2
          : (visibleMembers * overlap) + 14,

      child: Stack(
        children: [
          // ======================================================
          // MEMBER AVATARS
          // ======================================================
          for (int i = 0; i < visibleMembers; i++)
            Positioned(
              left: i * overlap,

              child: CircleAvatar(
                radius: avatarSize / 2,

                // Outer ring
                backgroundColor: outerColor,

                child: CircleAvatar(
                  radius: (avatarSize / 2) - 2,

                  backgroundColor:
                      Colors.primaries[i % Colors.primaries.length],

                  child: Text(
                    String.fromCharCode(65 + i),

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),

          // ======================================================
          // EXTRA MEMBERS
          // ======================================================
          if (members > 4)
            Positioned(
              left: visibleMembers * overlap,

              child: CircleAvatar(
                radius: avatarSize / 2,

                // Outer ring
                backgroundColor: outerColor,

                child: CircleAvatar(
                  radius: (avatarSize / 2) - 2,

                  backgroundColor: isDarkMode
                      ? const Color(0xff4B4D68)
                      : Colors.grey.shade700,

                  child: Text(
                    '+${members - 4}',

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
