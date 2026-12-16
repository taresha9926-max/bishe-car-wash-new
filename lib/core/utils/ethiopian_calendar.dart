/// Ethiopian calendar (ዓ.ም): 12 months of 30 days + Pagume (5 days, 6 in a leap year).
/// A leap year is one where year % 4 == 3 (its Pagume has 6 days).
/// Dates are stored as normal (Gregorian) DateTime everywhere; this converts for showing
/// and picking dates, and defines the station's pay months (Pagume belongs to Nehase).
class EthDate {
  final int year;
  final int month; // 1..13 (13 = Pagume)
  final int day; // 1..30 (Pagume 1..5/6)
  const EthDate(this.year, this.month, this.day);

  @override
  bool operator ==(Object other) => other is EthDate && other.year == year && other.month == month && other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => '$year-$month-$day';
}

class EthiopianCalendar {
  EthiopianCalendar._();

  // Reference: Meskerem 1, 2019 E.C. = 11 September 2026.
  static final DateTime _ref = DateTime.utc(2026, 9, 11);
  static const EthDate _refEth = EthDate(2019, 1, 1);

  static bool isLeapYear(int year) => year % 4 == 3;
  static int daysInMonth(int year, int month) => month < 13 ? 30 : (isLeapYear(year) ? 6 : 5);

  /// Days from 1/1/1 E.C. to the start of [year].
  static int _beforeYear(int year) => 365 * (year - 1) + year ~/ 4;
  static int _count(EthDate e) => _beforeYear(e.year) + 30 * (e.month - 1) + (e.day - 1);

  /// Gregorian (local date, midnight) -> Ethiopian.
  static EthDate fromGregorian(DateTime g) {
    final utc = DateTime.utc(g.year, g.month, g.day);
    final n = _count(_refEth) + utc.difference(_ref).inDays;
    var y = (n * 4) ~/ 1461 + 1;
    while (_beforeYear(y + 1) <= n) {
      y++;
    }
    while (_beforeYear(y) > n) {
      y--;
    }
    final doy = n - _beforeYear(y);
    return EthDate(y, doy ~/ 30 + 1, doy % 30 + 1);
  }

  /// Ethiopian -> Gregorian (local date, midnight).
  static DateTime toGregorian(EthDate e) {
    final utc = _ref.add(Duration(days: _count(e) - _count(_refEth)));
    return DateTime(utc.year, utc.month, utc.day);
  }

  // --- Pay months: the 12 Ethiopian months, Pagume added to Nehase. ---

  /// First day (Gregorian) of the pay month that contains [g].
  static DateTime payMonthStart(DateTime g) {
    final e = fromGregorian(g);
    final m = e.month == 13 ? 12 : e.month;
    return toGregorian(EthDate(e.year, m, 1));
  }

  /// Last day (Gregorian) of the pay month that contains [g] (Nehase ends with Pagume).
  static DateTime payMonthEnd(DateTime g) {
    final e = fromGregorian(g);
    final m = e.month == 13 ? 12 : e.month;
    if (m == 12) return toGregorian(EthDate(e.year, 13, daysInMonth(e.year, 13)));
    return toGregorian(EthDate(e.year, m, 30));
  }

  /// The pay month [delta] months from the one containing [g] (first day, Gregorian).
  static DateTime shiftPayMonth(DateTime g, int delta) {
    final e = fromGregorian(payMonthStart(g));
    var index = e.year * 12 + (e.month - 1) + delta;
    return toGregorian(EthDate(index ~/ 12, index % 12 + 1, 1));
  }

  /// True when [from]..[to] is exactly one pay month.
  static bool isSinglePayMonth(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    return a == payMonthStart(a) && b == payMonthEnd(a);
  }

  /// How many pay months [from]..[to] touches.
  static int payMonthsBetween(DateTime from, DateTime to) {
    final a = fromGregorian(payMonthStart(from));
    final b = fromGregorian(payMonthStart(to));
    return (b.year * 12 + b.month) - (a.year * 12 + a.month) + 1;
  }

  // --- Names ---
  static const List<String> _monthsAm = [
    'መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ', 'ጥር', 'የካቲት', 'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜ',
  ];
  static const List<String> _monthsOm = [
    'Fulbaana', 'Onkoloolessa', 'Sadaasa', 'Muddee', 'Amajjii', 'Guraandhala', 'Bitootessa', 'Eebila', 'Caamsaa',
    'Waxabajjii', 'Adoolessa', 'Hagayya', 'Qaammee',
  ];
  static const List<String> _monthsEn = [
    'Meskerem', 'Tikimt', 'Hidar', 'Tahsas', 'Tir', 'Yekatit', 'Megabit', 'Miazia', 'Ginbot', 'Sene', 'Hamle',
    'Nehase', 'Pagume',
  ];
  // Monday..Sunday (DateTime.weekday 1..7).
  static const List<String> _daysAm = ['ሰኞ', 'ማክሰኞ', 'ረቡዕ', 'ሐሙስ', 'ዓርብ', 'ቅዳሜ', 'እሑድ'];
  static const List<String> _daysOm = ['Wiixata', 'Qibxata', 'Roobii', 'Kamiisa', 'Jimaata', 'Sanbata', 'Dilbata'];
  static const List<String> _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _daysShortAm = ['ሰ', 'ማ', 'ረ', 'ሐ', 'ዓ', 'ቅ', 'እ'];
  static const List<String> _daysShortOm = ['Wi', 'Qi', 'Ro', 'Ka', 'Ji', 'Sa', 'Di'];
  static const List<String> _daysShortEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// [lang]: 'EN', 'OM' or 'AM'.
  static String monthName(int month, String lang) {
    final list = lang == 'AM' ? _monthsAm : (lang == 'OM' ? _monthsOm : _monthsEn);
    return list[(month - 1).clamp(0, 12)];
  }

  static String weekdayName(DateTime g, String lang) {
    final list = lang == 'AM' ? _daysAm : (lang == 'OM' ? _daysOm : _daysEn);
    return list[g.weekday - 1];
  }

  static String weekdayShort(int weekday, String lang) {
    final list = lang == 'AM' ? _daysShortAm : (lang == 'OM' ? _daysShortOm : _daysShortEn);
    return list[weekday - 1];
  }

  /// "ታኅሣሥ 7, 2019 (ረቡዕ)".
  static String formatDate(DateTime g, String lang, {bool withYear = true, bool withWeekday = true}) {
    final e = fromGregorian(g);
    final y = withYear ? ', ${e.year}' : '';
    final w = withWeekday ? ' (${weekdayName(g, lang)})' : '';
    return '${monthName(e.month, lang)} ${e.day}$y$w';
  }

  /// "ታኅሣሥ 2019" (a pay month).
  static String formatMonth(DateTime g, String lang) {
    final e = fromGregorian(payMonthStart(g));
    return '${monthName(e.month, lang)} ${e.year}';
  }
}
