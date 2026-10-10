import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme_controller.dart';
import '../../app/routes/app_routes.dart';
import '../../services/auth/token_storage.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String userEmail;
  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ==========================================================
  // PROFILE DATA

  // ==========================================================
  late String _name;
  late String _email;
  String _phone = '';
  String _bio = '';

  @override
  void initState() {
    super.initState();
    _name = widget.userName.trim().isNotEmpty ? widget.userName.trim() : 'User';
    _email = widget.userEmail.trim().isNotEmpty ? widget.userEmail.trim() : '';

    // Restore the saved theme preference without blocking the screen.
    unawaited(ThemeController.loadPreferencesFromBackend());
  }

  // ==========================================================
  // EDIT PROFILE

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
        final String? updatedName = result['name']?.toString();
        final String? updatedEmail = result['email']?.toString();
        final String? updatedPhone = result['phone']?.toString();
        final String? updatedBio = result['bio']?.toString();
        if (updatedName != null && updatedName.trim().isNotEmpty) {
          _name = updatedName.trim();
        }
        if (updatedEmail != null && updatedEmail.trim().isNotEmpty) {
          _email = updatedEmail.trim();
        }
        if (updatedPhone != null) {
          _phone = updatedPhone;
        }
        if (updatedBio != null) {
          _bio = updatedBio;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  // ==========================================================
  // BUILD

  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, themeMode, child) {
        final bool isDarkMode = themeMode == ThemeMode.dark;
        final ThemeData theme = Theme.of(context);
        final Color backgroundColor = theme.scaffoldBackgroundColor;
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
            backgroundColor: backgroundColor,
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
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                children: [
                  // ==================================================
                  // PROFILE AVATAR
                  // ==================================================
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
                            border: Border.all(
                              color: backgroundColor,
                              width: 3,
                            ),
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
                  // ==================================================
                  // NAME
                  // ==================================================
                  Text(
                    _name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // ==================================================
                  // EMAIL
                  // ==================================================
                  Text(
                    _email,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondaryText, fontSize: 16),
                  ),
                  // ==================================================
                  // BIO
                  // ==================================================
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
                  // ==================================================
                  // EDIT PROFILE
                  // ==================================================
                  _profileTile(
                    context: context,
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: _openEditProfile,
                  ),
                  // ==================================================
                  // LANGUAGE
                  // ==================================================
                  _profileTile(
                    context: context,
                    icon: Icons.language_outlined,
                    title: 'Language',
                    onTap: () {
                      _showLanguageSheet(context);
                    },
                  ),
                  // ==================================================
                  // DARK MODE
                  // ==================================================
                  _darkModeTile(context: context, isDarkMode: isDarkMode),
                  // ==================================================
                  // ABOUT
                  // ==================================================
                  _profileTile(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'About AImNest',
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                  const SizedBox(height: 30),
                  // ==================================================
                  // LOGOUT
                  // ==================================================
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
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
            color: const Color(0xff6C3BFF).withValues(alpha: .10),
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
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
        onTap: onTap,
      ),
    );
  }

  // ==========================================================
  // DARK MODE TILE

  // ==========================================================
  Future<void> _handleDarkModeChanged(bool value) async {
    // Apply the theme immediately for a responsive UI.
    ThemeController.setDarkMode(value);

    // Persist the selection in the backend.
    final bool saved = await ThemeController.saveDarkModePreference(value);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Theme preference saved'
              : 'Theme changed on this device, but could not be saved to your account',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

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
            color: const Color(0xff6C3BFF).withValues(alpha: .10),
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
          activeThumbColor: const Color(0xff6C3BFF),
          onChanged: _handleDarkModeChanged,
        ),
      ),
    );
  }

  // ==========================================================
  // LANGUAGE BOTTOM SHEET

  // ==========================================================
  void _showLanguageSheet(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<String> languages = [
      'English',
      'Tamil',
      'Kannada',
      'Malayalam',
      'Telugu',
      'Hindi',
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xff121326) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Choose Language',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xff1D2475),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: languages.length,
                    separatorBuilder: (_, __) {
                      return const SizedBox(height: 8);
                    },
                    itemBuilder: (context, index) {
                      final String language = languages[index];
                      return Material(
                        color: isDark
                            ? const Color(0xff1B1C32)
                            : const Color(0xffF7F7FA),
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            if (!mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$language selected'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xff6C3BFF,
                                    ).withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.language_rounded,
                                    color: Color(0xff6C3BFF),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    language,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 15,
                                  color: isDark
                                      ? Colors.grey.shade500
                                      : Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // ABOUT DIALOG

  // ==========================================================
  void _showAboutDialog(BuildContext context) {
    final ThemeData theme = Theme.of(context);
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
                  ).withValues(alpha: isDark ? .18 : .10),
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
                'AImNest is a learning platform designed to help '
                'you build skills, track your goals, manage '
                'tickets and learn with AI assistance.',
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
  // LOGOUT DIALOG

  // ==========================================================
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            // ==================================================
            // CANCEL
            // ==================================================
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            // ==================================================
            // LOGOUT
            // ==================================================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);
                final TokenStorage tokenStorage = TokenStorage();
                await tokenStorage.clearTokens();
                if (!mounted) {
                  return;
                }
                Navigator.pushNamedAndRemoveUntil(
                  this.context,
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
