import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({
    super.key,
    required this.priority,
    this.solidHigh = false,
    this.compact = false,
  });

  final TaskPriority priority;
  final bool solidHigh;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color bgColor, Color textColor) = switch (priority) {
      TaskPriority.low => (AppColors.lowBg, AppColors.lowText),
      TaskPriority.medium => (AppColors.mediumBg, AppColors.mediumText),
      TaskPriority.high =>
        solidHigh
            ? (AppColors.highSolid, Colors.white)
            : (AppColors.highBg, AppColors.highText),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: textColor,
          fontSize: compact ? 11.5 : 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
