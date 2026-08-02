import 'package:flutter/material.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

import 'create_workspace_screen.dart';
import 'workspace_details_screen.dart';

import 'widgets/empty_workspace.dart';
import 'widgets/workspace_card.dart';
import 'widgets/workspace_header.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  //------------------------------------------------
  // Search Controller
  //------------------------------------------------

  final TextEditingController _searchController = TextEditingController();

  //------------------------------------------------
  // Workspace Service
  //------------------------------------------------

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  //------------------------------------------------
  // Filtered Workspace List
  //------------------------------------------------

  List<WorkspaceModel> _filteredWorkspaces = [];

  //------------------------------------------------
  // Init
  //------------------------------------------------

  @override
  void initState() {
    super.initState();

    _loadWorkspaces();

    _workspaceService.addListener(_loadWorkspaces);

    _searchController.addListener(_filterWorkspaces);
  }

  //------------------------------------------------
  // Load Workspaces
  //------------------------------------------------

  void _loadWorkspaces() {
    if (!mounted) return;

    setState(() {
      _filteredWorkspaces = List.from(_workspaceService.workspaces);
    });
  }

  //------------------------------------------------
  // Search Workspace
  //------------------------------------------------

  void _filterWorkspaces() {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      _loadWorkspaces();
      return;
    }

    setState(() {
      _filteredWorkspaces = _workspaceService.workspaces
          .where(
            (workspace) =>
                workspace.name.toLowerCase().contains(query) ||
                workspace.description.toLowerCase().contains(query) ||
                workspace.category.toLowerCase().contains(query),
          )
          .toList();
    });
  }

  //------------------------------------------------
  // Create Workspace
  //------------------------------------------------

  Future<void> _createWorkspace() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateWorkspaceScreen()),
    );

    if (result == true) {
      _loadWorkspaces();
    }
  }

  //------------------------------------------------
  // Open Workspace Details
  //------------------------------------------------

  Future<void> _openWorkspace(WorkspaceModel workspace) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkspaceDetailsScreen(workspace: workspace),
      ),
    );

    if (result == true) {
      _loadWorkspaces();
    }
  }

  //------------------------------------------------
  // Dispose
  //------------------------------------------------

  @override
  void dispose() {
    _workspaceService.removeListener(_loadWorkspaces);

    _searchController.removeListener(_filterWorkspaces);

    _searchController.dispose();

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
      // Floating Action Button
      //------------------------------------------------
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createWorkspace,
        backgroundColor: const Color(0xff2563EB),
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.add),
        label: const Text(
          "Workspace",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      //------------------------------------------------
      // Body
      //------------------------------------------------
      body: SafeArea(
        child: Column(
          children: [
            //------------------------------------------------
            // Header
            //------------------------------------------------
            const WorkspaceHeader(),

            //------------------------------------------------
            // Search Bar
            //------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search Workspace",

                  prefixIcon: const Icon(Icons.search_rounded),

                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                          },
                        ),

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
            ),

            const SizedBox(height: 20),

            //------------------------------------------------
            // Workspace List
            //------------------------------------------------
            Expanded(
              child: _filteredWorkspaces.isEmpty
                  ? const EmptyWorkspace()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      physics: const BouncingScrollPhysics(),
                      itemCount: _filteredWorkspaces.length,
                      itemBuilder: (context, index) {
                        final workspace = _filteredWorkspaces[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: WorkspaceCard(
                            title: workspace.name,
                            description: workspace.description,
                            progress: workspace.progress,
                            members: workspace.members.length,
                            tasks: 0,
                            completed: 0,
                            color: const Color(0xff2563EB),
                            onTap: () => _openWorkspace(workspace),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
