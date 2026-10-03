import '../models/ticket_model.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  final List<LearningTicket> _tickets = [
    LearningTicket(
      id: 'lin-001',
      title: 'Linux Fundamentals',
      category: 'Linux',
      subcategory: 'Basics',
      description:
          'Learn basic Linux commands, filesystem structure and terminal navigation.',
      learningObjective:
          'Build a strong foundation in Linux administration and command-line usage.',
      priority: 'Low',
      dueDate: '2026-10-02',
      tasks: [
        TicketTask(id: 'lin-001-1', title: 'Learn basic commands', description: 'Practice pwd, ls, cd, mkdir and rm.', isCompleted: true),
        TicketTask(id: 'lin-001-2', title: 'Understand Linux filesystem', description: 'Learn the Linux directory hierarchy.', isCompleted: true),
        TicketTask(id: 'lin-001-3', title: 'Practice terminal navigation', description: 'Work with files and directories from the terminal.', isCompleted: true),
        TicketTask(id: 'lin-001-4', title: 'Complete Linux basics exercise', description: 'Complete a practical Linux command exercise.', isCompleted: true),
      ],
    ),
    LearningTicket(
      id: 'lin-002',
      title: 'File Permissions',
      category: 'Linux',
      subcategory: 'File System',
      description:
          'Learn and practice Linux file permissions, ownership and Access Control Lists.',
      learningObjective:
          'Understand rwx permissions and confidently use chmod, chown, chgrp and ACL.',
      priority: 'High',
      dueDate: '2026-10-08',
      tasks: [
        TicketTask(id: 'lin-002-1', title: 'Understand rwx permissions', description: 'Learn owner, group and others permissions.', isCompleted: true),
        TicketTask(id: 'lin-002-2', title: 'Practice chmod numeric notation', description: 'Practice 755, 644 and other numeric modes.', isCompleted: true),
        TicketTask(id: 'lin-002-3', title: 'Practice chmod symbolic notation', description: 'Practice u, g, o, +, - and =.', isCompleted: false),
        TicketTask(id: 'lin-002-4', title: 'Learn chown and ACL', description: 'Practice ownership and access control commands.', isCompleted: false),
      ],
    ),
    LearningTicket(
      id: 'lin-003',
      title: 'Users and Groups',
      category: 'Linux',
      subcategory: 'User Management',
      description: 'Learn user and group administration in Linux.',
      learningObjective: 'Create, modify and manage Linux users and groups safely.',
      priority: 'High',
      dueDate: '2026-10-12',
      tasks: [
        TicketTask(id: 'lin-003-1', title: 'Create Linux users', description: 'Practice useradd and passwd.', isCompleted: true),
        TicketTask(id: 'lin-003-2', title: 'Create and manage groups', description: 'Practice groupadd and group membership.', isCompleted: false),
        TicketTask(id: 'lin-003-3', title: 'Use usermod', description: 'Practice modifying users and secondary groups.', isCompleted: false),
        TicketTask(id: 'lin-003-4', title: 'Verify user access', description: 'Test permissions and group-based access.', isCompleted: false),
      ],
    ),
    LearningTicket(
      id: 'lin-004',
      title: 'Process Management',
      category: 'Linux',
      subcategory: 'System Admin',
      description: 'Learn Linux processes, services and systemd.',
      learningObjective: 'Monitor, troubleshoot and manage Linux processes.',
      priority: 'Medium',
      dueDate: '2026-10-15',
      tasks: [
        TicketTask(id: 'lin-004-1', title: 'Understand processes', description: 'Learn PID, PPID and process states.'),
        TicketTask(id: 'lin-004-2', title: 'Use ps and top', description: 'Monitor running processes.'),
        TicketTask(id: 'lin-004-3', title: 'Manage processes', description: 'Practice kill, pkill and signals.'),
        TicketTask(id: 'lin-004-4', title: 'Understand systemd services', description: 'Inspect and manage services with systemctl.'),
      ],
    ),
    LearningTicket(
      id: 'lin-005',
      title: 'Networking',
      category: 'Linux',
      subcategory: 'Networking',
      description: 'Understand Linux networking basics, IP, DNS, SSH and firewall.',
      learningObjective: 'Build practical Linux networking troubleshooting skills.',
      priority: 'Medium',
      dueDate: '2026-10-20',
      tasks: [
        TicketTask(id: 'lin-005-1', title: 'Understand IP addressing', description: 'Learn interfaces, IP addresses and CIDR.'),
        TicketTask(id: 'lin-005-2', title: 'Practice networking commands', description: 'Use ip, ss, ping and traceroute.'),
        TicketTask(id: 'lin-005-3', title: 'Understand DNS', description: 'Learn basic DNS troubleshooting.'),
        TicketTask(id: 'lin-005-4', title: 'Practice SSH', description: 'Connect and troubleshoot remote Linux systems.'),
      ],
    ),
    LearningTicket(
      id: 'lin-006',
      title: 'Shell Scripting',
      category: 'Linux',
      subcategory: 'Scripting',
      description: 'Learn Bash scripting, automation and cron jobs.',
      learningObjective: 'Automate common Linux administration tasks with Bash.',
      priority: 'Medium',
      dueDate: '2026-10-25',
      tasks: [
        TicketTask(id: 'lin-006-1', title: 'Learn Bash variables', description: 'Use variables and command substitution.'),
        TicketTask(id: 'lin-006-2', title: 'Practice conditions and loops', description: 'Build if statements and loops.'),
        TicketTask(id: 'lin-006-3', title: 'Write an admin script', description: 'Create a practical system administration script.'),
        TicketTask(id: 'lin-006-4', title: 'Schedule a cron job', description: 'Automate a recurring task using cron.'),
      ],
    ),
    LearningTicket(
      id: 'lin-007',
      title: 'System Services',
      category: 'Linux',
      subcategory: 'System Admin',
      description: 'Manage and troubleshoot system services using systemd.',
      learningObjective: 'Understand service lifecycle, logs and startup configuration.',
      priority: 'Low',
      dueDate: '2026-10-28',
      tasks: [
        TicketTask(id: 'lin-007-1', title: 'List systemd services', description: 'Inspect service states.'),
        TicketTask(id: 'lin-007-2', title: 'Start and stop services', description: 'Practice systemctl operations.'),
        TicketTask(id: 'lin-007-3', title: 'Enable services', description: 'Configure services to start at boot.'),
        TicketTask(id: 'lin-007-4', title: 'Troubleshoot service logs', description: 'Use journalctl to inspect failures.'),
      ],
    ),
    LearningTicket(
      id: 'lin-008',
      title: 'Backup and Recovery',
      category: 'Linux',
      subcategory: 'Operations',
      description: 'Learn backup strategies, tar, rsync and restore procedures.',
      learningObjective: 'Perform safe Linux backups and basic recovery operations.',
      priority: 'Low',
      dueDate: '2026-11-02',
      tasks: [
        TicketTask(id: 'lin-008-1', title: 'Understand backup strategies', description: 'Learn full, incremental and differential backups.'),
        TicketTask(id: 'lin-008-2', title: 'Practice tar backups', description: 'Create and extract tar archives.'),
        TicketTask(id: 'lin-008-3', title: 'Practice rsync', description: 'Synchronize directories safely.'),
        TicketTask(id: 'lin-008-4', title: 'Perform a restore', description: 'Restore files from a backup.'),
      ],
    ),
  ];

  List<LearningTicket> getAllTickets() => List.unmodifiable(_tickets);

  List<LearningTicket> getTicketsByCategory(String category) {
    final String normalized = category.trim().toLowerCase();
    return _tickets
        .where((ticket) => ticket.category.toLowerCase() == normalized)
        .toList();
  }

  LearningTicket? getTicketById(String id) {
    final String normalized = id.trim().toLowerCase();
    for (final LearningTicket ticket in _tickets) {
      if (ticket.id.toLowerCase() == normalized) {
        return ticket;
      }
    }
    return null;
  }

  List<LearningTicket> searchTickets(String query) {
    final String search = query.trim().toLowerCase();
    if (search.isEmpty) return getAllTickets();

    return _tickets.where((ticket) {
      return ticket.id.toLowerCase().contains(search) ||
          ticket.title.toLowerCase().contains(search) ||
          ticket.category.toLowerCase().contains(search) ||
          ticket.subcategory.toLowerCase().contains(search) ||
          ticket.description.toLowerCase().contains(search);
    }).toList();
  }

  List<String> getCategories() {
    return _tickets.map((ticket) => ticket.category).toSet().toList();
  }

  void toggleTask(String ticketId, String taskId) {
    final LearningTicket? ticket = getTicketById(ticketId);
    if (ticket == null) return;

    final int index = ticket.tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;

    ticket.tasks[index].isCompleted = !ticket.tasks[index].isCompleted;
  }

  int getCompletedTicketsCount() {
    return _tickets.where((ticket) => ticket.isCompleted).length;
  }

  int getTotalTicketsCount() => _tickets.length;

  int getOverallProgress() {
    if (_tickets.isEmpty) return 0;

    int total = 0;
    for (final LearningTicket ticket in _tickets) {
      total += ticket.progressPercentage;
    }

    return (total / _tickets.length).round();
  }
}
