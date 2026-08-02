import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: Color(0xff6C3BFF),
        ),
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Color(0xff1D2475),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _settingTile(
            Icons.dark_mode_outlined,
            "Dark Mode",
            "Coming Soon",
          ),
          _settingTile(
            Icons.language_outlined,
            "Language",
            "English",
          ),
          _settingTile(
            Icons.notifications_outlined,
            "Notifications",
            "Enabled",
          ),
          _settingTile(
            Icons.security_outlined,
            "Privacy & Security",
            "",
          ),
          _settingTile(
            Icons.storage_outlined,
            "Storage",
            "",
          ),
          _settingTile(
            Icons.help_outline,
            "Help Center",
            "",
          ),
          _settingTile(
            Icons.feedback_outlined,
            "Send Feedback",
            "",
          ),
          _settingTile(
            Icons.info_outline,
            "About AimNest",
            "Version 1.0.0",
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                "Logout",
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xff6C3BFF),
        ),
        title: Text(title),
        subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () {},
      ),
    );
  }
}
