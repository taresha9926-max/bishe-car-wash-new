/// Station clock: Bishoftu, Africa/Addis_Ababa, always UTC+3 (no daylight saving).
///
/// Every "today", every day filter and every report uses these helpers, so a
/// device with a wrong time zone (or a laptop abroad) still shows the station's day.
class StationTime {
  StationTime._();

  static const Duration offset = Duration(hours: 3);

  /// Wall-clock time at the station for any moment.
  /// A DateTime without time zone (isUtc == false) is read as this device's local time.
  static DateTime wallClock(DateTime moment) {
    final w = moment.toUtc().add(offset);
    return DateTime(w.year, w.month, w.day, w.hour, w.minute, w.second, w.millisecond);
  }

  static DateTime now([DateTime? clock]) => wallClock(clock ?? DateTime.now());

  /// Station calendar day (date only) of a moment.
  static DateTime dayOf(DateTime moment) {
    final w = wallClock(moment);
    return DateTime(w.year, w.month, w.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    final x = dayOf(a);
    final y = dayOf(b);
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  static bool isToday(DateTime moment, {DateTime? clock}) => isSameDay(moment, clock ?? DateTime.now());

  /// The moment the station day starts (00:00 at the station), as a UTC instant.
  static DateTime startOfDayUtc(DateTime stationDay) =>
      DateTime.utc(stationDay.year, stationDay.month, stationDay.day).subtract(offset);

  /// True when [moment] is inside the station days [fromDay]..[toDay] (both included).
  static bool isWithinDays(DateTime moment, DateTime fromDay, DateTime toDay) {
    final d = dayOf(moment);
    final from = DateTime(fromDay.year, fromDay.month, fromDay.day);
    final to = DateTime(toDay.year, toDay.month, toDay.day);
    return !d.isBefore(from) && !d.isAfter(to);
  }

  /// Text for a database timestamptz column: always UTC with "Z".
  static String toDbTimestamp(DateTime moment) => moment.toUtc().toIso8601String();
}
