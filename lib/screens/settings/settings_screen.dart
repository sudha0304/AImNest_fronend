import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FF),

      // -----------------------------------------
      // APP BAR
      // -----------------------------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        iconTheme: const IconThemeData(color: Color(0xff6C3BFF)),

        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xff1D2475),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // -----------------------------------------
      // BODY
      // -----------------------------------------
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ---------------------------------------
          // DARK MODE
          // ---------------------------------------
          _settingTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Change app appearance',
            trailing: Switch(
              value: isDarkMode,
              activeThumbColor: const Color(0xff6C3BFF),
              onChanged: (value) {
                setState(() {
                  isDarkMode = value;
                });
              },
            ),
          ),

          // ---------------------------------------
          // LANGUAGE
          // ---------------------------------------
          _settingTile(
            icon: Icons.language_outlined,
            title: 'Language',
            subtitle: 'English',
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () {
              // Language screen will be added later.
            },
          ),

          // ---------------------------------------
          // ABOUT AIMNEST
          // ---------------------------------------
          _settingTile(
            icon: Icons.info_outline,
            title: 'About AimNest',
            subtitle: 'Version 1.0.0',
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () {
              // About screen will be added later.
            },
          ),

          const SizedBox(height: 30),

          // ---------------------------------------
          // LOGOUT
          // ---------------------------------------
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () {
                // Logout logic will be added later.
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),

              icon: const Icon(Icons.logout),

              label: const Text(
                'Logout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // SETTING TILE
  // =============================================

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 0,
      color: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),

        // ---------------------------------------
        // ICON
        // ---------------------------------------
        leading: Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: const Color(0xff6C3BFF).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),

          child: Icon(icon, color: const Color(0xff6C3BFF)),
        ),

        // ---------------------------------------
        // TITLE
        // ---------------------------------------
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xff1D2475),
          ),
        ),

        // ---------------------------------------
        // SUBTITLE
        // ---------------------------------------
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),

        // ---------------------------------------
        // TRAILING
        // ---------------------------------------
        trailing: trailing,

        onTap: onTap,
      ),
    );
  }
}
