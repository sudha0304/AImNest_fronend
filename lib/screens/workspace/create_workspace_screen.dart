import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

class CreateWorkspaceScreen extends StatefulWidget {
  //------------------------------------------------
  // Edit Workspace (null = Create Mode)
  //------------------------------------------------

  final WorkspaceModel? workspace;

  const CreateWorkspaceScreen({super.key, this.workspace});

  @override
  State<CreateWorkspaceScreen> createState() => _CreateWorkspaceScreenState();
}

class _CreateWorkspaceScreenState extends State<CreateWorkspaceScreen> {
  //------------------------------------------------
  // Form Key
  //------------------------------------------------

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  //------------------------------------------------
  // UUID
  //------------------------------------------------

  final Uuid _uuid = const Uuid();

  //------------------------------------------------
  // Workspace Service
  //------------------------------------------------

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  //------------------------------------------------
  // Edit Mode
  //------------------------------------------------

  bool get _isEditMode => widget.workspace != null;

  //------------------------------------------------
  // Controllers
  //------------------------------------------------

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _descriptionController = TextEditingController();

  final TextEditingController _goalController = TextEditingController();

  //------------------------------------------------
  // Dates
  //------------------------------------------------

  DateTime? _startDate;
  DateTime? _endDate;

  //------------------------------------------------
  // Dropdown Values
  //------------------------------------------------

  String _category = "Learning";
  String _priority = "Medium";

  //------------------------------------------------
  // Categories
  //------------------------------------------------

  final List<String> _categories = [
    "Learning",
    "Development",
    "Cloud",
    "DevOps",
    "AI",
    "Programming",
    "Personal",
  ];

  //------------------------------------------------
  // Priorities
  //------------------------------------------------

  final List<String> _priorities = ["Low", "Medium", "High", "Critical"];

  //------------------------------------------------
  // Members
  //------------------------------------------------

  final List<String> _members = ["Sudhakar", "John"];

  //------------------------------------------------
  // Init
  //------------------------------------------------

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
  //------------------------------------------------
  // Pick Start Date
  //------------------------------------------------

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
      });
    }
  }

  //------------------------------------------------
  // Pick End Date
  //------------------------------------------------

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

  //------------------------------------------------
  // Save Workspace
  //------------------------------------------------

  void _saveWorkspace() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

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

    if (_isEditMode) {
      _workspaceService.updateWorkspace(workspace);
    } else {
      _workspaceService.addWorkspace(workspace);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditMode
              ? "Workspace Updated Successfully 🎉"
              : "Workspace Created Successfully 🎉",
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  //------------------------------------------------
  // Dispose
  //------------------------------------------------

  @override
  void dispose() {
    _nameController.dispose();

    _descriptionController.dispose();

    _goalController.dispose();

    super.dispose();
  }

  //------------------------------------------------
  // Build
  //------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      //------------------------------------------------
      // AppBar
      //------------------------------------------------
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          _isEditMode ? "Edit Workspace" : "Create Workspace",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      //------------------------------------------------
      // Body
      //------------------------------------------------
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //------------------------------------------------
                // Header Card
                //------------------------------------------------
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
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //------------------------------------------------
                // Workspace Name
                //------------------------------------------------
                const Text(
                  "Workspace Name",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter workspace name";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: "Enter workspace name",
                    prefixIcon: const Icon(Icons.workspaces_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: Color(0xff2563EB)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                //------------------------------------------------
                // Description
                //------------------------------------------------
                const Text(
                  "Description",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Describe your workspace...",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: Color(0xff2563EB)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                //------------------------------------------------
                // Goal
                //------------------------------------------------
                const Text(
                  "Goal",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _goalController,
                  decoration: InputDecoration(
                    hintText: "Example: Become AWS DevOps Engineer",
                    prefixIcon: const Icon(Icons.flag_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: Color(0xff2563EB)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                //------------------------------------------------
                // Category
                //------------------------------------------------
                const Text(
                  "Category",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      items: _categories
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          _category = value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                //------------------------------------------------
                // Priority
                //------------------------------------------------
                const Text(
                  "Priority",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _priority,
                      isExpanded: true,
                      items: _priorities
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          _priority = value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                //------------------------------------------------
                // Timeline
                //------------------------------------------------
                const Text(
                  "Timeline",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickStartDate,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month,
                                color: Color(0xff2563EB),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _startDate == null
                                      ? "Start Date"
                                      : "${_startDate!.day}/${_startDate!.month}/${_startDate!.year}",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: InkWell(
                        onTap: _pickEndDate,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.event, color: Color(0xff2563EB)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _endDate == null
                                      ? "End Date"
                                      : "${_endDate!.day}/${_endDate!.month}/${_endDate!.year}",
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                //------------------------------------------------
                // Members
                //------------------------------------------------
                const Text(
                  "Members",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _members.map((member) {
                    return Chip(
                      avatar: CircleAvatar(
                        backgroundColor: const Color(0xff2563EB),
                        child: Text(
                          member.substring(0, 1),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      label: Text(member),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),

                //------------------------------------------------
                // AI Suggestions
                //------------------------------------------------
                const Text(
                  "AI Suggestions",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xffEEF4FF),
                    borderRadius: BorderRadius.circular(20),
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
                            color: Colors.grey.shade700,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //------------------------------------------------
                // Workspace Preview
                //------------------------------------------------
                const Text(
                  "Workspace Preview",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                AnimatedBuilder(
                  animation: _nameController,
                  builder: (context, child) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.05),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xff2563EB).withOpacity(.12),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.workspaces_rounded,
                              color: Color(0xff2563EB),
                              size: 32,
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nameController.text.isEmpty
                                      ? "Workspace Name"
                                      : _nameController.text,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  _category,
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),

                                const SizedBox(height: 10),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: const LinearProgressIndicator(
                                    value: 0,
                                    minHeight: 6,
                                    backgroundColor: Color(0xffE5E7EB),
                                    valueColor: AlwaysStoppedAnimation(
                                      Color(0xff2563EB),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  "0% Completed",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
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

                //------------------------------------------------
                // Create / Update Workspace Button
                //------------------------------------------------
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
}
