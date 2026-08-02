import 'package:flutter/foundation.dart';

import '../screens/models/workspace_model.dart';

class WorkspaceService extends ChangeNotifier {
  //------------------------------------------------
  // Singleton
  //------------------------------------------------

  WorkspaceService._internal();

  static final WorkspaceService instance = WorkspaceService._internal();

  //------------------------------------------------
  // Workspace List
  //------------------------------------------------

  final List<WorkspaceModel> _workspaces = [];

  //------------------------------------------------
  // Get All Workspaces
  //------------------------------------------------

  List<WorkspaceModel> get workspaces => List.unmodifiable(_workspaces);

  //------------------------------------------------
  // Total Workspaces
  //------------------------------------------------

  int get totalWorkspaces => _workspaces.length;

  //------------------------------------------------
  // Add Workspace
  //------------------------------------------------

  void addWorkspace(WorkspaceModel workspace) {
    _workspaces.add(workspace);
    notifyListeners();
  }

  //------------------------------------------------
  // Update Workspace
  //------------------------------------------------

  void updateWorkspace(WorkspaceModel workspace) {
    final index = _workspaces.indexWhere((item) => item.id == workspace.id);

    if (index == -1) return;

    _workspaces[index] = workspace;

    notifyListeners();
  }

  //------------------------------------------------
  // Delete Workspace
  //------------------------------------------------

  void deleteWorkspace(String id) {
    _workspaces.removeWhere((item) => item.id == id);

    notifyListeners();
  }

  //------------------------------------------------
  // Get Workspace By ID
  //------------------------------------------------

  WorkspaceModel? getWorkspaceById(String id) {
    try {
      return _workspaces.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  //------------------------------------------------
  // Check Exists
  //------------------------------------------------

  bool contains(String id) {
    return _workspaces.any((item) => item.id == id);
  }

  //------------------------------------------------
  // Clear All
  //------------------------------------------------

  void clearAll() {
    _workspaces.clear();
    notifyListeners();
  }
}
