import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static bool get isConfigured {
    try {
      final options = currentPlatform;
      return options.apiKey.isNotEmpty &&
          !options.apiKey.startsWith('YOUR_') &&
          options.appId.isNotEmpty &&
          !options.appId.startsWith('YOUR_');
    } catch (_) {
      return false;
    }
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBAaNsE7deUrMzoVZB0ToRrKKvs8VxMnq4',
    appId: '1:367829985551:web:fca897a4de524fcaf4767a',
    messagingSenderId: '367829985551',
    projectId: 'taskflow-86942',
    authDomain: 'taskflow-86942.firebaseapp.com',
    storageBucket: 'taskflow-86942.firebasestorage.app',
    measurementId: 'G-9W7PF821LY',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDuNWZOyQK2wqSSi_Hu0V7uHUlu3kYYlyY',
    appId: '1:367829985551:android:5bb3f8a05566593bf4767a',
    messagingSenderId: '367829985551',
    projectId: 'taskflow-86942',
    storageBucket: 'taskflow-86942.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCqD72jrN0v1nN7-HVOGfwjvDJZCNCrXqU',
    appId: '1:367829985551:ios:b2b496a59a44a940f4767a',
    messagingSenderId: '367829985551',
    projectId: 'taskflow-86942',
    storageBucket: 'taskflow-86942.firebasestorage.app',
    iosClientId: '367829985551-jecdvutjmj2e9b3khcpq4e9v75kam2a5.apps.googleusercontent.com',
    iosBundleId: 'com.example.module13Assignment',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.example.module13Assignment',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBAaNsE7deUrMzoVZB0ToRrKKvs8VxMnq4',
    appId: '1:367829985551:web:b0b86cdc1d90ece2f4767a',
    messagingSenderId: '367829985551',
    projectId: 'taskflow-86942',
    authDomain: 'taskflow-86942.firebaseapp.com',
    storageBucket: 'taskflow-86942.firebasestorage.app',
    measurementId: 'G-J2FQ3E0NDQ',
  );
}
