import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/delete_task_dialog.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_badge.dart';
import 'add_edit_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.taskId,
    this.initialTask,
    this.taskService,
  });

  final String taskId;
  final TaskModel? initialTask;
  final TaskService? taskService;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late final TaskService _taskService;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _taskService = widget.taskService ?? TaskService();
  }

  Future<void> _handleEdit(TaskModel task) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditTaskScreen(
          userId: task.userId,
          existingTask: task,
          taskService: _taskService,
        ),
      ),
    );
  }

  Future<void> _handleDelete(TaskModel task) async {
    final confirmed = await showDeleteTaskDialog(
      context,
      taskTitle: task.title,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isUpdating = true);
    try {
      await _taskService.deleteTask(task.id);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: $e'),
            backgroundColor: AppColors.highSolid,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleToggleCompletion(TaskModel task) async {
    setState(() => _isUpdating = true);
    try {
      await _taskService.toggleTaskCompletion(
        taskId: task.id,
        isCompleted: !task.isCompleted,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update task: $e'),
            backgroundColor: AppColors.highSolid,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TaskModel?>(
      stream: _taskService.watchTask(widget.taskId),
      initialData: widget.initialTask,
      builder: (context, snapshot) {
        final task = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting &&
            task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const Center(
              child: Text(
                'This task no longer exists.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Details'),
            actions: [
              IconButton(
                tooltip: 'Edit Task',
                onPressed: _isUpdating ? null : () => _handleEdit(task),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete Task',
                onPressed: _isUpdating ? null : () => _handleDelete(task),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(isCompleted: task.isCompleted),
                            PriorityBadge(
                              priority: task.priority,
                              solidHigh: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.25,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          task.description.isEmpty
                              ? 'No description provided.'
                              : task.description,
                          style: TextStyle(
                            fontSize: 15.5,
                            color: task.description.isEmpty
                                ? AppColors.textMuted
                                : AppColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _MetaRow(
                          icon: Icons.calendar_today_outlined,
                          label:
                              'Due: ${DateFormatter.formatFullDateTime(task.dueDate)}',
                        ),
                        const SizedBox(height: 12),
                        _MetaRow(
                          icon: Icons.event_note_outlined,
                          label:
                              'Created: ${DateFormatter.formatDateOnly(task.createdAt)}',
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                  child: ElevatedButton(
                    onPressed: _isUpdating
                        ? null
                        : () => _handleToggleCompletion(task),
                    style: task.isCompleted
                        ? ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textSecondary,
                          )
                        : null,
                    child: _isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            task.isCompleted
                                ? 'Mark as Pending'
                                : 'Mark as Completed',
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
