import 'package:flutter/material.dart';

import 'demo/demo_screens.dart';
import 'screens/auth_gate.dart';
import 'services/notification_navigation_service.dart';
import 'theme/app_theme.dart';

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
  });

  final bool firebaseReady;
  final String? firebaseError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorKey: NotificationNavigationService.instance.navigatorKey,
      home: firebaseReady ? const AuthGate() : const DemoSignInScreen(),
    );
  }
}
