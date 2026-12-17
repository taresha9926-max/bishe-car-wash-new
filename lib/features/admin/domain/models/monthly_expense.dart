import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';
/// One of the Admin's monthly expenses (VAT is worked out by the app, not entered).
class MonthlyExpense {
  static const String rent = 'rent';
  static const String chemicals = 'chemicals';
  static const String govTax = 'gov_tax';
  static const String misc = 'misc';
  static const String vat = 'vat'; // the VAT the Admin may change (the app shows its own figure first)
  static const String customPrefix = 'custom_'; // the Admin's own lines (label in note)
  static const List<String> categories = [rent, chemicals, govTax, misc];
  static bool isCustom(String category) => category.startsWith(customPrefix);

  /// The washers carry this part of the month's expenses (VAT included), shared equally.
  static const double washersPart = 0.25;

  final DateTime month; // first day of the month
  final String category;
  final double amount;
  final String? note;
  final String? updatedBy;
  final DateTime? updatedAt;

  const MonthlyExpense({
    required this.month,
    required this.category,
    required this.amount,
    this.note,
    this.updatedBy,
    this.updatedAt,
  });

  /// First day of the pay month (Ethiopian month; Pagume belongs to Nehase).
  static DateTime monthStart(DateTime d) => EthiopianCalendar.payMonthStart(d);
  /// The pay month's first day as stored (yyyy-mm-dd of the Ethiopian month start).
  static String monthKey(DateTime d) {
    final m = monthStart(d);
    return '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}-${m.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toDbRow() => {
        'month': monthKey(month),
        'category': category,
        'amount': amount,
        'note': (note == null || note!.trim().isEmpty) ? null : note!.trim(),
        'updated_by': updatedBy,
        'updated_at': (updatedAt ?? DateTime.now()).toUtc().toIso8601String(),
      };

  static MonthlyExpense fromDbRow(Map<String, dynamic> r) {
    final a = r['amount'];
    final m = DateTime.tryParse(r['month']?.toString() ?? '') ?? DateTime.now();
    return MonthlyExpense(
      month: monthStart(m),
      category: r['category']?.toString() ?? misc,
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      note: r['note']?.toString(),
      updatedBy: r['updated_by']?.toString(),
      updatedAt: DateTime.tryParse(r['updated_at']?.toString() ?? '')?.toLocal(),
    );
  }
}
