import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';

class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TaskPriority selected;
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _buildSegment(TaskPriority.low, showRightBorder: true),
          _buildSegment(TaskPriority.medium, showRightBorder: true),
          _buildSegment(TaskPriority.high, showRightBorder: false),
        ],
      ),
    );
  }

  Widget _buildSegment(TaskPriority priority, {required bool showRightBorder}) {
    final isSelected = selected == priority;
    final Color activeColor = switch (priority) {
      TaskPriority.low => AppColors.lowSolid,
      TaskPriority.medium => AppColors.mediumSolid,
      TaskPriority.high => AppColors.highSolid,
    };

    return Expanded(
      child: InkWell(
        onTap: () => onChanged(priority),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            border: showRightBorder
                ? const Border(right: BorderSide(color: AppColors.border))
                : null,
          ),
          child: Text(
            priority.label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
