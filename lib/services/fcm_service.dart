import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/task_model.dart';
import 'local_notification_service.dart';
import 'notification_navigation_service.dart';
import 'task_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
  }

  debugPrint(
    'FCM background message received: ${message.messageId} | data: ${message.data}',
  );

  if (message.notification == null && message.data.isNotEmpty) {
    final title = (message.data['title'] as String?) ?? 'New Task';
    final body =
        (message.data['body'] as String?) ??
        (message.data['message'] as String?) ??
        'You have a task update.';
    final taskId = _extractTaskId(message.data);
    final priority = TaskPriority.fromString(
      message.data['priority'] as String?,
    );

    await LocalNotificationService.instance.initialize();
    await LocalNotificationService.instance.showTaskNotification(
      title: title,
      body: body,
      taskId: taskId,
      priority: priority,
    );
  }
}

String? _extractTaskId(Map<String, dynamic> data) {
  final dynamic raw = data['taskId'] ?? data['task_id'] ?? data['id'];
  if (raw == null) return null;
  final text = raw.toString().trim();
  return text.isEmpty ? null : text;
}

class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  bool _initialized = false;
  String? _fcmToken;
  AuthorizationStatus _authorizationStatus = AuthorizationStatus.notDetermined;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  String? get fcmToken => _fcmToken;
  AuthorizationStatus get authorizationStatus => _authorizationStatus;

  Future<void> initialize() async {
    if (_initialized) return;

    await LocalNotificationService.instance.initialize();

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    _authorizationStatus = settings.authorizationStatus;

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    await refreshToken();

    _onTokenRefreshSub = _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      debugPrint('FCM token refreshed: $newToken');
    });

    _onMessageSub = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );

    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleNotificationOpened,
    );

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationOpened(initialMessage);
    }

    _initialized = true;
  }

  Future<String?> refreshToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      debugPrint('Device FCM Token: $_fcmToken');
      return _fcmToken;
    } catch (e) {
      debugPrint('Unable to fetch FCM token: $e');
      return null;
    }
  }

  Future<void> syncTokenForUser({required String userId, String? email}) async {
    final token = _fcmToken ?? await refreshToken();
    if (token == null || token.isEmpty) return;

    try {
      await TaskService().saveUserFcmToken(
        userId: userId,
        token: token,
        email: email,
      );
    } catch (e) {
      debugPrint('Could not save FCM token to Firestore: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint(
      'FCM foreground message: ${message.notification?.title} | data: ${message.data}',
    );

    final title =
        message.notification?.title ??
        (message.data['title'] as String?) ??
        'New Task';
    final body =
        message.notification?.body ??
        (message.data['body'] as String?) ??
        (message.data['message'] as String?) ??
        'You have a new task notification.';
    final taskId = _extractTaskId(message.data);
    final priority = TaskPriority.fromString(
      message.data['priority'] as String?,
    );

    await LocalNotificationService.instance.showTaskNotification(
      title: title,
      body: body,
      taskId: taskId,
      priority: priority,
    );
  }

  void _handleNotificationOpened(RemoteMessage message) {
    final taskId = _extractTaskId(message.data);
    debugPrint('FCM notification tapped (taskId=$taskId)');
    NotificationNavigationService.instance.handleNotificationTap(
      taskId: taskId,
    );
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    await _onTokenRefreshSub?.cancel();
  }
}
