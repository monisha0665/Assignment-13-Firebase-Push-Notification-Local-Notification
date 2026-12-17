import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

class TaskService {
  TaskService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      _firestore.collection('tasks');

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasksCollection.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final tasks = snapshot.docs.map(TaskModel.fromFirestore).toList();
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    });
  }

  Stream<TaskModel?> watchTask(String taskId) {
    return _tasksCollection.doc(taskId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return TaskModel.fromFirestore(doc);
    });
  }

  Future<TaskModel?> getTaskById(String taskId) async {
    final doc = await _tasksCollection.doc(taskId).get();
    if (!doc.exists) return null;
    return TaskModel.fromFirestore(doc);
  }

  Future<TaskModel> addTask({
    required String userId,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) async {
    final docRef = _tasksCollection.doc();
    final task = TaskModel(
      id: docRef.id,
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    await docRef.set(task.toFirestore());
    return task;
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasksCollection.doc(task.id).update({
      'title': task.title.trim(),
      'description': task.description.trim(),
      'dueDate': Timestamp.fromDate(task.dueDate),
      'priority': task.priority.name,
      'isCompleted': task.isCompleted,
    });
  }

  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  }) async {
    await _tasksCollection.doc(taskId).update({'isCompleted': isCompleted});
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).delete();
  }

  Future<void> saveUserFcmToken({
    required String userId,
    required String token,
    String? email,
  }) async {
    await _usersCollection.doc(userId).set({
      'fcmToken': token,
      'email': ?email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
