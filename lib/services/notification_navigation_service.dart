import 'package:flutter/material.dart';

import '../screens/task_details_screen.dart';
import 'task_service.dart';

class NotificationNavigationService {
  NotificationNavigationService._();

  static final NotificationNavigationService instance =
      NotificationNavigationService._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  String? _pendingTaskId;
  bool _pendingOpenTaskList = false;

  Future<void> handleNotificationTap({String? taskId}) async {
    final cleanTaskId = taskId?.trim();
    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      _pendingTaskId = (cleanTaskId != null && cleanTaskId.isNotEmpty)
          ? cleanTaskId
          : null;
      _pendingOpenTaskList = true;
      return;
    }

    await _navigate(navigator: navigator, taskId: cleanTaskId);
  }

  Future<void> consumePendingNavigation() async {
    if (!_pendingOpenTaskList && _pendingTaskId == null) return;

    final taskId = _pendingTaskId;
    _pendingTaskId = null;
    _pendingOpenTaskList = false;

    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    await _navigate(navigator: navigator, taskId: taskId);
  }

  Future<void> _navigate({
    required NavigatorState navigator,
    String? taskId,
  }) async {
    navigator.popUntil((route) => route.isFirst);

    if (taskId == null || taskId.isEmpty) {
      return;
    }

    try {
      final task = await TaskService().getTaskById(taskId);
      if (task != null) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                TaskDetailsScreen(taskId: task.id, initialTask: task),
          ),
        );
      }
    } catch (_) {}
  }
}
