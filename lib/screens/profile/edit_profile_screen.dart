import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    this.initialName = 'Sudhakar',
    this.initialEmail = 'sudhakar@email.com',
    this.initialPhone = '',
    this.initialBio = '',
  });

  final String initialName;
  final String initialEmail;
  final String initialPhone;
  final String initialBio;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.initialName);

    _emailController = TextEditingController(text: widget.initialEmail);

    _phoneController = TextEditingController(text: widget.initialPhone);

    _bioController = TextEditingController(text: widget.initialBio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();

    super.dispose();
  }

  // ==========================================================
  // SAVE PROFILE
  // ==========================================================

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Small delay for save animation.
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final updatedProfile = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'bio': _bioController.text.trim(),
    };

    Navigator.pop(context, updatedProfile);
  }

  // ==========================================================
  // CANCEL
  // ==========================================================

  void _cancel() {
    FocusScope.of(context).unfocus();

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,

        leading: IconButton(
          onPressed: _cancel,
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : const Color(0xff1D2475),
          ),
        ),

        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xff1D2475),
          ),
        ),

        centerTitle: true,
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: SafeArea(
        child: Form(
          key: _formKey,

          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),

            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // ==================================================
                // PROFILE IMAGE
                // ==================================================
                Center(
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,

                        children: [
                          Container(
                            width: 110,
                            height: 110,

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,

                              color: isDark
                                  ? const Color(0xff27223D)
                                  : const Color(0xffEEE8FF),

                              border: Border.all(
                                color: const Color(0xff6C3BFF).withValues(alpha: .25),
                                width: 2,
                              ),
                            ),

                            child: const Icon(
                              Icons.person,
                              size: 58,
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
                                  color: theme.scaffoldBackgroundColor,
                                  width: 3,
                                ),
                              ),

                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Change Photo',
                        style: TextStyle(
                          color: const Color(0xff6C3BFF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // ==================================================
                // PERSONAL INFORMATION
                // ==================================================
                Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xff1D2475),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Update your personal details',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 24),

                // ==================================================
                // FULL NAME
                // ==================================================
                _buildLabel('Full Name', isDark),

                const SizedBox(height: 8),

                _buildTextField(
                  controller: _nameController,
                  hintText: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                  isDark: isDark,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }

                    if (value.trim().length < 2) {
                      return 'Name must contain at least 2 characters';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ==================================================
                // EMAIL
                // ==================================================
                _buildLabel('Email Address', isDark),

                const SizedBox(height: 8),

                _buildTextField(
                  controller: _emailController,
                  hintText: 'Enter your email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  isDark: isDark,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }

                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Please enter a valid email';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // ==================================================
                // PHONE
                // ==================================================
                _buildLabel('Phone Number', isDark),

                const SizedBox(height: 8),

                _buildTextField(
                  controller: _phoneController,
                  hintText: 'Enter your phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  isDark: isDark,
                ),

                const SizedBox(height: 20),

                // ==================================================
                // BIO
                // ==================================================
                _buildLabel('Bio', isDark),

                const SizedBox(height: 8),

                _buildTextField(
                  controller: _bioController,
                  hintText: 'Tell us something about yourself...',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                  maxLength: 150,
                  isDark: isDark,
                ),

                const SizedBox(height: 30),

                // ==================================================
                // SAVE BUTTON
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff6C3BFF),

                      foregroundColor: Colors.white,

                      disabledBackgroundColor: const Color(
                        0xff6C3BFF,
                      ).withValues(alpha: .6),

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_rounded),
                              SizedBox(width: 10),
                              Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 14),

                // ==================================================
                // CANCEL BUTTON
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: OutlinedButton(
                    onPressed: _isSaving ? null : _cancel,

                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark
                          ? Colors.white
                          : const Color(0xff1D2475),

                      side: BorderSide(
                        color: isDark
                            ? Colors.grey.shade700
                            : Colors.grey.shade300,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // LABEL
  // ==========================================================

  Widget _buildLabel(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : const Color(0xff374151),
      ),
    );
  }

  // ==========================================================
  // TEXT FIELD
  // ==========================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,

      keyboardType: keyboardType,

      maxLines: maxLines,

      maxLength: maxLength,

      validator: validator,

      style: TextStyle(
        color: isDark ? Colors.white : const Color(0xff111827),
        fontSize: 15,
      ),

      cursorColor: const Color(0xff6C3BFF),

      decoration: InputDecoration(
        hintText: hintText,

        hintStyle: TextStyle(
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
        ),

        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 4, right: 4),
          child: Icon(icon, color: const Color(0xff6C3BFF)),
        ),

        filled: true,

        fillColor: isDark ? const Color(0xff191A2E) : Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xff6C3BFF), width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}
