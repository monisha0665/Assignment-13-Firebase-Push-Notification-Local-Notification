import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../services/notification_navigation_service.dart';
import 'sign_in_screen.dart';
import 'task_list_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();
  String? _syncedUserId;

  void _syncUserToken(User user) {
    if (_syncedUserId == user.uid) return;
    _syncedUserId = user.uid;
    FcmService.instance.syncTokenForUser(userId: user.uid, email: user.email);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationNavigationService.instance.consumePendingNavigation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          _syncedUserId = null;
          return SignInScreen(authService: _authService);
        }

        _syncUserToken(user);
        return TaskListScreen(user: user, authService: _authService);
      },
    );
  }
}
