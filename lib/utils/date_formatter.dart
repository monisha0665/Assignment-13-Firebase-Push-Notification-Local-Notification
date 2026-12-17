import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateOnly = DateFormat('MMM d, y');
  static final DateFormat _timeOnly = DateFormat('h:mm a');
  static final DateFormat _dateAndTime = DateFormat('MMM d, y, h:mm a');

  static String formatCardDueDate(DateTime dateTime) {
    final now = DateTime.now();
    final isToday =
        now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day;

    if (isToday) {
      return 'Today, ${_timeOnly.format(dateTime)}';
    }

    if (dateTime.hour == 0 && dateTime.minute == 0) {
      return _dateOnly.format(dateTime);
    }

    return _dateOnly.format(dateTime);
  }

  static String formatFullDateTime(DateTime dateTime) {
    return _dateAndTime.format(dateTime);
  }

  static String formatDateOnly(DateTime dateTime) {
    return _dateOnly.format(dateTime);
  }
}
