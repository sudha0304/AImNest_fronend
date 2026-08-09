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
  // FILTER
  // ============================================================

  String _selectedFilter = 'Recent to Old';

  DateTime? _selectedDate;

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

    _applyAllFilters();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _filterWorkspaces() {
    _applyAllFilters();
  }

  // ============================================================
  // APPLY SEARCH + SORT + DATE FILTER
  // ============================================================

  void _applyAllFilters() {
    if (!mounted) return;

    final String query = _searchController.text.trim().toLowerCase();

    List<WorkspaceModel> result = List<WorkspaceModel>.from(
      _workspaceService.workspaces,
    );

    // ==========================================================
    // SEARCH
    // ==========================================================

    if (query.isNotEmpty) {
      result = result.where((workspace) {
        return workspace.name.toLowerCase().contains(query) ||
            workspace.description.toLowerCase().contains(query) ||
            workspace.category.toLowerCase().contains(query);
      }).toList();
    }

    // ==========================================================
    // DATE WISE
    // ==========================================================

    if (_selectedFilter == 'Date Wise' && _selectedDate != null) {
      result = result.where((workspace) {
        final DateTime createdAt = workspace.createdAt;

        return createdAt.year == _selectedDate!.year &&
            createdAt.month == _selectedDate!.month &&
            createdAt.day == _selectedDate!.day;
      }).toList();
    }

    // ==========================================================
    // RECENT TO OLD
    // ==========================================================

    if (_selectedFilter == 'Recent to Old') {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    // ==========================================================
    // OLD TO RECENT
    // ==========================================================

    if (_selectedFilter == 'Old to Recent') {
      result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    // ==========================================================
    // DATE WISE
    // ==========================================================

    if (_selectedFilter == 'Date Wise') {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    setState(() {
      _filteredWorkspaces = result;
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
  // SHOW FILTER
  // ============================================================

  void _showFilterSheet() {
    String tempFilter = _selectedFilter;

    DateTime? tempDate = _selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final ThemeData theme = Theme.of(context);

            final bool isDarkMode = theme.brightness == Brightness.dark;

            final Color backgroundColor = isDarkMode
                ? const Color(0xff15182A)
                : Colors.white;

            final Color textColor = isDarkMode
                ? Colors.white
                : const Color(0xff111827);

            final Color secondaryColor = isDarkMode
                ? Colors.grey.shade400
                : Colors.grey.shade600;

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==================================================
                    // HANDLE
                    // ==================================================
                    Center(
                      child: Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? Colors.grey.shade700
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ==================================================
                    // TITLE
                    // ==================================================
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filter Workspaces',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                          },
                          icon: Icon(Icons.close_rounded, color: textColor),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Sort By',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ==================================================
                    // RECENT TO OLD
                    // ==================================================
                    _buildFilterOption(
                      title: 'Recent to Old',
                      subtitle: 'Newest workspaces first',
                      icon: Icons.arrow_downward_rounded,
                      selected: tempFilter == 'Recent to Old',
                      textColor: textColor,
                      secondaryColor: secondaryColor,
                      isDarkMode: isDarkMode,
                      onTap: () {
                        setSheetState(() {
                          tempFilter = 'Recent to Old';
                          tempDate = null;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    // ==================================================
                    // OLD TO RECENT
                    // ==================================================
                    _buildFilterOption(
                      title: 'Old to Recent',
                      subtitle: 'Oldest workspaces first',
                      icon: Icons.arrow_upward_rounded,
                      selected: tempFilter == 'Old to Recent',
                      textColor: textColor,
                      secondaryColor: secondaryColor,
                      isDarkMode: isDarkMode,
                      onTap: () {
                        setSheetState(() {
                          tempFilter = 'Old to Recent';
                          tempDate = null;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    // ==================================================
                    // DATE WISE
                    // ==================================================
                    _buildFilterOption(
                      title: 'Date Wise',
                      subtitle: tempDate == null
                          ? 'Select a date'
                          : _formatDate(tempDate!),
                      icon: Icons.calendar_month_rounded,
                      selected: tempFilter == 'Date Wise',
                      textColor: textColor,
                      secondaryColor: secondaryColor,
                      isDarkMode: isDarkMode,
                      onTap: () async {
                        setSheetState(() {
                          tempFilter = 'Date Wise';
                        });

                        final DateTime now = DateTime.now();

                        final DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: tempDate ?? now,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );

                        if (pickedDate != null) {
                          setSheetState(() {
                            tempDate = pickedDate;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 24),

                    // ==================================================
                    // APPLY
                    // ==================================================
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (tempFilter == 'Date Wise' && tempDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a date.'),
                              ),
                            );

                            return;
                          }

                          setState(() {
                            _selectedFilter = tempFilter;

                            _selectedDate = tempDate;
                          });

                          _applyAllFilters();

                          Navigator.pop(sheetContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff2563EB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Apply Filter',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ==================================================
                    // CLEAR
                    // ==================================================
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedFilter = 'Recent to Old';

                            _selectedDate = null;
                          });

                          _applyAllFilters();

                          Navigator.pop(sheetContext);
                        },
                        child: const Text(
                          'Clear Filter',
                          style: TextStyle(
                            color: Color(0xff2563EB),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // FILTER OPTION WIDGET
  // ============================================================

  Widget _buildFilterOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required Color textColor,
    required Color secondaryColor,
    required bool isDarkMode,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xff2563EB).withValues(alpha: 0.08)
              : isDarkMode
              ? const Color(0xff1D2135)
              : const Color(0xffF7F8FC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xff2563EB) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xff2563EB)
                    : isDarkMode
                    ? const Color(0xff292E46)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? Colors.white
                    : isDarkMode
                    ? Colors.grey.shade300
                    : Colors.grey.shade700,
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    style: TextStyle(color: secondaryColor, fontSize: 10),
                  ),
                ],
              ),
            ),

            // ==================================================
            // RADIO
            // ==================================================
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? const Color(0xff2563EB)
                      : isDarkMode
                      ? Colors.grey.shade600
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xff2563EB),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(DateTime date) {
    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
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
            WorkspaceHeader(onFilterTap: _showFilterSheet),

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

                  filled: true,

                  fillColor: searchBackground,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: borderColor),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: borderColor),
                  ),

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
