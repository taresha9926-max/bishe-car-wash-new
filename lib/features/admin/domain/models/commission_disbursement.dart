/// One desk's washer commission payout record for one station day.
///
/// The Cashier and the Operational Manager each disburse commission on the payments
/// they collected. The desk only RECORDS the payout here; the money itself is paid
/// later by the Accountant / Admin on payroll. One row per day per desk, so a page
/// reload or a second device can see that this desk already disbursed.
class CommissionDisbursement {
  final String id; // e.g. 2026-12-01-cashier
  final DateTime shiftDate; // station day
  final String desk; // 'cashier' or 'manager' (whose collections this pays commission on)
  final double poolAmount; // desk pool (commission + tips) that was disbursed
  final Map<String, double> washerShares; // washerId -> amount from this desk (commission)
  /// New pay rules: washerId -> tips the desk paid in cash at closing (not in [washerShares]).
  final Map<String, double> washerTips;
  final String disbursedBy;
  final String disbursedByRole;
  final DateTime disbursedAt;

  const CommissionDisbursement({
    required this.id,
    required this.shiftDate,
    required this.desk,
    required this.poolAmount,
    required this.washerShares,
    this.washerTips = const {},
    required this.disbursedBy,
    required this.disbursedByRole,
    required this.disbursedAt,
  });

  static String idFor(DateTime day, String desk) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}-$desk';

  static String dateKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'shift_date': dateKey(shiftDate),
        'desk': desk,
        'pool_amount': poolAmount,
        'washer_shares': washerShares,
        if (washerTips.isNotEmpty) 'washer_tips': washerTips,
        'disbursed_by': disbursedBy,
        'disbursed_by_role': disbursedByRole,
        'disbursed_at': disbursedAt.toUtc().toIso8601String(),
      };

  static double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  static CommissionDisbursement? fromJson(dynamic json) {
    if (json is! Map) return null;
    final id = json['id']?.toString() ?? '';
    final desk = json['desk']?.toString() ?? '';
    if (id.isEmpty || (desk != 'cashier' && desk != 'manager')) return null;
    final rawShares = json['washer_shares'];
    final shares = <String, double>{};
    if (rawShares is Map) {
      rawShares.forEach((k, v) => shares[k.toString()] = _d(v));
    }
    final rawTips = json['washer_tips'];
    final tips = <String, double>{};
    if (rawTips is Map) {
      rawTips.forEach((k, v) => tips[k.toString()] = _d(v));
    }
    return CommissionDisbursement(
      id: id,
      shiftDate: DateTime.tryParse(json['shift_date']?.toString() ?? '') ?? DateTime.now(),
      desk: desk,
      poolAmount: _d(json['pool_amount']),
      washerShares: shares,
      washerTips: tips,
      disbursedBy: json['disbursed_by']?.toString() ?? '',
      disbursedByRole: json['disbursed_by_role']?.toString() ?? '',
      disbursedAt: (DateTime.tryParse(json['disbursed_at']?.toString() ?? '') ?? DateTime.now()).toLocal(),
    );
  }
}
