import 'package:flutter/material.dart';

import '../../../services/api/api_client.dart';
import '../../../services/auth/token_storage.dart';

class NotificationButton extends StatefulWidget {
  final VoidCallback? onTap;
  final int notificationCount;

  const NotificationButton({super.key, this.onTap, this.notificationCount = 0});

  @override
  State<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<NotificationButton> {
  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  int _unreadCount = 0;
  bool _isLoadingCount = false;

  @override
  void initState() {
    super.initState();
    _unreadCount = widget.notificationCount;
    _loadUnreadCount();
  }

  @override
  void didUpdateWidget(covariant NotificationButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Keep in sync if the parent screen refreshes the count.
    if (oldWidget.notificationCount != widget.notificationCount) {
      _unreadCount = widget.notificationCount;
    }
  }

  Future<String?> _getAccessToken() => _tokenStorage.getAccessToken();

  Future<void> _loadUnreadCount() async {
    if (_isLoadingCount) return;
    _isLoadingCount = true;

    try {
      final token = await _getAccessToken();
      if (token == null || token.trim().isEmpty) return;

      final response = await _apiClient.getUnreadNotificationCount(
        accessToken: token,
      );

      final statusCode = response['statusCode'] as int? ?? 500;
      if (statusCode < 200 || statusCode >= 300) return;

      final data = response['data'];
      int? count;

      if (data is Map) {
        final value =
            data['unread_count'] ?? data['unreadCount'] ?? data['count'];
        if (value is num) count = value.toInt();
        if (value is String) count = int.tryParse(value);
      } else if (data is num) {
        count = data.toInt();
      }

      if (mounted && count != null) {
        setState(() => _unreadCount = count!.clamp(0, 999999));
      }
    } catch (e) {
      debugPrint('LOAD UNREAD NOTIFICATION COUNT ERROR: $e');
    } finally {
      _isLoadingCount = false;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchNotifications() async {
    final token = await _getAccessToken();

    if (token == null || token.trim().isEmpty) {
      throw Exception('Login session expired. Please login again.');
    }

    final response = await _apiClient.getNotifications(accessToken: token);
    final statusCode = response['statusCode'] as int? ?? 500;

    if (statusCode < 200 || statusCode >= 300) {
      final data = response['data'];
      final detail = data is Map ? data['detail']?.toString() : null;
      throw Exception(
        detail?.isNotEmpty == true ? detail : 'Unable to load notifications.',
      );
    }

    final data = response['data'];
    final List<dynamic> items;

    if (data is List) {
      items = data;
    } else if (data is Map && data['data'] is List) {
      items = data['data'] as List<dynamic>;
    } else if (data is Map && data['notifications'] is List) {
      items = data['notifications'] as List<dynamic>;
    } else {
      items = <dynamic>[];
    }

    return items
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _markAsRead(Map<String, dynamic> notification) async {
    final id = notification['id']?.toString();
    final isRead =
        notification['read'] == true || notification['is_read'] == true;

    if (id == null || id.isEmpty || isRead) return;

    final token = await _getAccessToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Login session expired. Please login again.');
    }

    final response = await _apiClient.markNotificationAsRead(
      notificationId: id,
      accessToken: token,
    );

    final statusCode = response['statusCode'] as int? ?? 500;
    if (statusCode < 200 || statusCode >= 300) {
      final data = response['data'];
      final detail = data is Map ? data['detail']?.toString() : null;
      throw Exception(
        detail?.isNotEmpty == true
            ? detail
            : 'Unable to mark notification as read.',
      );
    }

    if (mounted) {
      setState(() {
        notification['read'] = true;
        notification['is_read'] = true;
        if (_unreadCount > 0) _unreadCount--;
      });
    }

    await _loadUnreadCount();
  }

  Future<void> _openNotifications() async {
    widget.onTap?.call();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDarkMode = theme.brightness == Brightness.dark;
        final textColor = isDarkMode ? Colors.white : const Color(0xff171827);
        final secondaryColor = isDarkMode
            ? Colors.grey.shade400
            : Colors.grey.shade600;
        final cardColor = isDarkMode
            ? const Color(0xff191C2D)
            : const Color(0xffF7F6FC);

        return SafeArea(
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * 0.72,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: secondaryColor.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xff7C4DFF,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.notifications_rounded,
                          color: Color(0xff7C4DFF),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notifications',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _unreadCount == 0
                                  ? 'You are all caught up'
                                  : '$_unreadCount unread notification${_unreadCount == 1 ? '' : 's'}',
                              style: TextStyle(
                                color: secondaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh notifications',
                        onPressed: () {
                          // The FutureBuilder below refreshes when the sheet
                          // is reopened. This button reloads the count.
                          _loadUnreadCount();
                        },
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: secondaryColor,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(Icons.close_rounded, color: secondaryColor),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? const Color(0xff292C40)
                      : const Color(0xffEEEEF5),
                ),
                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _fetchNotifications(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_off_outlined,
                                  size: 42,
                                  color: secondaryColor,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  snapshot.error.toString().replaceFirst(
                                    'Exception: ',
                                    '',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: textColor),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(sheetContext);
                                    _openNotifications();
                                  },
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Try again'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final notifications = snapshot.data ?? [];

                      if (notifications.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  size: 52,
                                  color: secondaryColor,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No notifications yet',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Your updates will appear here.',
                                  style: TextStyle(
                                    color: secondaryColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                        itemCount: notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final notification = notifications[index];
                          final isRead =
                              notification['read'] == true ||
                              notification['is_read'] == true;
                          final title =
                              notification['title']?.toString() ??
                              'Notification';
                          final body =
                              notification['body']?.toString() ??
                              notification['message']?.toString() ??
                              '';
                          final createdAt =
                              notification['created_at'] ??
                              notification['createdAt'];
                          final timeLabel = _formatTime(createdAt);

                          return Material(
                            color: isRead
                                ? cardColor
                                : const Color(
                                    0xff7C4DFF,
                                  ).withValues(alpha: isDarkMode ? 0.18 : 0.08),
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                try {
                                  await _markAsRead(notification);
                                  if (sheetContext.mounted) {
                                    ScaffoldMessenger.of(
                                      sheetContext,
                                    ).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Notification marked as read',
                                        ),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (sheetContext.mounted) {
                                    ScaffoldMessenger.of(
                                      sheetContext,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xff7C4DFF,
                                        ).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.notifications_active_outlined,
                                        color: Color(0xff7C4DFF),
                                        size: 21,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: textColor,
                                                    fontSize: 13,
                                                    fontWeight: isRead
                                                        ? FontWeight.w500
                                                        : FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              if (!isRead)
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  margin: const EdgeInsets.only(
                                                    left: 8,
                                                    top: 4,
                                                  ),
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: Color(
                                                          0xff7C4DFF,
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                            ],
                                          ),
                                          if (body.isNotEmpty) ...[
                                            const SizedBox(height: 5),
                                            Text(
                                              body,
                                              style: TextStyle(
                                                color: secondaryColor,
                                                fontSize: 12,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                          if (timeLabel.isNotEmpty) ...[
                                            const SizedBox(height: 7),
                                            Text(
                                              timeLabel,
                                              style: TextStyle(
                                                color: secondaryColor,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                          if (!isRead) ...[
                                            const SizedBox(height: 7),
                                            const Text(
                                              'Tap to mark as read',
                                              style: TextStyle(
                                                color: Color(0xff7C4DFF),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    await _loadUnreadCount();
  }

  String _formatTime(dynamic value) {
    if (value == null) return '';

    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();

    final local = parsed.toLocal();
    final now = DateTime.now();
    final difference = now.difference(local);

    if (difference.inMinutes < 1 && !difference.isNegative) {
      return 'Just now';
    }
    if (difference.inMinutes < 60 && !difference.isNegative) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inHours < 24 && !difference.isNegative) {
      return '${difference.inHours} hr ago';
    }
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return 'Today, ${_clockTime(local)}';
    }
    return '${local.day}/${local.month}/${local.year} • ${_clockTime(local)}';
  }

  String _clockTime(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final count = _unreadCount;

    return GestureDetector(
      onTap: _openNotifications,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDarkMode ? 0.30 : 0.08,
                  ),
                  blurRadius: 25,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: isDarkMode
                  ? const Color(0xffB9A7FF)
                  : const Color(0xff2B1F8A),
              size: 34,
            ),
          ),
          if (count > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDarkMode ? const Color(0xff0F1020) : Colors.white,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  count > 99 ? '99+' : count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
