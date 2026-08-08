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
  // ============================================================
  // SEARCH CONTROLLER
  // ============================================================

  final TextEditingController _searchController = TextEditingController();

  // ============================================================
  // WORKSPACE SERVICE
  // ============================================================

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  // ============================================================
  // FILTERED WORKSPACE LIST
  // ============================================================

  List<WorkspaceModel> _filteredWorkspaces = [];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _loadWorkspaces();

    _workspaceService.addListener(_loadWorkspaces);

    _searchController.addListener(_filterWorkspaces);
  }

  // ============================================================
  // LOAD WORKSPACES
  // ============================================================

  void _loadWorkspaces() {
    if (!mounted) return;

    setState(() {
      _filteredWorkspaces = List<WorkspaceModel>.from(
        _workspaceService.workspaces,
      );
    });
  }

  // ============================================================
  // SEARCH WORKSPACE
  // ============================================================

  void _filterWorkspaces() {
    final String query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      _loadWorkspaces();
      return;
    }

    setState(() {
      _filteredWorkspaces = _workspaceService.workspaces.where((workspace) {
        return workspace.name.toLowerCase().contains(query) ||
            workspace.description.toLowerCase().contains(query) ||
            workspace.category.toLowerCase().contains(query);
      }).toList();
    });
  }

  // ============================================================
  // CREATE WORKSPACE
  // ============================================================

  Future<void> _createWorkspace() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateWorkspaceScreen()),
    );

    if (result == true) {
      _loadWorkspaces();
    }
  }

  // ============================================================
  // OPEN WORKSPACE DETAILS
  // ============================================================

  Future<void> _openWorkspace(WorkspaceModel workspace) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkspaceDetailsScreen(workspace: workspace),
      ),
    );

    if (result == true) {
      _loadWorkspaces();
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _workspaceService.removeListener(_loadWorkspaces);

    _searchController.removeListener(_filterWorkspaces);

    _searchController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ==========================================================
    // THEME COLORS
    // ==========================================================

    final Color backgroundColor = theme.scaffoldBackgroundColor;

    final Color searchBackground = theme.cardColor;

    final Color searchTextColor = isDarkMode ? Colors.white : Colors.black87;

    final Color hintColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade500;

    final Color iconColor = isDarkMode
        ? const Color(0xffB9A7FF)
        : const Color(0xff4B5563);

    final Color borderColor = isDarkMode
        ? const Color(0xff303149)
        : Colors.transparent;

    return Scaffold(
      // ========================================================
      // BACKGROUND
      // ========================================================
      backgroundColor: backgroundColor,

      // ========================================================
      // FLOATING ACTION BUTTON
      // ========================================================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createWorkspace,

        backgroundColor: const Color(0xff2563EB),

        foregroundColor: Colors.white,

        elevation: 2,

        icon: const Icon(Icons.add),

        label: const Text(
          'Workspace',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: SafeArea(
        child: Column(
          children: [
            // ==================================================
            // HEADER
            // ==================================================
            const WorkspaceHeader(),

            // ==================================================
            // SEARCH BAR
            // ==================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),

              child: TextField(
                controller: _searchController,

                style: TextStyle(color: searchTextColor),

                decoration: InputDecoration(
                  hintText: 'Search Workspace',

                  hintStyle: TextStyle(color: hintColor),

                  prefixIcon: Icon(Icons.search_rounded, color: iconColor),

                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.close, color: iconColor),
                          onPressed: () {
                            _searchController.clear();
                          },
                        ),

                  // =================================================
                  // SEARCH BACKGROUND
                  // =================================================
                  filled: true,

                  fillColor: searchBackground,

                  // =================================================
                  // NORMAL BORDER
                  // =================================================
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),

                    borderSide: BorderSide(color: borderColor),
                  ),

                  // =================================================
                  // ENABLED BORDER
                  // =================================================
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),

                    borderSide: BorderSide(color: borderColor),
                  ),

                  // =================================================
                  // FOCUSED BORDER
                  // =================================================
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),

                    borderSide: const BorderSide(
                      color: Color(0xff2563EB),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // WORKSPACE LIST
            // ==================================================
            Expanded(
              child: _filteredWorkspaces.isEmpty
                  ? const EmptyWorkspace()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),

                      physics: const BouncingScrollPhysics(),

                      itemCount: _filteredWorkspaces.length,

                      itemBuilder: (context, index) {
                        final WorkspaceModel workspace =
                            _filteredWorkspaces[index];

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
