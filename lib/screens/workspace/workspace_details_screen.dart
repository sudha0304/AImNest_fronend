import 'package:flutter/material.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

import 'create_workspace_screen.dart';

import 'widgets/member_avatar.dart';
import 'widgets/progress_card.dart';
import 'widgets/task_tile.dart';

class WorkspaceDetailsScreen extends StatefulWidget {
  final WorkspaceModel workspace;

  const WorkspaceDetailsScreen({super.key, required this.workspace});

  @override
  State<WorkspaceDetailsScreen> createState() => _WorkspaceDetailsScreenState();
}

class _WorkspaceDetailsScreenState extends State<WorkspaceDetailsScreen>
    with SingleTickerProviderStateMixin {
  // ==========================================================
  // SERVICE
  // ==========================================================

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  // ==========================================================
  // TAB CONTROLLER
  // ==========================================================

  late TabController _tabController;

  // ==========================================================
  // DEMO TASKS
  // ==========================================================

  final List<Map<String, dynamic>> _tasks = [
    {"title": "Create Workspace", "completed": true},
    {"title": "Invite Members", "completed": true},
    {"title": "Add Learning Resources", "completed": false},
    {"title": "Create Milestones", "completed": false},
    {"title": "Complete First Goal", "completed": false},
  ];

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ==========================================================
  // WORKSPACE STATUS
  // ==========================================================

  String get statusText {
    if (widget.workspace.progress >= .80) {
      return "Almost Completed";
    }

    if (widget.workspace.progress >= .40) {
      return "In Progress";
    }

    return "Getting Started";
  }

  // ==========================================================
  // EDIT WORKSPACE
  // ==========================================================

  Future<void> _editWorkspace() async {
    final bool? updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateWorkspaceScreen(workspace: widget.workspace),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      Navigator.pop(context, true);
    }
  }

  // ==========================================================
  // DELETE WORKSPACE
  // ==========================================================

  Future<void> _deleteWorkspace() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.delete_forever_rounded, color: Colors.red),
              SizedBox(width: 10),
              Text("Delete Workspace"),
            ],
          ),
          content: Text(
            "Are you sure you want to delete\n\n"
            "\"${widget.workspace.name}\"?\n\n"
            "This action cannot be undone.",
            style: TextStyle(
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    // ========================================================
    // DELETE
    // ========================================================

    _workspaceService.deleteWorkspace(widget.workspace.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text("${widget.workspace.name} deleted successfully"),
      ),
    );

    Navigator.pop(context, true);
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ========================================================
    // THEME COLORS
    // ========================================================

    final Color backgroundColor = isDarkMode
        ? const Color(0xff0F1020)
        : const Color(0xffF8FAFC);

    final Color cardColor = isDarkMode ? const Color(0xff191A2E) : Colors.white;

    final Color primaryTextColor = isDarkMode
        ? Colors.white
        : const Color(0xff111827);

    final Color secondaryTextColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    final Color dividerColor = isDarkMode
        ? Colors.white.withOpacity(.08)
        : Colors.grey.shade200;

    final Color tabUnselectedColor = isDarkMode
        ? Colors.grey.shade500
        : Colors.grey.shade500;

    final Color shadowColor = isDarkMode
        ? Colors.black.withOpacity(.25)
        : Colors.black.withOpacity(.05);

    return Scaffold(
      backgroundColor: backgroundColor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        iconTheme: IconThemeData(color: primaryTextColor),

        title: Text(
          widget.workspace.name,
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          // --------------------------------------------------
          // EDIT
          // --------------------------------------------------
          IconButton(
            onPressed: _editWorkspace,
            tooltip: "Edit Workspace",
            icon: const Icon(Icons.edit_rounded, color: Color(0xff2563EB)),
          ),

          // --------------------------------------------------
          // DELETE
          // --------------------------------------------------
          IconButton(
            onPressed: _deleteWorkspace,
            tooltip: "Delete Workspace",
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
        ],
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: Column(
        children: [
          // ==================================================
          // WORKSPACE HEADER CARD
          // ==================================================
          Container(
            margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ============================================
                // TOP ROW
                // ============================================
                Row(
                  children: [
                    Container(
                      height: 64,
                      width: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xff2563EB).withOpacity(.12),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.workspaces_rounded,
                        color: Color(0xff2563EB),
                        size: 34,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.workspace.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: primaryTextColor,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            widget.workspace.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: secondaryTextColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ============================================
                // PROGRESS
                // ============================================
                ProgressCard(
                  progress: widget.workspace.progress,
                  color: const Color(0xff2563EB),
                ),

                const SizedBox(height: 20),

                // ============================================
                // MEMBERS + PRIORITY
                // ============================================
                Row(
                  children: [
                    MemberAvatar(members: widget.workspace.members.length),

                    const Spacer(),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xff2563EB,
                        ).withOpacity(isDarkMode ? .18 : .10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.workspace.priority,
                        style: const TextStyle(
                          color: Color(0xff2563EB),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // ============================================
                // CATEGORY
                // ============================================
                Row(
                  children: [
                    const Icon(
                      Icons.category,
                      color: Color(0xff2563EB),
                      size: 18,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      widget.workspace.category,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                // ============================================
                // TIMELINE
                // ============================================
                if (widget.workspace.startDate != null &&
                    widget.workspace.endDate != null) ...[
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: Color(0xff2563EB),
                        size: 18,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          "${widget.workspace.startDate!.day}/"
                          "${widget.workspace.startDate!.month}/"
                          "${widget.workspace.startDate!.year}"
                          "  →  "
                          "${widget.workspace.endDate!.day}/"
                          "${widget.workspace.endDate!.month}/"
                          "${widget.workspace.endDate!.year}",
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                // ============================================
                // STATUS
                // ============================================
                Text(
                  statusText,
                  style: const TextStyle(
                    color: Color(0xff2563EB),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ==================================================
          // TABS
          // ==================================================
          Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border(bottom: BorderSide(color: dividerColor, width: 1)),
            ),
            child: TabBar(
              controller: _tabController,

              labelColor: const Color(0xff2563EB),

              unselectedLabelColor: tabUnselectedColor,

              indicatorColor: const Color(0xff2563EB),

              indicatorWeight: 2,

              dividerColor: Colors.transparent,

              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),

              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),

              tabs: const [
                Tab(text: "Tasks"),
                Tab(text: "Files"),
                Tab(text: "Activity"),
                Tab(text: "Settings"),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ==================================================
          // TAB CONTENT
          // ==================================================
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // ============================================
                // TASKS
                // ============================================
                ListView.builder(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaskTile(
                        title: task["title"] as String,
                        completed: task["completed"] as bool,
                      ),
                    );
                  },
                ),

                // ============================================
                // FILES
                // ============================================
                ListView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildFileCard(
                      context: context,
                      backgroundColor: cardColor,
                      title: "Architecture.pdf",
                      subtitle: "2.4 MB",
                      icon: Icons.picture_as_pdf,
                      iconBackground: const Color(0xffFEE2E2),
                      iconColor: Colors.red,
                    ),

                    const SizedBox(height: 12),

                    _buildFileCard(
                      context: context,
                      backgroundColor: cardColor,
                      title: "Study Notes.docx",
                      subtitle: "890 KB",
                      icon: Icons.description,
                      iconBackground: const Color(0xffDBEAFE),
                      iconColor: Colors.blue,
                    ),

                    const SizedBox(height: 12),

                    _buildFileCard(
                      context: context,
                      backgroundColor: cardColor,
                      title: "docker-compose.yml",
                      subtitle: "5 KB",
                      icon: Icons.code,
                      iconBackground: const Color(0xffDCFCE7),
                      iconColor: Colors.green,
                    ),

                    const SizedBox(height: 12),

                    _buildFileCard(
                      context: context,
                      backgroundColor: cardColor,
                      title: "Source Code.zip",
                      subtitle: "18 MB",
                      icon: Icons.folder_zip,
                      iconBackground: const Color(0xffEDE9FE),
                      iconColor: Colors.deepPurple,
                    ),
                  ],
                ),

                // ============================================
                // ACTIVITY
                // ============================================
                ListView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildActivityCard(
                      context: context,
                      backgroundColor: cardColor,
                      icon: Icons.add_task,
                      iconBackground: const Color(0xffDBEAFE),
                      iconColor: const Color(0xff2563EB),
                      title: "Workspace Created",
                      subtitle: "Today • 10:30 AM",
                    ),

                    const SizedBox(height: 12),

                    _buildActivityCard(
                      context: context,
                      backgroundColor: cardColor,
                      icon: Icons.people,
                      iconBackground: const Color(0xffDCFCE7),
                      iconColor: Colors.green,
                      title: "Members Joined",
                      subtitle: "${widget.workspace.members.length} Members",
                    ),

                    const SizedBox(height: 12),

                    _buildActivityCard(
                      context: context,
                      backgroundColor: cardColor,
                      icon: Icons.flag,
                      iconBackground: const Color(0xffFEE2E2),
                      iconColor: Colors.red,
                      title: "Goal Updated",
                      subtitle: widget.workspace.goal,
                    ),
                  ],
                ),

                // ============================================
                // SETTINGS
                // ============================================
                ListView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Card(
                      color: cardColor,
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 6,
                        ),
                        leading: const Icon(
                          Icons.edit_rounded,
                          color: Color(0xff2563EB),
                        ),
                        title: Text(
                          "Edit Workspace",
                          style: TextStyle(
                            color: primaryTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          "Update workspace information",
                          style: TextStyle(color: secondaryTextColor),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: secondaryTextColor,
                        ),
                        onTap: _editWorkspace,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      color: cardColor,
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 6,
                        ),
                        leading: const Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.red,
                        ),
                        title: Text(
                          "Delete Workspace",
                          style: TextStyle(
                            color: primaryTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          "This action cannot be undone",
                          style: TextStyle(color: secondaryTextColor),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: secondaryTextColor,
                        ),
                        onTap: _deleteWorkspace,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // FILE CARD
  // ==========================================================

  Widget _buildFileCard({
    required BuildContext context,
    required Color backgroundColor,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: backgroundColor,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: iconBackground,
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.download,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
          ),
          onPressed: () {},
        ),
      ),
    );
  }

  // ==========================================================
  // ACTIVITY CARD
  // ==========================================================

  Widget _buildActivityCard({
    required BuildContext context,
    required Color backgroundColor,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: backgroundColor,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: iconBackground,
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}
