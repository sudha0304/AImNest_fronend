import 'package:flutter/material.dart';

import 'ai_logo.dart';
import 'greeting_section.dart';

class EmptyChat extends StatelessWidget {
  final String userName;

  const EmptyChat({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // =================================================
              // AI LOGO
              // =================================================
              const AILogo(),

              const SizedBox(height: 12),

              // =================================================
              // GREETING
              // =================================================
              GreetingSection(userName: userName),
            ],
          ),
        ),
      ),
    );
  }
}
