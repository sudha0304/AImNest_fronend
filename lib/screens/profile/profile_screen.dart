import 'package:flutter/material.dart';

import '../../app/theme_controller.dart';
import '../../app/routes/app_routes.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ==========================================================
  // PROFILE DATA
  // ==========================================================

  String _name = 'Sudhakar';
  String _email = 'sudhakar@email.com';
  String _phone = '';
  String _bio = '';

  // ==========================================================
  // OPEN EDIT PROFILE
  // ==========================================================

  Future<void> _openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          initialName: _name,
          initialEmail: _email,
          initialPhone: _phone,
          initialBio: _bio,
        ),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    if (result is Map<String, dynamic>) {
      setState(() {
        _name = result['name'] ?? _name;
        _email = result['email'] ?? _email;
        _phone = result['phone'] ?? _phone;
        _bio = result['bio'] ?? _bio;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, themeMode, child) {
        final bool isDarkMode = themeMode == ThemeMode.dark;

        final ThemeData theme = Theme.of(context);

        final Color backgroundColor = theme.scaffoldBackgroundColor;

        final Color cardColor = theme.cardColor;

        final Color primaryText = isDarkMode
            ? Colors.white
            : const Color(0xff1D2475);

        final Color secondaryText = isDarkMode
            ? Colors.grey.shade400
            : Colors.grey.shade600;

        return Scaffold(
          backgroundColor: backgroundColor,

          // ==================================================
          // APP BAR
          // ==================================================
          appBar: AppBar(
            backgroundColor:
                theme.appBarTheme.backgroundColor ?? backgroundColor,

            elevation: 0,

            centerTitle: true,

            iconTheme: const IconThemeData(color: Color(0xff6C3BFF)),

            title: Text(
              'Profile',
              style: TextStyle(
                color: isDarkMode ? Colors.white : const Color(0xff1D2475),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ==================================================
          // BODY
          // ==================================================
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),

            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                const SizedBox(height: 20),

                // =================================================
                // PROFILE IMAGE
                // =================================================
                Stack(
                  clipBehavior: Clip.none,

                  children: [
                    Container(
                      width: 110,
                      height: 110,

                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xff27223D)
                            : const Color(0xffEEE8FF),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: Color(0xff6C3BFF),
                      ),
                    ),

                    Positioned(
                      right: -2,
                      bottom: -2,

                      child: Container(
                        width: 36,
                        height: 36,

                        decoration: BoxDecoration(
                          color: const Color(0xff6C3BFF),
                          shape: BoxShape.circle,
                          border: Border.all(color: backgroundColor, width: 3),
                        ),

                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // =================================================
                // NAME
                // =================================================
                Text(
                  _name,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),

                const SizedBox(height: 6),

                // =================================================
                // EMAIL
                // =================================================
                Text(
                  _email,
                  style: TextStyle(color: secondaryText, fontSize: 16),
                ),

                // =================================================
                // BIO
                // =================================================
                if (_bio.isNotEmpty) ...[
                  const SizedBox(height: 10),

                  Text(
                    _bio,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],

                const SizedBox(height: 35),

                // =================================================
                // EDIT PROFILE
                // =================================================
                _profileTile(
                  context: context,
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  onTap: _openEditProfile,
                ),

                // =================================================
                // LANGUAGE
                // =================================================
                _profileTile(
                  context: context,
                  icon: Icons.language_outlined,
                  title: 'Language',
                  onTap: () {
                    _showLanguageSheet(context);
                  },
                ),

                // =================================================
                // DARK MODE
                // =================================================
                _darkModeTile(context: context, isDarkMode: isDarkMode),

                // =================================================
                // ABOUT
                // =================================================
                _profileTile(
                  context: context,
                  icon: Icons.info_outline,
                  title: 'About AImNest',
                  onTap: () {
                    _showAboutDialog(context);
                  },
                ),

                const SizedBox(height: 30),

                // =================================================
                // LOGOUT
                // =================================================
                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showLogoutDialog(context);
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
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // DARK MODE TILE
  // ==========================================================

  Widget _darkModeTile({
    required BuildContext context,
    required bool isDarkMode,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),

      elevation: 1,

      color: Theme.of(context).cardColor,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),

        leading: Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: const Color(0xff6C3BFF).withOpacity(.10),

            borderRadius: BorderRadius.circular(14),
          ),

          child: const Icon(Icons.dark_mode_outlined, color: Color(0xff6C3BFF)),
        ),

        title: Text(
          'Dark Mode',

          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),

        trailing: Switch(
          value: isDarkMode,

          activeColor: const Color(0xff6C3BFF),

          onChanged: (value) {
            ThemeController.setDarkMode(value);
          },
        ),
      ),
    );
  }

  // ==========================================================
  // PROFILE TILE
  // ==========================================================

  Widget _profileTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 15),

      elevation: 1,

      color: Theme.of(context).cardColor,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),

        leading: Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: const Color(0xff6C3BFF).withOpacity(.10),

            borderRadius: BorderRadius.circular(14),
          ),

          child: Icon(icon, color: const Color(0xff6C3BFF)),
        ),

        title: Text(
          title,

          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),

        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: isDark ? Colors.grey.shade500 : Colors.grey,
        ),

        onTap: onTap,
      ),
    );
  }

  // ==========================================================
  // LANGUAGE
  // ==========================================================

  void _showLanguageSheet(BuildContext context) {
    final theme = Theme.of(context);

    final languages = [
      {'name': 'English', 'subtitle': 'English', 'icon': '🇬🇧'},
      {'name': 'Tamil', 'subtitle': 'தமிழ்', 'icon': '🇮🇳'},
      {'name': 'Kannada', 'subtitle': 'ಕನ್ನಡ', 'icon': '🇮🇳'},
      {'name': 'Malayalam', 'subtitle': 'മലയാളം', 'icon': '🇮🇳'},
      {'name': 'Telugu', 'subtitle': 'తెలుగు', 'icon': '🇮🇳'},
      {'name': 'Hindi', 'subtitle': 'हिन्दी', 'icon': '🇮🇳'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,

      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,

            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Container(
                width: 45,
                height: 5,

                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? Colors.grey.shade700
                      : Colors.grey.shade300,

                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              const SizedBox(height: 22),

              Align(
                alignment: Alignment.centerLeft,

                child: Text(
                  'Choose Language',

                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              ...languages.map((language) {
                return Card(
                  color: theme.cardColor,

                  elevation: 0,

                  margin: const EdgeInsets.only(bottom: 10),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: ListTile(
                    leading: Text(
                      language['icon']!,
                      style: const TextStyle(fontSize: 28),
                    ),

                    title: Text(
                      language['name']!,

                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    subtitle: Text(language['subtitle']!),

                    onTap: () {
                      Navigator.pop(sheetContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${language['name']} selected')),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================
  // ABOUT
  // ==========================================================

  void _showAboutDialog(BuildContext context) {
    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: theme.cardColor,

          surfaceTintColor: Colors.transparent,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Container(
                width: 90,
                height: 90,

                decoration: BoxDecoration(
                  color: const Color(
                    0xff6C3BFF,
                  ).withOpacity(isDark ? .18 : .10),

                  shape: BoxShape.circle,
                ),

                child: ClipOval(
                  child: Image.asset(
                    'assets/images/ai_logo.png',

                    fit: BoxFit.contain,

                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.auto_awesome,

                        color: Color(0xff6C3BFF),

                        size: 45,
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'AImNest',

                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xff1D2475),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Your nest for what’s next',

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Color(0xff6C3BFF),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'AImNest is a learning platform designed to help you build skills, track your goals, manage workspaces and learn with AI assistance.',

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,

                  height: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Version 1.0.0',

                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
            ],
          ),

          actions: [
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff6C3BFF),

                  foregroundColor: Colors.white,

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: const Text('Close'),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),

          content: const Text('Are you sure you want to logout?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              },

              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
