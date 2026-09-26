import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

class CreateWorkspaceScreen extends StatefulWidget {
  // ==========================================================
  // EDIT WORKSPACE
  // null = Create Mode
  // ==========================================================

  final WorkspaceModel? workspace;

  const CreateWorkspaceScreen({super.key, this.workspace});

  @override
  State<CreateWorkspaceScreen> createState() => _CreateWorkspaceScreenState();
}

class _CreateWorkspaceScreenState extends State<CreateWorkspaceScreen> {
  // ==========================================================
  // FORM
  // ==========================================================

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ==========================================================
  // UUID
  // ==========================================================

  final Uuid _uuid = const Uuid();

  // ==========================================================
  // SERVICE
  // ==========================================================

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  // ==========================================================
  // EDIT MODE
  // ==========================================================

  bool get _isEditMode => widget.workspace != null;

  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _descriptionController = TextEditingController();

  final TextEditingController _goalController = TextEditingController();

  // ==========================================================
  // DATES
  // ==========================================================

  DateTime? _startDate;
  DateTime? _endDate;

  // ==========================================================
  // DROPDOWNS
  // ==========================================================

  String _category = "Learning";
  String _priority = "Medium";

  // ==========================================================
  // CATEGORIES
  // ==========================================================

  final List<String> _categories = [
    "Learning",
    "Development",
    "Cloud",
    "DevOps",
    "AI",
    "Programming",
    "Personal",
  ];

  // ==========================================================
  // PRIORITIES
  // ==========================================================

  final List<String> _priorities = ["Low", "Medium", "High", "Critical"];

  // ==========================================================
  // MEMBERS
  // ==========================================================

  final List<String> _members = ["Sudhakar", "John"];

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final workspace = widget.workspace!;

      _nameController.text = workspace.name;

      _descriptionController.text = workspace.description;

      _goalController.text = workspace.goal;

      _category = workspace.category;

      _priority = workspace.priority;

      _startDate = workspace.startDate;

      _endDate = workspace.endDate;

      _members
        ..clear()
        ..addAll(workspace.members);
    }
  }

  // ==========================================================
  // START DATE
  // ==========================================================

  Future<void> _pickStartDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        _startDate = date;

        // If selected start date is after
        // existing end date, clear end date.
        if (_endDate != null && _endDate!.isBefore(date)) {
          _endDate = null;
        }
      });
    }
  }

  // ==========================================================
  // END DATE
  // ==========================================================

  Future<void> _pickEndDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        _endDate = date;
      });
    }
  }

  // ==========================================================
  // SAVE WORKSPACE
  // ==========================================================

  void _saveWorkspace() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // --------------------------------------------------------
    // DATE VALIDATION
    // --------------------------------------------------------

    if (_startDate != null &&
        _endDate != null &&
        _endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End date cannot be before start date.")),
      );

      return;
    }

    // --------------------------------------------------------
    // CREATE MODEL
    // --------------------------------------------------------

    final workspace = WorkspaceModel(
      id: _isEditMode ? widget.workspace!.id : _uuid.v4(),

      name: _nameController.text.trim(),

      description: _descriptionController.text.trim(),

      goal: _goalController.text.trim(),

      category: _category,

      priority: _priority,

      startDate: _startDate,

      endDate: _endDate,

      members: List<String>.from(_members),

      progress: _isEditMode ? widget.workspace!.progress : 0.0,

      createdAt: _isEditMode ? widget.workspace!.createdAt : DateTime.now(),
    );

    // --------------------------------------------------------
    // SERVICE
    // --------------------------------------------------------

    if (_isEditMode) {
      _workspaceService.updateWorkspace(workspace);
    } else {
      _workspaceService.addWorkspace(workspace);
    }

    if (!mounted) return;

    // --------------------------------------------------------
    // SUCCESS MESSAGE
    // --------------------------------------------------------

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff2563EB),
        content: Text(
          _isEditMode
              ? "Workspace Updated Successfully 🎉"
              : "Workspace Created Successfully 🎉",
        ),
      ),
    );

    // --------------------------------------------------------
    // RETURN TO PREVIOUS SCREEN
    // --------------------------------------------------------

    Navigator.pop(context, true);
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();

    super.dispose();
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    // ========================================================
    // THEME COLORS
    // ========================================================

    final Color backgroundColor = theme.scaffoldBackgroundColor;

    final Color cardColor = theme.cardColor;

    final Color textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? Colors.white : Colors.black87);

    final Color secondaryTextColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    final Color hintColor = isDark
        ? Colors.grey.shade500
        : Colors.grey.shade500;

    final Color inputIconColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    final Color borderColor = isDark
        ? Colors.grey.shade700
        : Colors.grey.shade200;

    // ========================================================
    // SCREEN
    // ========================================================

    return Scaffold(
      backgroundColor: backgroundColor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        backgroundColor: backgroundColor,

        elevation: 0,

        centerTitle: true,

        iconTheme: IconThemeData(color: textColor),

        title: Text(
          _isEditMode ? "Edit Workspace" : "Create Workspace",

          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: SafeArea(
        child: Form(
          key: _formKey,

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // =================================================
                // HEADER CARD
                // =================================================
                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),

                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,

                      colors: [Color(0xff2563EB), Color(0xff4F46E5)],
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: const Color(
                          0xff2563EB,
                        ).withValues(alpha: isDark ? .25 : .15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Icon(
                        Icons.workspaces_rounded,
                        color: Colors.white,
                        size: 42,
                      ),

                      const SizedBox(height: 18),

                      Text(
                        _isEditMode ? "Edit Workspace" : "Create New Workspace",

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        _isEditMode
                            ? "Update your workspace information and save your changes."
                            : "Organize your projects, goals and learning journey in one workspace.",

                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // =================================================
                // WORKSPACE NAME
                // =================================================
                _sectionTitle("Workspace Name", textColor),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _nameController,

                  style: TextStyle(color: textColor, fontSize: 15),

                  cursorColor: const Color(0xff2563EB),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter workspace name";
                    }

                    return null;
                  },

                  decoration: _inputDecoration(
                    hint: "Enter workspace name",
                    icon: Icons.workspaces_outlined,
                    cardColor: cardColor,
                    textColor: textColor,
                    hintColor: hintColor,
                    iconColor: inputIconColor,
                    borderColor: borderColor,
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // DESCRIPTION
                // =================================================
                _sectionTitle("Description", textColor),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _descriptionController,

                  maxLines: 4,

                  style: TextStyle(color: textColor, fontSize: 15, height: 1.4),

                  cursorColor: const Color(0xff2563EB),

                  decoration: _inputDecoration(
                    hint: "Describe your workspace...",
                    icon: null,
                    cardColor: cardColor,
                    textColor: textColor,
                    hintColor: hintColor,
                    iconColor: inputIconColor,
                    borderColor: borderColor,
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // GOAL
                // =================================================
                _sectionTitle("Goal", textColor),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _goalController,

                  style: TextStyle(color: textColor),

                  cursorColor: const Color(0xff2563EB),

                  decoration: _inputDecoration(
                    hint: "Example: Become AWS DevOps Engineer",
                    icon: Icons.flag_outlined,
                    cardColor: cardColor,
                    textColor: textColor,
                    hintColor: hintColor,
                    iconColor: inputIconColor,
                    borderColor: borderColor,
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // CATEGORY
                // =================================================
                _sectionTitle("Category", textColor),

                const SizedBox(height: 10),

                _dropdownContainer(
                  cardColor: cardColor,
                  borderColor: borderColor,

                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,

                      isExpanded: true,

                      dropdownColor: cardColor,

                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: secondaryTextColor,
                      ),

                      style: TextStyle(color: textColor, fontSize: 15),

                      items: _categories
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,

                              child: Text(
                                item,
                                style: TextStyle(color: textColor),
                              ),
                            ),
                          )
                          .toList(),

                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _category = value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // PRIORITY
                // =================================================
                _sectionTitle("Priority", textColor),

                const SizedBox(height: 10),

                _dropdownContainer(
                  cardColor: cardColor,
                  borderColor: borderColor,

                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _priority,

                      isExpanded: true,

                      dropdownColor: cardColor,

                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: secondaryTextColor,
                      ),

                      style: TextStyle(color: textColor, fontSize: 15),

                      items: _priorities
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,

                              child: Text(
                                item,
                                style: TextStyle(color: textColor),
                              ),
                            ),
                          )
                          .toList(),

                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _priority = value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // =================================================
                // TIMELINE
                // =================================================
                _sectionTitle("Timeline", textColor),

                const SizedBox(height: 12),

                Row(
                  children: [
                    // =============================================
                    // START DATE
                    // =============================================
                    Expanded(
                      child: _dateCard(
                        textColor: textColor,

                        secondaryTextColor: secondaryTextColor,

                        cardColor: cardColor,

                        borderColor: borderColor,

                        icon: Icons.calendar_month,

                        label: _startDate == null
                            ? "Start Date"
                            : "${_startDate!.day}/${_startDate!.month}/${_startDate!.year}",

                        onTap: _pickStartDate,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // =============================================
                    // END DATE
                    // =============================================
                    Expanded(
                      child: _dateCard(
                        textColor: textColor,

                        secondaryTextColor: secondaryTextColor,

                        cardColor: cardColor,

                        borderColor: borderColor,

                        icon: Icons.event,

                        label: _endDate == null
                            ? "End Date"
                            : "${_endDate!.day}/${_endDate!.month}/${_endDate!.year}",

                        onTap: _pickEndDate,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // =================================================
                // MEMBERS
                // =================================================
                _sectionTitle("Members", textColor),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: _members.map((member) {
                    return Chip(
                      backgroundColor: isDark
                          ? const Color(0xff1E293B)
                          : Colors.white,

                      side: BorderSide(color: borderColor),

                      avatar: CircleAvatar(
                        backgroundColor: const Color(0xff2563EB),

                        child: Text(
                          member.substring(0, 1).toUpperCase(),

                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      label: Text(
                        member,

                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),

                // =================================================
                // AI SUGGESTIONS
                // =================================================
                _sectionTitle("AI Suggestions", textColor),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xff172554)
                        : const Color(0xffEEF4FF),

                    borderRadius: BorderRadius.circular(20),

                    border: Border.all(
                      color: isDark
                          ? const Color(0xff1E40AF)
                          : Colors.transparent,
                    ),
                  ),

                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Icon(Icons.auto_awesome, color: Color(0xff2563EB)),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          "AImNest recommends breaking your goal into weekly milestones, assigning tasks, creating checkpoints, and tracking progress.",

                          style: TextStyle(
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,

                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // =================================================
                // WORKSPACE PREVIEW
                // =================================================
                _sectionTitle("Workspace Preview", textColor),

                const SizedBox(height: 12),

                AnimatedBuilder(
                  animation: _nameController,

                  builder: (context, child) {
                    return Container(
                      width: double.infinity,

                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        color: cardColor,

                        borderRadius: BorderRadius.circular(20),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? .25 : .05),

                            blurRadius: 12,

                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),

                      child: Row(
                        children: [
                          // =======================================
                          // ICON
                          // =======================================
                          Container(
                            width: 60,
                            height: 60,

                            decoration: BoxDecoration(
                              color: const Color(
                                0xff2563EB,
                              ).withValues(alpha: isDark ? .18 : .12),

                              borderRadius: BorderRadius.circular(18),
                            ),

                            child: const Icon(
                              Icons.workspaces_rounded,
                              color: Color(0xff2563EB),
                              size: 32,
                            ),
                          ),

                          const SizedBox(width: 16),

                          // =======================================
                          // PREVIEW DETAILS
                          // =======================================
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  _nameController.text.isEmpty
                                      ? "Workspace Name"
                                      : _nameController.text,

                                  maxLines: 1,

                                  overflow: TextOverflow.ellipsis,

                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  _category,

                                  style: TextStyle(color: secondaryTextColor),
                                ),

                                const SizedBox(height: 10),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),

                                  child: LinearProgressIndicator(
                                    value: 0,

                                    minHeight: 6,

                                    backgroundColor: isDark
                                        ? Colors.grey.shade700
                                        : const Color(0xffE5E7EB),

                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Color(0xff2563EB),
                                        ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  "0% Completed",

                                  style: TextStyle(
                                    color: secondaryTextColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),

                // =================================================
                // CREATE / UPDATE BUTTON
                // =================================================
                SizedBox(
                  width: double.infinity,

                  height: 58,

                  child: ElevatedButton.icon(
                    onPressed: _saveWorkspace,

                    icon: Icon(
                      _isEditMode
                          ? Icons.save_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 24,
                    ),

                    label: Text(
                      _isEditMode ? "Update Workspace" : "Create Workspace",

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff2563EB),

                      foregroundColor: Colors.white,

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SECTION TITLE
  // ==========================================================

  Widget _sectionTitle(String title, Color color) {
    return Text(
      title,

      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
    );
  }

  // ==========================================================
  // INPUT DECORATION
  // ==========================================================

  InputDecoration _inputDecoration({
    required String hint,
    required Color cardColor,
    required Color textColor,
    required Color hintColor,
    required Color iconColor,
    required Color borderColor,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: TextStyle(color: hintColor, fontSize: 14),

      prefixIcon: icon == null ? null : Icon(icon, color: iconColor),

      filled: true,

      fillColor: cardColor,

      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: BorderSide(color: borderColor, width: 0.7),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: const BorderSide(color: Color(0xff2563EB), width: 1.5),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: const BorderSide(color: Colors.red),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),

        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  // ==========================================================
  // DROPDOWN CONTAINER
  // ==========================================================

  Widget _dropdownContainer({
    required Color cardColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(horizontal: 18),

      decoration: BoxDecoration(
        color: cardColor,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: borderColor, width: 0.7),
      ),

      child: child,
    );
  }

  // ==========================================================
  // DATE CARD
  // ==========================================================

  Widget _dateCard({
    required Color textColor,
    required Color secondaryTextColor,
    required Color cardColor,
    required Color borderColor,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(18),

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

        decoration: BoxDecoration(
          color: cardColor,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: borderColor, width: 0.7),
        ),

        child: Row(
          children: [
            Icon(icon, color: const Color(0xff2563EB)),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                label,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                style: TextStyle(
                  color: label == "Start Date" || label == "End Date"
                      ? secondaryTextColor
                      : textColor,

                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
