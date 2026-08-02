import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  final VoidCallback? onTap;

  const MenuButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 25,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.menu_rounded,
          color: Color(0xff2B1F8A),
          size: 34,
        ),
      ),
    );
  }
}
