import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/fcm_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  bool firebaseReady = false;
  String? firebaseError;

  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }

    firebaseReady = true;

    try {
      await FcmService.instance.initialize();
    } catch (e) {
      debugPrint('FCM initialization warning: $e');
    }
  } catch (e) {
    firebaseError = e.toString();
    debugPrint('Firebase initialization skipped/failed: $e');
  }

  runApp(
    TaskFlowApp(firebaseReady: firebaseReady, firebaseError: firebaseError),
  );
}
