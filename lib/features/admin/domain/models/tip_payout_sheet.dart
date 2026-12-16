/// A signed tips payroll: the tips one desk paid to the washers in cash, with a photo of
/// the sheet the washers signed. The photo is loaded only when someone opens it.
class TipPayoutSheet {
  final String id;
  final DateTime shiftDate;
  final String desk; // 'cashier' or 'manager'
  final Map<String, double> washerTips;
  final List<String> bookingIds;
  final double total;
  final String? sheetImage; // null in lists (not loaded)
  final String paidBy;
  final DateTime paidAt;

  const TipPayoutSheet({
    required this.id,
    required this.shiftDate,
    required this.desk,
    required this.washerTips,
    required this.bookingIds,
    required this.total,
    this.sheetImage,
    required this.paidBy,
    required this.paidAt,
  });

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'shift_date': dateKey(shiftDate),
        'desk': desk,
        'washer_tips': washerTips,
        'booking_ids': bookingIds,
        'total': total,
        'sheet_image': sheetImage ?? '',
        'paid_by': paidBy,
        'paid_at': paidAt.toUtc().toIso8601String(),
      };

  static TipPayoutSheet fromDbRow(Map<String, dynamic> r) {
    double toNum(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    final tips = <String, double>{};
    final rawTips = r['washer_tips'];
    if (rawTips is Map) rawTips.forEach((k, v) => tips[k.toString()] = toNum(v));
    final rawIds = r['booking_ids'];
    return TipPayoutSheet(
      id: r['id']?.toString() ?? '',
      shiftDate: DateTime.tryParse(r['shift_date']?.toString() ?? '') ?? DateTime.now(),
      desk: r['desk']?.toString() == 'manager' ? 'manager' : 'cashier',
      washerTips: tips,
      bookingIds: rawIds is List ? rawIds.map((e) => e.toString()).toList() : const [],
      total: toNum(r['total']),
      sheetImage: (r['sheet_image']?.toString().isNotEmpty ?? false) ? r['sheet_image'].toString() : null,
      paidBy: r['paid_by']?.toString() ?? '',
      paidAt: DateTime.tryParse(r['paid_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
    );
  }
}
