import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import 'notification_navigation_service.dart';

@pragma('vm:entry-point')
void onDidReceiveBackgroundNotificationResponse(NotificationResponse response) {
  debugPrint('Background local notification tapped: ${response.payload}');
}

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const AndroidNotificationChannel highPriorityChannel =
      AndroidNotificationChannel(
        'high_priority_channel',
        'High Priority Tasks',
        description: 'Urgent notifications for high-priority tasks.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        ledColor: AppColors.highSolid,
      );

  static const AndroidNotificationChannel mediumPriorityChannel =
      AndroidNotificationChannel(
        'medium_priority_channel',
        'Medium Priority Tasks',
        description: 'Standard notifications for medium-priority tasks.',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        ledColor: AppColors.mediumSolid,
      );

  static const AndroidNotificationChannel lowPriorityChannel =
      AndroidNotificationChannel(
        'low_priority_channel',
        'Low Priority Tasks',
        description: 'Quiet notifications for low-priority tasks.',
        importance: Importance.defaultImportance,
        playSound: false,
        enableVibration: false,
        ledColor: AppColors.lowSolid,
      );

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse:
          onDidReceiveBackgroundNotificationResponse,
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.createNotificationChannel(highPriorityChannel);
      await androidPlugin.createNotificationChannel(mediumPriorityChannel);
      await androidPlugin.createNotificationChannel(lowPriorityChannel);
    }

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails != null &&
        launchDetails.didNotificationLaunchApp &&
        launchDetails.notificationResponse != null) {
      _onNotificationTapped(launchDetails.notificationResponse!);
    }

    _initialized = true;
  }

  Future<void> showTaskNotification({
    required String title,
    required String body,
    String? taskId,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize();
    }

    final channel = _channelForPriority(priority);
    final formattedTitle = _titleWithPriorityPrefix(title, priority);
    final notificationColor = _colorForPriority(priority);

    final androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: channel.importance,
      priority: _androidPriorityFor(priority),
      color: notificationColor,
      ticker: 'TaskFlow Notification',
      styleInformation: BigTextStyleInformation(body),
    );

    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: priority != TaskPriority.low,
      interruptionLevel: switch (priority) {
        TaskPriority.high => InterruptionLevel.timeSensitive,
        TaskPriority.medium => InterruptionLevel.active,
        TaskPriority.low => InterruptionLevel.passive,
      },
    );

    final payload = jsonEncode({
      if (taskId != null && taskId.isNotEmpty) 'taskId': taskId,
      'priority': priority.name,
    });

    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: formattedTitle,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      ),
      payload: payload,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    final rawPayload = response.payload;
    String? taskId;

    if (rawPayload != null && rawPayload.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPayload);
        if (decoded is Map<String, dynamic>) {
          taskId = decoded['taskId'] as String?;
        }
      } catch (_) {
        taskId = rawPayload;
      }
    }

    NotificationNavigationService.instance.handleNotificationTap(
      taskId: taskId,
    );
  }

  AndroidNotificationChannel _channelForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return highPriorityChannel;
      case TaskPriority.medium:
        return mediumPriorityChannel;
      case TaskPriority.low:
        return lowPriorityChannel;
    }
  }

  Priority _androidPriorityFor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Priority.high;
      case TaskPriority.medium:
        return Priority.defaultPriority;
      case TaskPriority.low:
        return Priority.low;
    }
  }

  Color _colorForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.highSolid;
      case TaskPriority.medium:
        return AppColors.mediumSolid;
      case TaskPriority.low:
        return AppColors.lowSolid;
    }
  }

  String _titleWithPriorityPrefix(String title, TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return '[High Priority] $title';
      case TaskPriority.medium:
        return title;
      case TaskPriority.low:
        return '[Low] $title';
    }
  }
}
