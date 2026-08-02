import 'package:flutter/material.dart';

class MemberAvatar extends StatelessWidget {
  final int members;

  const MemberAvatar({super.key, required this.members});

  @override
  Widget build(BuildContext context) {
    const double avatarSize = 36;
    const double overlap = 22;

    final int visibleMembers = members > 4 ? 4 : members;

    return SizedBox(
      height: avatarSize,
      width: members > 4
          ? (visibleMembers * overlap) + avatarSize
          : (visibleMembers * overlap) + 14,
      child: Stack(
        children: [
          // Member Avatars
          for (int i = 0; i < visibleMembers; i++)
            Positioned(
              left: i * overlap,
              child: CircleAvatar(
                radius: avatarSize / 2,
                backgroundColor: Colors.white,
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

          // Extra Members
          if (members > 4)
            Positioned(
              left: visibleMembers * overlap,
              child: CircleAvatar(
                radius: avatarSize / 2,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: (avatarSize / 2) - 2,
                  backgroundColor: Colors.grey.shade700,
                  child: Text(
                    "+${members - 4}",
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
