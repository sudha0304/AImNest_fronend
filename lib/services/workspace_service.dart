import 'package:flutter/foundation.dart';

import '../screens/models/workspace_model.dart';

class WorkspaceService extends ChangeNotifier {
  // ==========================================================
  // SINGLETON
  // ==========================================================

  WorkspaceService._internal() {
    _initializeDefaultWorkspaces();
  }

  static final WorkspaceService instance = WorkspaceService._internal();

  // ==========================================================
  // WORKSPACE LIST
  // ==========================================================

  final List<WorkspaceModel> _workspaces = [];

  // ==========================================================
  // DEFAULT WORKSPACE IDS
  // ==========================================================

  static const String _defaultWorkspaceOneId = 'default-aws-devops';

  static const String _defaultWorkspaceTwoId = 'default-kubernetes';

  // ==========================================================
  // GET ALL WORKSPACES
  // ==========================================================

  List<WorkspaceModel> get workspaces {
    return List.unmodifiable(_workspaces);
  }

  // ==========================================================
  // TOTAL WORKSPACES
  // ==========================================================

  int get totalWorkspaces {
    return _workspaces.length;
  }

  // ==========================================================
  // INITIALIZE DEFAULT WORKSPACES
  // ==========================================================

  void _initializeDefaultWorkspaces() {
    if (_workspaces.isNotEmpty) {
      return;
    }

    _workspaces.addAll([
      _createAwsDevOpsWorkspace(),
      _createKubernetesWorkspace(),
    ]);
  }

  // ==========================================================
  // DEFAULT WORKSPACE 1
  // ==========================================================

  WorkspaceModel _createAwsDevOpsWorkspace() {
    return WorkspaceModel(
      id: _defaultWorkspaceOneId,

      name: 'AWS DevOps Journey',

      description: 'Learn AWS, DevOps, cloud computing and CI/CD step by step.',

      goal: 'Become confident in AWS and DevOps technologies.',

      category: 'Cloud',

      priority: 'High',

      progress: 0.74,

      members: const ['Sudhakar', 'Arun', 'Kumar'],

      startDate: DateTime(2026, 1, 10),

      endDate: DateTime(2026, 12, 31),

      createdAt: DateTime(2026, 1, 10),
    );
  }

  // ==========================================================
  // DEFAULT WORKSPACE 2
  // ==========================================================

  WorkspaceModel _createKubernetesWorkspace() {
    return WorkspaceModel(
      id: _defaultWorkspaceTwoId,

      name: 'Kubernetes Learning',

      description:
          'Learn Kubernetes, containers, networking and production troubleshooting.',

      goal: 'Build strong Kubernetes and container orchestration skills.',

      category: 'DevOps',

      priority: 'Medium',

      progress: 0.42,

      members: const ['Sudhakar', 'Arun'],

      startDate: DateTime(2026, 2, 1),

      endDate: DateTime(2026, 11, 30),

      createdAt: DateTime(2026, 2, 1),
    );
  }

  // ==========================================================
  // ADD WORKSPACE
  // ==========================================================

  void addWorkspace(WorkspaceModel workspace) {
    // Prevent duplicate workspace IDs.
    final bool alreadyExists = _workspaces.any(
      (item) => item.id == workspace.id,
    );

    if (alreadyExists) {
      return;
    }

    // New workspaces are always added at the bottom.
    _workspaces.add(workspace);

    notifyListeners();
  }

  // ==========================================================
  // UPDATE WORKSPACE
  // ==========================================================

  void updateWorkspace(WorkspaceModel workspace) {
    final int index = _workspaces.indexWhere((item) => item.id == workspace.id);

    if (index == -1) {
      return;
    }

    _workspaces[index] = workspace;

    notifyListeners();
  }

  // ==========================================================
  // DELETE WORKSPACE
  // ==========================================================

  void deleteWorkspace(String id) {
    final bool exists = _workspaces.any((item) => item.id == id);

    if (!exists) {
      return;
    }

    _workspaces.removeWhere((item) => item.id == id);

    notifyListeners();
  }

  // ==========================================================
  // GET WORKSPACE BY ID
  // ==========================================================

  WorkspaceModel? getWorkspaceById(String id) {
    for (final WorkspaceModel workspace in _workspaces) {
      if (workspace.id == id) {
        return workspace;
      }
    }

    return null;
  }

  // ==========================================================
  // CHECK WORKSPACE EXISTS
  // ==========================================================

  bool contains(String id) {
    return _workspaces.any((item) => item.id == id);
  }

  // ==========================================================
  // RESTORE DEFAULT WORKSPACES
  // ==========================================================

  void restoreDefaultWorkspaces() {
    bool changed = false;

    // --------------------------------------------------------
    // Restore AWS DevOps Workspace
    // --------------------------------------------------------

    if (!contains(_defaultWorkspaceOneId)) {
      _workspaces.insert(0, _createAwsDevOpsWorkspace());

      changed = true;
    }

    // --------------------------------------------------------
    // Restore Kubernetes Workspace
    // --------------------------------------------------------

    if (!contains(_defaultWorkspaceTwoId)) {
      final int insertIndex = _workspaces.isNotEmpty ? 1 : 0;

      _workspaces.insert(insertIndex, _createKubernetesWorkspace());

      changed = true;
    }

    if (changed) {
      notifyListeners();
    }
  }

  // ==========================================================
  // CLEAR ALL
  // ==========================================================

  void clearAll() {
    _workspaces.clear();

    // Keep the two example workspaces.
    _workspaces.addAll([
      _createAwsDevOpsWorkspace(),
      _createKubernetesWorkspace(),
    ]);

    notifyListeners();
  }
}
