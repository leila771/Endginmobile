import 'package:intl/intl.dart';

class DateFormatter {
  /// Format timestamp to time (e.g., "10:30 AM")
  static String formatTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  /// Format timestamp to date separator (e.g., "Today", "Yesterday", "Jan 15, 2024")
  static String formatDateSeparator(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(messageDate).inDays < 7) {
      return DateFormat('EEEE').format(dateTime); // Monday, Tuesday, etc.
    } else if (dateTime.year == now.year) {
      return DateFormat('MMM d').format(dateTime); // Jan 15
    } else {
      return DateFormat('MMM d, yyyy').format(dateTime); // Jan 15, 2024
    }
  }

  /// Format timestamp with date and time (e.g., "Today, 10:23")
  static String formatDateTimeShort(DateTime dateTime) {
    final datePart = formatDateSeparator(dateTime);
    final timePart = DateFormat('HH:mm').format(dateTime);
    return '$datePart, $timePart';
  }

  /// Format full date and time (e.g., "January 15, 2024 at 10:30 AM")
  static String formatDateTimeFull(DateTime dateTime) {
    return DateFormat('MMMM d, yyyy \'at\' hh:mm a').format(dateTime);
  }

  /// Check if two dates are on the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Format recording duration (e.g., "00:05")
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
