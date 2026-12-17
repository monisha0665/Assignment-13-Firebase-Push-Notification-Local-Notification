import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:module_13_assignment/models/task_model.dart';
import 'package:module_13_assignment/theme/app_theme.dart';
import 'package:module_13_assignment/utils/date_formatter.dart';
import 'package:module_13_assignment/widgets/priority_selector.dart';
import 'package:module_13_assignment/widgets/task_card.dart';

void main() {
  group('TaskModel', () {
    test('parses priority strings safely', () {
      expect(TaskPriority.fromString('high'), TaskPriority.high);
      expect(TaskPriority.fromString('MEDIUM'), TaskPriority.medium);
      expect(TaskPriority.fromString('low'), TaskPriority.low);
      expect(TaskPriority.fromString(null), TaskPriority.low);
    });

    test('copyWith updates targeted fields without mutating others', () {
      final original = TaskModel(
        id: 'task-1',
        userId: 'user-1',
        title: 'Complete Flutter Assignment',
        description: 'Implement FCM and local notifications',
        dueDate: DateTime(2026, 12, 15, 17, 0),
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: DateTime(2026, 12, 13),
      );

      final completed = original.copyWith(isCompleted: true);
      expect(completed.id, original.id);
      expect(completed.title, original.title);
      expect(completed.isCompleted, isTrue);
      expect(original.isCompleted, isFalse);
    });
  });

  group('DateFormatter', () {
    test('formats date and time cleanly', () {
      final dt = DateTime(2026, 12, 15, 17, 0);
      expect(DateFormatter.formatDateOnly(dt), 'Dec 15, 2026');
      expect(DateFormatter.formatFullDateTime(dt), 'Dec 15, 2026, 5:00 PM');
    });
  });

  group('Task Widgets', () {
    testWidgets('TaskCard renders title, priority, and toggles checkbox',
        (tester) async {
      bool? toggledValue;
      var tapped = false;

      final task = TaskModel(
        id: 't1',
        userId: 'u1',
        title: 'Complete Flutter Assignment',
        description: 'FCM + Local Notifications',
        dueDate: DateTime(2026, 12, 15, 17, 0),
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: DateTime(2026, 12, 13),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: TaskCard(
              task: task,
              onTap: () => tapped = true,
              onToggleComplete: (value) => toggledValue = value,
            ),
          ),
        ),
      );

      expect(find.text('Complete Flutter Assignment'), findsOneWidget);
      expect(find.text('High'), findsNWidgets(2));

      await tester.tap(find.byType(Checkbox));
      expect(toggledValue, isTrue);

      await tester.tap(find.text('Complete Flutter Assignment'));
      expect(tapped, isTrue);
    });

    testWidgets('PrioritySelector notifies when priority changes',
        (tester) async {
      TaskPriority selected = TaskPriority.low;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PrioritySelector(
              selected: selected,
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      await tester.tap(find.text('High'));
      expect(selected, TaskPriority.high);

      await tester.tap(find.text('Medium'));
      expect(selected, TaskPriority.medium);
    });
  });
}
