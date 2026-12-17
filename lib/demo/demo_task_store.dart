import 'package:flutter/foundation.dart';

import '../models/task_model.dart';

class DemoTaskStore extends ChangeNotifier {
  DemoTaskStore._()
    : _tasks = [
        TaskModel(
          id: 'demo-task-1',
          userId: 'demo-user',
          title: 'Update Project Documentation',
          description: 'Document Firebase Auth, Firestore schema, and notification channels in README.md.',
          dueDate: DateTime(2026, 12, 15, 14, 0),
          priority: TaskPriority.low,
          isCompleted: true,
          createdAt: DateTime(2026, 12, 12),
        ),
        TaskModel(
          id: 'demo-task-2',
          userId: 'demo-user',
          title: 'Complete Flutter Assignment',
          description: 'Implement Firebase Auth, Cloud Firestore, FCM Push Notifications, and Flutter Local Notifications foreground handling.',
          dueDate: DateTime.now().copyWith(
            hour: 17,
            minute: 0,
            second: 0,
            millisecond: 0,
          ),
          priority: TaskPriority.high,
          isCompleted: false,
          createdAt: DateTime(2026, 12, 13),
        ),
        TaskModel(
          id: 'demo-task-3',
          userId: 'demo-user',
          title: 'Design Push Notification Flow',
          description: 'Configure foreground, background, and terminated notification click handling with taskId routing.',
          dueDate: DateTime(2026, 12, 13, 18, 0),
          priority: TaskPriority.medium,
          isCompleted: false,
          createdAt: DateTime(2026, 12, 11),
        ),
      ];

  static final DemoTaskStore instance = DemoTaskStore._();

  final List<TaskModel> _tasks;
  final Map<String, String> _accounts = {'demo@taskflow.app': 'password123'};

  String? _currentUserEmail;

  String? get currentUserEmail => _currentUserEmail;
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  String? signIn(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized) &&
        _accounts[normalized] != password) {
      return 'Incorrect password for $normalized.';
    }
    _accounts.putIfAbsent(normalized, () => password);
    _currentUserEmail = normalized;
    notifyListeners();
    return null;
  }

  String? signUp(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      return 'An account already exists with $normalized.';
    }
    _accounts[normalized] = password;
    _currentUserEmail = normalized;
    notifyListeners();
    return null;
  }

  void signInWithGoogle(String email) {
    _currentUserEmail = email;
    notifyListeners();
  }

  void signOut() {
    _currentUserEmail = null;
    notifyListeners();
  }

  TaskModel? getById(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  TaskModel addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) {
    final task = TaskModel(
      id: 'demo-task-${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserEmail ?? 'demo-user',
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    notifyListeners();
    return task;
  }

  void updateTask(TaskModel updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tasks[index] = updated;
      notifyListeners();
    }
  }

  void toggleComplete(String taskId, bool isCompleted) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isCompleted: isCompleted);
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }
}
