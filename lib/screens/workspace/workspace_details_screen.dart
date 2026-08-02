import 'package:flutter/material.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

import 'create_workspace_screen.dart';

import 'widgets/member_avatar.dart';
import 'widgets/progress_card.dart';
import 'widgets/task_tile.dart';

class WorkspaceDetailsScreen extends StatefulWidget {
  //------------------------------------------------
  // Workspace
  //------------------------------------------------

  final WorkspaceModel workspace;

  const WorkspaceDetailsScreen({super.key, required this.workspace});

  @override
  State<WorkspaceDetailsScreen> createState() => _WorkspaceDetailsScreenState();
}

class _WorkspaceDetailsScreenState extends State<WorkspaceDetailsScreen>
    with SingleTickerProviderStateMixin {
  //------------------------------------------------
  // Workspace Service
  //------------------------------------------------

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  //------------------------------------------------
  // Tab Controller
  //------------------------------------------------

  late TabController _tabController;

  //------------------------------------------------
  // Demo Tasks
  //------------------------------------------------

  final List<Map<String, dynamic>> _tasks = [
    {"title": "Create Workspace", "completed": true},
    {"title": "Invite Members", "completed": true},
    {"title": "Add Learning Resources", "completed": false},
    {"title": "Create Milestones", "completed": false},
    {"title": "Complete First Goal", "completed": false},
  ];

  //------------------------------------------------
  // Init
  //------------------------------------------------

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);
  }

  //------------------------------------------------
  // Dispose
  //------------------------------------------------

  @override
  void dispose() {
    _tabController.dispose();

    super.dispose();
  }

  //------------------------------------------------
  // Workspace Status
  //------------------------------------------------

  String get statusText {
    if (widget.workspace.progress >= .80) {
      return "Almost Completed";
    }

    if (widget.workspace.progress >= .40) {
      return "In Progress";
    }

    return "Getting Started";
  }
  //------------------------------------------------
  // Edit Workspace
  //------------------------------------------------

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

  //------------------------------------------------
  // Delete Workspace
  //------------------------------------------------

  Future<void> _deleteWorkspace() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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

    //------------------------------------------------
    // Delete Workspace
    //------------------------------------------------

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

  //------------------------------------------------
  // Build
  //------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      //------------------------------------------------
      // App Bar
      //------------------------------------------------
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          widget.workspace.name,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _editWorkspace,
            icon: const Icon(Icons.edit_rounded, color: Color(0xff2563EB)),
          ),
          IconButton(
            onPressed: _deleteWorkspace,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
        ],
      ),

      //------------------------------------------------
      // Body
      //------------------------------------------------
      body: Column(
        children: [
          //------------------------------------------------
          // Workspace Header Card
          //------------------------------------------------
          Container(
            margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //----------------------------------------
                // Top Row
                //----------------------------------------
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
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            widget.workspace.description,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                //----------------------------------------
                // Progress
                //----------------------------------------
                ProgressCard(
                  progress: widget.workspace.progress,
                  color: const Color(0xff2563EB),
                ),

                const SizedBox(height: 20),

                //----------------------------------------
                // Members
                //----------------------------------------
                Row(
                  children: [
                    MemberAvatar(members: widget.workspace.members.length),

                    const Spacer(),

                    Chip(
                      backgroundColor: const Color(0xffDBEAFE),
                      label: Text(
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

                //----------------------------------------
                // Category
                //----------------------------------------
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
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                //----------------------------------------
                // Timeline
                //----------------------------------------
                if (widget.workspace.startDate != null &&
                    widget.workspace.endDate != null)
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
                          "${widget.workspace.startDate!.day}/${widget.workspace.startDate!.month}/${widget.workspace.startDate!.year}"
                          "  →  "
                          "${widget.workspace.endDate!.day}/${widget.workspace.endDate!.month}/${widget.workspace.endDate!.year}",
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                //----------------------------------------
                // Status
                //----------------------------------------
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

          //------------------------------------------------
          // Tabs
          //------------------------------------------------
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xff2563EB),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xff2563EB),
            tabs: const [
              Tab(text: "Tasks"),
              Tab(text: "Files"),
              Tab(text: "Activity"),
              Tab(text: "Settings"),
            ],
          ),

          const SizedBox(height: 10),

          //------------------------------------------------
          // Tab Views
          //------------------------------------------------
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                //------------------------------------------------
                // TASKS
                //------------------------------------------------
                ListView.builder(
                  padding: const EdgeInsets.all(20),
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

                //------------------------------------------------
                // FILES
                //------------------------------------------------
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffFEE2E2),
                          child: Icon(Icons.picture_as_pdf, color: Colors.red),
                        ),
                        title: const Text("Architecture.pdf"),
                        subtitle: const Text("2.4 MB"),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {},
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffDBEAFE),
                          child: Icon(Icons.description, color: Colors.blue),
                        ),
                        title: const Text("Study Notes.docx"),
                        subtitle: const Text("890 KB"),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {},
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffDCFCE7),
                          child: Icon(Icons.code, color: Colors.green),
                        ),
                        title: const Text("docker-compose.yml"),
                        subtitle: const Text("5 KB"),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {},
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffEDE9FE),
                          child: Icon(
                            Icons.folder_zip,
                            color: Colors.deepPurple,
                          ),
                        ),
                        title: const Text("Source Code.zip"),
                        subtitle: const Text("18 MB"),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () {},
                        ),
                      ),
                    ),
                  ],
                ),

                //------------------------------------------------
                // ACTIVITY TAB
                //------------------------------------------------
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffDBEAFE),
                          child: Icon(Icons.add_task, color: Color(0xff2563EB)),
                        ),
                        title: const Text("Workspace Created"),
                        subtitle: const Text("Today • 10:30 AM"),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffDCFCE7),
                          child: Icon(Icons.people, color: Colors.green),
                        ),
                        title: const Text("Members Joined"),
                        subtitle: Text(
                          "${widget.workspace.members.length} Members",
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffFEE2E2),
                          child: Icon(Icons.flag, color: Colors.red),
                        ),
                        title: const Text("Goal Updated"),
                        subtitle: Text(widget.workspace.goal),
                      ),
                    ),
                  ],
                ),

                //------------------------------------------------
                // SETTINGS TAB
                //------------------------------------------------
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.edit_rounded,
                          color: Color(0xff2563EB),
                        ),
                        title: const Text("Edit Workspace"),
                        subtitle: const Text("Update workspace information"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                        onTap: _editWorkspace,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.red,
                        ),
                        title: const Text("Delete Workspace"),
                        subtitle: const Text("This action cannot be undone"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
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
}
