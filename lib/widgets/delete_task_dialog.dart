import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<bool> showDeleteTaskDialog(
  BuildContext context, {
  required String taskTitle,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to delete "$taskTitle"? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.highSolid,
              foregroundColor: Colors.white,
              minimumSize: const Size(96, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
