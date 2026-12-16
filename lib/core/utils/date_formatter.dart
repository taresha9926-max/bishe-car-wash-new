import 'ethiopian_calendar.dart';

/// Every date the app shows goes through here, so one switch changes the whole app
/// between the Ethiopian calendar (default) and the Gregorian calendar.
/// [useEthiopian] and [lang] are set by the app state (calendar switch, language).
class DateFormatter {
  DateFormatter._();

  /// Ethiopian calendar by default; the staff switch to Gregorian with one click.
  static bool useEthiopian = true;

  /// 'EN', 'OM' or 'AM' (month and weekday names).
  static String lang = 'EN';

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// Ethiopian "ታኅሣሥ 7, 2019 (ረቡዕ)" or Gregorian "16 Dec, 2026".
  static String formatDate(DateTime dateTime) {
    if (useEthiopian) return EthiopianCalendar.formatDate(dateTime, lang);
    final day = _two(dateTime.day);
    final month = _months[dateTime.month - 1];
    final year = dateTime.year;
    return '$day $month, $year';
  }

  /// Without the year: Ethiopian "ታኅሣሥ 7 (ረቡዕ)" or Gregorian "16/12".
  static String formatShortDate(DateTime d) {
    if (useEthiopian) return EthiopianCalendar.formatDate(d, lang, withYear: false);
    return '${_two(d.day)}/${_two(d.month)}';
  }

  /// Day and month only: Ethiopian "ታኅሣሥ 7" or Gregorian "16/12".
  static String formatDayMonth(DateTime d) {
    if (useEthiopian) return EthiopianCalendar.formatDate(d, lang, withYear: false, withWeekday: false);
    return '${_two(d.day)}/${_two(d.month)}';
  }

  /// Compact, for tables and prints: Ethiopian "ታኅሣሥ 7, 2019" or Gregorian "16/12/2026".
  static String formatCompactDate(DateTime d) {
    if (useEthiopian) return EthiopianCalendar.formatDate(d, lang, withWeekday: false);
    return '${_two(d.day)}/${_two(d.month)}/${d.year}';
  }

  /// Format time to "02:30 PM"
  static String formatTime(DateTime dateTime) {
    final hour = dateTime.hour == 0 ? 12 : (dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour);
    final minute = _two(dateTime.minute);
    final ampm = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '${_two(hour)}:$minute $ampm';
  }

  /// Date and time: "ታኅሣሥ 7, 2019 (ረቡዕ) • 02:30 PM" or "16 Dec, 2026 • 02:30 PM".
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} • ${formatTime(dateTime)}';
  }

  /// Short date and 24h time for tables: "ታኅሣሥ 7 (ረቡዕ) 14:30" or "16/12 14:30".
  static String formatShortDateTime(DateTime d) => '${formatShortDate(d)} ${_two(d.hour)}:${_two(d.minute)}';

  /// A period: "ታኅሣሥ 1, 2019 – ታኅሣሥ 30, 2019" or "10/12/2026 – 08/01/2027".
  static String formatRange(DateTime from, DateTime to) => '${formatCompactDate(from)} – ${formatCompactDate(to)}';

  /// A pay month (Ethiopian month, Pagume in Nehase): "ታኅሣሥ 2019"; in Gregorian mode
  /// the same month shown by its dates.
  static String formatPayMonth(DateTime anyDay) {
    if (useEthiopian) return EthiopianCalendar.formatMonth(anyDay, lang);
    return formatRange(EthiopianCalendar.payMonthStart(anyDay), EthiopianCalendar.payMonthEnd(anyDay));
  }

  /// First day of the month containing [d] in the calendar in use (Ethiopian months
  /// count Pagume as part of Nehase).
  static DateTime monthStartOf(DateTime d) =>
      useEthiopian ? EthiopianCalendar.payMonthStart(d) : DateTime(d.year, d.month, 1);

  /// Last day of the month containing [d] in the calendar in use.
  static DateTime monthEndOf(DateTime d) =>
      useEthiopian ? EthiopianCalendar.payMonthEnd(d) : DateTime(d.year, d.month + 1, 0);

  /// First day of the month before the one containing [d].
  static DateTime previousMonthStartOf(DateTime d) =>
      useEthiopian ? EthiopianCalendar.shiftPayMonth(d, -1) : DateTime(d.year, d.month - 1, 1);

  /// Human friendly time ago e.g. "5 mins ago", "Just now"
  static String timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
