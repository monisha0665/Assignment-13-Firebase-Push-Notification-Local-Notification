# TaskFlow — Firebase Task Manager (Push + Local Notifications)

A Flutter + Firebase Task Manager built with Firebase Authentication (Email/Password & Google Sign-In), Cloud Firestore CRUD, Firebase Cloud Messaging (FCM), and `flutter_local_notifications` for foreground, background, and terminated notification handling.

## Project Structure

Every feature is organized into separate, focused files under `lib/`:

- `lib/main.dart` — Entry point, Firebase initialization, and top-level FCM background handler registration
- `lib/app.dart` — Root `TaskFlowApp` widget with theme and global `navigatorKey`
- `lib/firebase_options.dart` — Firebase configuration template (replaced by `flutterfire configure`)
- `lib/theme/app_theme.dart` — Color palette and Material 3 theme matching the TaskFlow Figma UI
- `lib/models/task_model.dart` — `TaskModel`, `TaskPriority`, `TaskFilter`, and Firestore serialization
- `lib/utils/date_formatter.dart` — Date and time formatting helpers
- `lib/services/`
  - `auth_service.dart` — Email/Password & Google Sign-In via Firebase Auth
  - `task_service.dart` — Cloud Firestore Task CRUD & user FCM token sync
  - `local_notification_service.dart` — Priority-based local notification channels (High/Medium/Low) & click handling
  - `fcm_service.dart` — FCM permissions, token retrieval/refresh, foreground/background/terminated message handling
  - `notification_navigation_service.dart` — Global navigation to Task List or exact Task Details on notification tap
- `lib/screens/`
  - `auth_gate.dart` — Reactive auth wrapper routing between Sign In and Task List
  - `firebase_setup_screen.dart` — Setup guide shown if Firebase config files are missing
  - `sign_in_screen.dart` / `sign_up_screen.dart` — Authentication screens
  - `task_list_screen.dart` — Task List with search, All/Pending/Completed filters, and `+ New Task` FAB
  - `add_edit_task_screen.dart` — Create and edit tasks with due date/time picker and priority selector
  - `task_details_screen.dart` — Live task details with edit, delete confirmation, and completion toggle
- `lib/widgets/`
  - `taskflow_logo.dart`, `google_sign_in_button.dart`, `task_card.dart`, `priority_badge.dart`, `status_badge.dart`, `priority_selector.dart`, `delete_task_dialog.dart`, `notification_center_sheet.dart`

## Firebase Setup

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable:
   - **Authentication**: Email/Password and Google providers
   - **Cloud Firestore**: Create a database
   - **Cloud Messaging**: Enabled by default
3. Connect the Flutter project using **either**:
   - **FlutterFire CLI** (recommended):
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
   - **Manual native config**:
     - Place `google-services.json` in `android/app/google-services.json` (the Gradle plugin auto-applies when this file is present).
     - Place `GoogleService-Info.plist` in `ios/Runner/GoogleService-Info.plist`.
4. For Google Sign-In on Android, add your debug SHA-1 fingerprint in Firebase Console → Project Settings → Your Android App.

## Testing Push & Local Notifications

1. Sign in to the app and tap the **bell icon** in the top-right AppBar to view and copy your **Device FCM Token**.
2. To test **foreground local notifications** immediately, tap **Low**, **Medium**, or **High** in the Notification sheet, then tap the notification banner to open the task.
3. To test **Firebase Cloud Messaging (FCM)** from Firebase Console → Messaging → Send test message:
   - Paste your Device FCM Token.
   - Set **Notification title**: `New Task`
   - Set **Notification text**: `You have a new task: Complete Flutter Assignment`
   - Optional **Additional options → Custom data**:
     - `taskId`: `<your-firestore-task-doc-id>`
     - `priority`: `high` (or `medium` / `low`)
   - Test in all three app states:
     - **Foreground**: FCM message is intercepted by `FirebaseMessaging.onMessage` and shown via `flutter_local_notifications` using the priority-specific channel.
     - **Background**: System shows the FCM notification; tapping it triggers `FirebaseMessaging.onMessageOpenedApp` and opens the task.
     - **Terminated**: Tapping the notification launches the app and `FirebaseMessaging.instance.getInitialMessage()` opens the task.
