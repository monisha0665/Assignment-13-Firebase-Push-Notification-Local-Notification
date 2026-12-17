import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/task_model.dart';
import '../services/fcm_service.dart';
import '../services/local_notification_service.dart';
import '../theme/app_theme.dart';

class NotificationCenterSheet extends StatefulWidget {
  const NotificationCenterSheet({super.key, this.sampleTask});

  final TaskModel? sampleTask;

  @override
  State<NotificationCenterSheet> createState() =>
      _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<NotificationCenterSheet> {
  String? _token;
  bool _loadingToken = false;

  @override
  void initState() {
    super.initState();
    _token = FcmService.instance.fcmToken;
    if (_token == null) {
      _refreshToken();
    }
  }

  Future<void> _refreshToken() async {
    setState(() => _loadingToken = true);
    final fetched = await FcmService.instance.refreshToken();
    if (mounted) {
      setState(() {
        _token = fetched;
        _loadingToken = false;
      });
    }
  }

  Future<void> _copyToken() async {
    final token = _token;
    if (token == null || token.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: token));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('FCM token copied to clipboard'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _triggerTestNotification(TaskPriority priority) async {
    final task = widget.sampleTask;
    final title = 'New Task';
    final taskTitle = task?.title ?? 'Complete Flutter Assignment';

    await LocalNotificationService.instance.showTaskNotification(
      title: title,
      body: 'You have a new task: $taskTitle',
      taskId: task?.id,
      priority: priority,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sent ${priority.label} priority local notification'
            '${task != null ? ' (tap it to open "${task.title}")' : ''}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatPermissionStatus(AuthorizationStatus status) {
    switch (status) {
      case AuthorizationStatus.authorized:
        return 'Authorized';
      case AuthorizationStatus.provisional:
        return 'Provisional';
      case AuthorizationStatus.denied:
        return 'Denied';
      case AuthorizationStatus.deniedPermanently:
        return 'Denied Permanently';
      case AuthorizationStatus.notDetermined:
        return 'Not Determined';
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = FcmService.instance.authorizationStatus;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Push & Local Notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status == AuthorizationStatus.authorized
                        ? AppColors.completedBg
                        : AppColors.pendingBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatPermissionStatus(status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: status == AuthorizationStatus.authorized
                          ? AppColors.completedText
                          : AppColors.pendingText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Device FCM Token',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _loadingToken
                        ? const Text(
                            'Fetching token...',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : SelectableText(
                            _token ?? 'Token unavailable on this device',
                            maxLines: 3,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontFamily: 'monospace',
                            ),
                          ),
                  ),
                  IconButton(
                    tooltip: 'Refresh token',
                    onPressed: _loadingToken ? null : _refreshToken,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
                  IconButton(
                    tooltip: 'Copy token',
                    onPressed: (_token == null || _token!.isEmpty)
                        ? null
                        : _copyToken,
                    icon: const Icon(Icons.copy_rounded, size: 19),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Test Foreground Local Notification (by Priority)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap a button below to preview how foreground FCM notifications appear for each priority level. Tap the notification banner to open the task.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PriorityTestButton(
                    label: 'Low',
                    color: AppColors.lowSolid,
                    onTap: () => _triggerTestNotification(TaskPriority.low),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PriorityTestButton(
                    label: 'Medium',
                    color: AppColors.mediumSolid,
                    onTap: () => _triggerTestNotification(TaskPriority.medium),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PriorityTestButton(
                    label: 'High',
                    color: AppColors.highSolid,
                    onTap: () => _triggerTestNotification(TaskPriority.high),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityTestButton extends StatelessWidget {
  const _PriorityTestButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(42),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label),
    );
  }
}
