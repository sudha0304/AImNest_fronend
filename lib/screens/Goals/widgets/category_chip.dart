import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {
  final String title;
  final bool selected;

  const CategoryChip({super.key, required this.title, this.selected = false});

  IconData _getIcon() {
    switch (title.toLowerCase()) {
      case "aws":
        return Icons.cloud_rounded;

      case "docker":
        return Icons.inventory_2_rounded;

      case "linux":
        return Icons.terminal_rounded;

      case "kubernetes":
        return Icons.hub_rounded;

      case "flutter":
        return Icons.phone_android_rounded;

      case "python":
        return Icons.code_rounded;

      default:
        return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? const Color(0xff2563EB) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: selected ? const Color(0xff2563EB) : Colors.grey.shade300,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(),
            size: 18,
            color: selected ? Colors.white : const Color(0xff2563EB),
          ),

          const SizedBox(width: 8),

          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
